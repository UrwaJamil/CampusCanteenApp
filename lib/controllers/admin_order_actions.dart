import '../models/order_model.dart';
import '../services/order_service.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_writes.dart';
import '../widgets/app_dialogs.dart';

/// Admin order status changes, shared by the Dashboard (Cancel), the
/// Running Orders / Order Requests sheet and the admin Order Summary
/// controller (unwired).
///
/// Confirm dialog → `updateStatus` started, NOT awaited
/// (`FirestoreWrites.fireAndReport`: status + statusUpdatedAt on
/// users/{uid}/orders/{docKey}, snackbar, errors reported). Seeded orders
/// are ordinary Firestore orders.
class AdminOrderActions {
  AdminOrderActions(this._orders);

  final OrderService _orders;

  /// Allowed transitions: new → processing / cancelled, processing →
  /// delivered / cancelled. Delivered and cancelled are final.
  static bool canChange(String from, String to) => switch (from) {
    OrderStatus.newOrder =>
      to == OrderStatus.processing || to == OrderStatus.cancelled,
    // Running Orders sheet: Done (delivered) or Cancel.
    OrderStatus.processing =>
      to == OrderStatus.delivered || to == OrderStatus.cancelled,
    _ => false,
  };

  /// True if the change was confirmed and started.
  ///
  /// [anyStatus]: the admin Order Summary "Order Status" dropdown may set
  /// any OTHER status (e.g. undo a cancel); the Dashboard / sheet buttons
  /// keep the [canChange] rules.
  Future<bool> change(
    OrderModel order,
    String to, {
    bool anyStatus = false,
  }) async {
    final allowed = anyStatus
        ? order.status != to && OrderStatus.all.contains(to)
        : canChange(order.status, to);
    if (!allowed) return false;
    final texts = _texts(order.orderId, to);
    final ok = await AppDialogs.confirm(
      title: texts.title,
      message: texts.message,
      confirmText: texts.confirm,
      destructive: to == OrderStatus.cancelled,
    );
    if (!ok) return false;
    FirestoreWrites.fireAndReport(
      _orders.updateStatus(order.userId, order.docKey, to),
      successTitle: texts.success,
      successMessage: AppStrings.orderIdValue(order.orderId),
    );
    return true;
  }

  static ({String title, String message, String confirm, String success})
  _texts(int id, String to) => switch (to) {
    OrderStatus.processing => (
      title: AppStrings.acceptOrderTitle,
      message: AppStrings.acceptOrderMessage(id),
      confirm: AppStrings.accept,
      success: AppStrings.orderAccepted,
    ),
    OrderStatus.newOrder => (
      title: AppStrings.markNewTitle,
      message: AppStrings.markNewMessage(id),
      confirm: AppStrings.markNew,
      success: AppStrings.orderMarkedNew,
    ),
    OrderStatus.delivered => (
      title: AppStrings.deliverOrderTitle,
      message: AppStrings.deliverOrderMessage(id),
      confirm: AppStrings.markAsDelivered,
      success: AppStrings.orderDelivered,
    ),
    _ => (
      title: AppStrings.cancelOrderTitle,
      message: AppStrings.cancelOrderMessage(id),
      confirm: AppStrings.cancelOrder,
      success: AppStrings.orderCancelled,
    ),
  };
}
