import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category_model.dart';
import '../models/deal_model.dart';
import '../models/product_model.dart';
import '../utils/firestore_errors.dart';
import 'auth_service.dart';
import 'write_sync_log.dart';

/// Menu data in Firestore: top-level `categories`, `products`, `deals`.
///
/// Rules (published): readable by every signed-in user, writable only by
/// admins. Lists are ordered by `createdAt` (oldest first). Queries use at
/// most ONE field, so no composite index is needed (products of one
/// category are filtered on the server and sorted here).
class MenuService {
  static const String categoriesCollection = 'categories';
  static const String productsCollection = 'products';
  static const String dealsCollection = 'deals';

  // Getters (not fields) so creating the service never touches Firebase.
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection(categoriesCollection);
  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection(productsCollection);
  CollectionReference<Map<String, dynamic>> get _deals =>
      _db.collection(dealsCollection);

  // ───────── Streams ─────────

  Stream<List<CategoryModel>> watchCategories() => _categories
      .orderBy('createdAt')
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs) CategoryModel.fromMap(d.data(), id: d.id),
        ],
      );

  /// Every product (available or not; the user app filters).
  Stream<List<ProductModel>> watchProducts() => _products
      .orderBy('createdAt')
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs) ProductModel.fromMap(d.data(), id: d.id),
        ],
      );

  /// Products of one category, oldest first.
  Stream<List<ProductModel>> watchProductsByCategory(String categoryId) =>
      _products
          .where('categoryId', isEqualTo: categoryId)
          .snapshots()
          .map(
            (s) => sortByCreated([
              for (final d in s.docs) ProductModel.fromMap(d.data(), id: d.id),
            ]),
          );

  Stream<List<DealModel>> watchDeals() => _deals
      .orderBy('createdAt')
      .snapshots()
      .map(
        (s) => [for (final d in s.docs) DealModel.fromMap(d.data(), id: d.id)],
      );

  /// Oldest first; pending (null) createdAt last (it is the newest).
  static List<ProductModel> sortByCreated(List<ProductModel> list) {
    final far = DateTime(9999);
    return list
      ..sort((a, b) => (a.createdAt ?? far).compareTo(b.createdAt ?? far));
  }

  // ───────── Admin writes ─────────
  //
  // Every write STARTS synchronously (the change is in the local cache and
  // on screen at once) and returns a Future that completes only when the
  // SERVER acknowledges it, which may be much later or never while offline.
  // The UI must not await it: pass it to `FirestoreWrites.fireAndReport`.
  // New docs get their id locally (`doc()`), never from `add()`. Errors
  // arrive as AuthFailure with a friendly message.

  /// New category [name] (no image; AppImage shows the placeholder).
  /// Duplicate names are checked by the caller (`Validators.categoryName`).
  Future<void> createCategory(String name) {
    final ref = _categories.doc();
    return _write(
      ref,
      'create category',
      ref.set(CategoryModel(id: ref.id, name: name).toMap()),
    );
  }

  /// Renames the category AND the `categoryName` copy on its products
  /// ([productIds], from the already loaded list: no read before the write)
  /// in one batch, so titles never disagree.
  Future<void> renameCategory(
    String id,
    String name,
    Iterable<String> productIds,
  ) {
    final ref = _categories.doc(id);
    final batch = _db.batch()..update(ref, {'name': name});
    for (final productId in productIds) {
      batch.update(_products.doc(productId), {'categoryName': name});
    }
    return _write(ref, 'rename category', batch.commit());
  }

  /// Callers allow this only for a category with no products.
  Future<void> deleteCategory(String id) {
    final ref = _categories.doc(id);
    return _write(ref, 'delete category', ref.delete());
  }

  Future<void> addProduct(ProductModel product) {
    final ref = _products.doc();
    return _write(ref, 'add product', ref.set(product.toMap()));
  }

  Future<void> updateProduct(ProductModel product) {
    final ref = _products.doc(product.id);
    return _write(
      ref,
      'update product',
      ref.update(product.toMap()..remove('createdAt')),
    );
  }

  Future<void> deleteProduct(String id) {
    final ref = _products.doc(id);
    return _write(ref, 'delete product', ref.delete());
  }

  Future<void> addDeal(DealModel deal) {
    final ref = _deals.doc();
    return _write(ref, 'add deal', ref.set(deal.toMap()));
  }

  Future<void> updateDeal(DealModel deal) {
    final ref = _deals.doc(deal.id);
    return _write(
      ref,
      'update deal',
      ref.update(deal.toMap()..remove('createdAt')),
    );
  }

  Future<void> deleteDeal(String id) {
    final ref = _deals.doc(id);
    return _write(ref, 'delete deal', ref.delete());
  }

  /// Debug sync log for [ref] + FirebaseException → AuthFailure.
  static Future<void> _write(
    DocumentReference<Object?> ref,
    String label,
    Future<void> write,
  ) {
    debugLogWriteSync(ref, label);
    return _guard(() => write);
  }

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      throw AuthFailure(FirestoreErrors.writeMessage(e.code));
    }
  }
}
