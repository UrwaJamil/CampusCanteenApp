import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../utils/app_constants.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_errors.dart';
import 'auth_service.dart';
import 'write_sync_log.dart';

/// Firestore `users/{uid}/orders/{orderId}`.
/// Rules (published): the owner reads / writes their orders; admins read
/// ALL orders (collectionGroup "orders") and write any users/{uid}/orders.
class OrderService {
  static const String ordersCollection = 'orders';

  // Getter (not a field) so creating the service never touches Firebase.
  CollectionReference<Map<String, dynamic>> _orders(String uid) =>
      FirebaseFirestore.instance
          .collection(AuthService.usersCollection)
          .doc(uid)
          .collection(ordersCollection);

  /// Writes the order (doc id = orderId, so a retry overwrites instead of
  /// duplicating). Waits for the server; times out when offline.
  Future<void> saveOrder(String uid, OrderModel order) async {
    try {
      await _orders(uid)
          .doc('${order.orderId}')
          .set(order.toMap())
          .timeout(AppConstants.orderSaveTimeout);
    } on TimeoutException {
      throw const AuthFailure(AppStrings.networkError);
    } on FirebaseException catch (e) {
      throw AuthFailure(AuthService.messageFor(e.code));
    }
  }

  /// All orders, newest first. A just-placed order arrives with a pending
  /// (null) createdAt until the server confirms it; OrderModel treats that
  /// as ongoing.
  Stream<List<OrderModel>> watchOrders(String uid) =>
      _orders(uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(
            (snap) => snap.docs
                .map((doc) => OrderModel.fromMap(doc.data(), id: doc.id))
                .toList(),
          );

  // ───────── Admin ─────────

  /// Admin: EVERY order of every user (collectionGroup "orders"), newest
  /// first, with [OrderModel.userId] taken from the doc path. The query has
  /// no filter / order (sorted here), so it needs no Firestore index. If a
  /// query ever fails with "requires an index", see FirestoreErrors.
  Stream<List<OrderModel>> watchAllOrders() => FirebaseFirestore.instance
      .collectionGroup(ordersCollection)
      .snapshots()
      .map(
        (snap) => newestFirst([
          for (final doc in snap.docs)
            OrderModel.fromMap(
              doc.data(),
              id: doc.id,
              userId: doc.reference.parent.parent?.id ?? '',
            ),
        ]),
      );

  /// Newest first; a pending (null) createdAt is the newest.
  static List<OrderModel> newestFirst(List<OrderModel> orders) {
    final far = DateTime(9999);
    return orders
      ..sort((a, b) => (b.createdAt ?? far).compareTo(a.createdAt ?? far));
  }

  /// Admin: sets [status] (OrderStatus) + statusUpdatedAt (server time) on
  /// users/{userId}/orders/{docId} ([OrderModel.docKey]: the order id, or
  /// `seed_order_<id>` for seeded orders).
  ///
  /// Starts at once; the Future completes on the SERVER acknowledgement, so
  /// the UI must not await it (`FirestoreWrites.fireAndReport`).
  Future<void> updateStatus(String userId, String docId, String status) {
    final ref = _orders(userId).doc(docId);
    debugLogWriteSync(ref, 'order status $status');
    return ref
        .update({
          'status': status,
          'statusUpdatedAt': FieldValue.serverTimestamp(),
        })
        .catchError(
          (Object e) => throw AuthFailure(
            FirestoreErrors.writeMessage((e as FirebaseException).code),
          ),
          test: (e) => e is FirebaseException,
        );
  }

  /// One order, live (Track Order reads courierLat / courierLng from it).
  /// Emits null if the document doesn't exist. [docId] = [OrderModel.docKey].
  Stream<OrderModel?> watchOrder(String uid, String docId) =>
      _orders(uid).doc(docId).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : OrderModel.fromMap(data, id: doc.id);
      });
}
