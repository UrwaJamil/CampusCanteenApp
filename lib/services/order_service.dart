import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../utils/app_constants.dart';
import '../utils/app_strings.dart';
import 'auth_service.dart';

/// Firestore `users/{uid}/orders/{orderId}`.
/// Rules (published): readable / writable only by that user.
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

  /// One order, live (Track Order reads courierLat / courierLng from it).
  /// Emits null if the document doesn't exist.
  Stream<OrderModel?> watchOrder(String uid, int orderId) =>
      _orders(uid).doc('$orderId').snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : OrderModel.fromMap(data, id: doc.id);
      });
}
