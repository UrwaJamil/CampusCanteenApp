import 'package:clock/clock.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/order_model.dart';
import '../models/payment_models.dart';
import '../models/user_model.dart';
import '../utils/app_assets.dart';
import '../utils/app_strings.dart';
import '../utils/app_constants.dart';
import '../utils/firestore_errors.dart';
import 'auth_service.dart';
import 'menu_service.dart';
import 'order_service.dart';
import 'review_service.dart';

/// Writes the Figma example data ([SeedData]) to Firestore: the menu
/// (categories / products), the "Special Student Deal", the sample
/// customers (`users/seed_user_*`, role 'user', `isSample: true`, no Auth
/// account), their orders and the reviews. Admin only (rules).
///
/// Runs automatically ONCE per [AppConstants.seedVersion] when an admin
/// opens the Dashboard ([seedIfNeeded]); `meta/seed` records the version.
/// Admin Setting → "Re-seed sample data" runs it again ([seed]).
///
/// Idempotent: every doc has a fixed id (`seed_…`, plus the legacy menu
/// ids) and is written with set(merge), so running it again never
/// duplicates anything; it resets the seeded docs to their seed values.
class SeedService {
  SeedService({this.firestore});

  static const String metaCollection = 'meta';
  static const String seedDocId = 'seed';

  /// Injected database (tests: fake_cloud_firestore); null = the app's.
  final FirebaseFirestore? firestore;

  // Getter (not a field) so creating the service never touches Firebase.
  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _meta =>
      _db.collection(metaCollection).doc(seedDocId);
  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection(MenuService.categoriesCollection);
  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection(MenuService.productsCollection);
  CollectionReference<Map<String, dynamic>> get _reviews =>
      _db.collection(ReviewService.reviewsCollection);
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(AuthService.usersCollection);

  /// The version stored in meta/seed (0 = never seeded).
  Future<int> storedVersion() => _guard(() async {
    final doc = await _meta.get();
    return (doc.data()?['version'] as num?)?.toInt() ?? 0;
  });

  /// True if meta/seed.version < [AppConstants.seedVersion].
  Future<bool> needsSeed() async =>
      await storedVersion() < AppConstants.seedVersion;

  /// [seed] only when [needsSeed]. Returns true if it seeded.
  Future<bool> seedIfNeeded({String? adminUid}) async {
    if (!await needsSeed()) return false;
    await seed(adminUid: adminUid);
    return true;
  }

  /// Writes everything (and meta/seed in the same batch, so the version is
  /// recorded exactly when the data is). The Future completes on the
  /// SERVER acknowledgement: never await it in the UI.
  Future<void> seed({DateTime? now, String? adminUid}) => _guard(() async {
    final at = now ?? clock.now();

    // Seed v2: the seeding admin's own profile, only the EMPTY fields
    // (businessName / email / address; never the phone or role).
    // A missing doc is left alone (set(merge) would create it without a
    // role, which the rules reject).
    var adminFill = const <String, String>{};
    // Only the DEMO admin (AppConstants.demoAdminPhone) gets them.
    if (adminUid != null) {
      final snap = await _users.doc(adminUid).get();
      if (snap.exists &&
          isPhone(snap.data()?['phone'], AppConstants.demoAdminPhone)) {
        adminFill = SeedData.adminFieldsToFill(snap.data());
      }
    }

    // The legacy menu (Pizza / Burger / Shawarma / Rolls / Drinks) is only
    // written into an empty database: existing docs may hold admin edits.
    final menuEmpty = (await _categories.limit(1).get()).docs.isEmpty;

    // Rules let admins create and delete reviews, not update them: remove
    // the seeded reviews that exist first, then create them again.
    await _deleteSeededReviews();

    final batch = _db.batch();
    void put(
      DocumentReference<Map<String, dynamic>> ref,
      Map<String, dynamic> d,
    ) => batch.set(ref, d, SetOptions(merge: true));

    if (menuEmpty) {
      for (final c in SeedData.legacyCategoryModels(at)) {
        put(_categories.doc(c.id), c.toMap());
      }
      for (final p in SeedData.legacyProductModels(at)) {
        put(_products.doc(p.id), p.toMap());
      }
    }
    // The old pizza docs are replaced by seed_pizza_1..4.
    for (final id in SeedData.legacyPizzaIds) {
      batch.delete(_products.doc(id));
    }
    for (final c in SeedData.categories(at)) {
      put(_categories.doc(c.id), c.toMap());
    }
    for (final p in SeedData.products(at)) {
      put(_products.doc(p.id), p.toMap());
    }
    final deal = SeedData.deal(at);
    put(_db.collection(MenuService.dealsCollection).doc(deal.id), deal.toMap());

    for (final c in SeedData.customers) {
      put(_users.doc(c.id), SeedData.customerDoc(c, at));
    }
    for (final o in SeedData.orders(at)) {
      put(
        _users
            .doc(o.userId)
            .collection(OrderService.ordersCollection)
            .doc(o.order.docKey),
        o.order.toMap(),
      );
    }
    for (final r in SeedData.reviews(at)) {
      batch.set(_reviews.doc(r.id), r.toMap());
    }

    if (adminUid != null && adminFill.isNotEmpty) {
      put(_users.doc(adminUid), adminFill);
    }
    put(_meta, {
      'version': AppConstants.seedVersion,
      'seededAt': Timestamp.fromDate(at),
    });
    await batch.commit();
  });

  /// True if [phone] is [demoPhone] (same normalization as login).
  static bool isPhone(Object? phone, String demoPhone) =>
      phone is String &&
      phone.trim().isNotEmpty &&
      AuthService.normalizePhone(phone) ==
          AuthService.normalizePhone(demoPhone);

  /// True if users/{uid} is the demo admin (store seed + Zara profile).
  Future<bool> isDemoAdmin(String? uid) async {
    if (uid == null) return false;
    final data = (await _users.doc(uid).get()).data();
    return isPhone(data?['phone'], AppConstants.demoAdminPhone);
  }

  /// After sign in / app start; never awaited, errors → debugPrint.
  /// Demo user: [seedDemoUserOrders] once. Any other account: removes the
  /// demo data an earlier version gave it (seed_u_* orders + flag, or the
  /// seeded "Zara Store" admin profile fields).
  static void runAfterSignIn(String uid) {
    SeedService()._afterSignIn(uid).catchError((Object e) {
      debugPrint('[Seed] after sign in failed: $e');
    });
  }

  Future<void> _afterSignIn(String uid) async {
    final ref = _users.doc(uid);
    final data = (await ref.get()).data();
    if (data == null) return;
    final phone = data['phone'];
    if (data['role'] == UserModel.roleAdmin) {
      if (isPhone(phone, AppConstants.demoAdminPhone)) return;
      final defaults = SeedData.adminProfileDefaults;
      if (data['businessName'] != defaults['businessName']) return;
      await ref.update({
        for (final e in defaults.entries)
          if (data[e.key] == e.value) e.key: '',
      });
    } else if (isPhone(phone, AppConstants.demoUserPhone)) {
      if (data['sampleOrdersSeeded'] != true) await seedDemoUserOrders(uid);
    } else if (data['sampleOrdersSeeded'] == true) {
      final orders = ref.collection(OrderService.ordersCollection);
      final batch = _db.batch();
      for (var i = 1; i <= demoUserOrderCount; i++) {
        batch.delete(orders.doc('seed_u_$i'));
      }
      batch.update(ref, {'sampleOrdersSeeded': FieldValue.delete()});
      await batch.commit();
    }
  }

  static const int demoUserOrderCount = 8;
  static const int demoUserFirstOrderId = 1947034;

  /// The demo user's 8 sample orders (`users/{uid}/orders/seed_u_1..8`,
  /// set = never duplicated), then `sampleOrdersSeeded = true`.
  /// 1..4 processing (Ongoing, 5..20 min ago), 5..8 delivered (History,
  /// 1..4 days ago). Each 3 x "Noodle Ex", Rs 1,500, card.
  Future<void> seedDemoUserOrders(String uid, {DateTime? now}) async {
    final at = now ?? clock.now();
    final ref = _users.doc(uid);
    final data = (await ref.get()).data() ?? const <String, dynamic>{};
    const item = OrderItem(
      name: AppStrings.noodleEx,
      price: 500,
      quantity: 3,
      image: AppAssets.noodles,
    );
    final orders = ref.collection(OrderService.ordersCollection);
    final batch = _db.batch();
    for (var i = 1; i <= demoUserOrderCount; i++) {
      final ongoing = i <= 4;
      final created = ongoing
          ? at.subtract(Duration(minutes: 5 * i))
          : at.subtract(Duration(days: i - 4));
      final order = OrderModel(
        orderId: demoUserFirstOrderId + i - 1,
        items: const [item],
        itemsCount: 3,
        subtotal: 1500,
        deliveryCharges: 0,
        total: 1500,
        address: data['addressLine'] as String? ?? '',
        instructions: data['instructions'] as String? ?? '',
        paymentMethod: PaymentMethod.card.name,
        createdAt: created,
        expectedDeliveryMins: 20,
        status: ongoing ? OrderStatus.processing : OrderStatus.delivered,
        statusUpdatedAt: created,
        customerName: data['fullName'] as String? ?? '',
        customerPhone: data['phone'] as String? ?? '',
      );
      batch.set(orders.doc('seed_u_$i'), {
        ...order.toMap(),
        'isSample': true,
      });
    }
    batch.update(ref, {'sampleOrdersSeeded': true});
    await batch.commit();
  }

  Future<void> _deleteSeededReviews() async {
    final ids = [for (final r in SeedData.reviews(clock.now())) r.id];
    final existing = await _reviews
        .where(FieldPath.documentId, whereIn: ids)
        .get();
    if (existing.docs.isEmpty) return;
    final batch = _db.batch();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      throw AuthFailure(FirestoreErrors.writeMessage(e.code));
    }
  }
}
