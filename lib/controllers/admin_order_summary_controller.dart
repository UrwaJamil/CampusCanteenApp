import 'dart:async';

import 'package:get/get.dart';

import '../models/order_model.dart';
import '../services/order_service.dart';
import '../widgets/action_sheet.dart';
import '../widgets/status_badge.dart';
import 'admin_order_actions.dart';

/// Admin Order Summary (Figma "Order Summary" admin). Route argument = the
/// OrderModel, followed live from Firestore (`watchOrder`).
///
/// The Figma "Order Status" dropdown uses [openStatusPicker]. [accept] /
/// [cancel] / [markDelivered] are NOT wired to the screen: the
/// Figma frame has no status buttons. They stay for a future Figma design
/// (today the Dashboard "Cancel" and the Running Orders / Order Requests
/// sheet change a status).
class AdminOrderSummaryController extends GetxController {
  AdminOrderSummaryController(this._orders, {OrderModel? order})
    : _initial = order ?? Get.arguments as OrderModel;

  final OrderService _orders;
  final OrderModel _initial;
  late final AdminOrderActions _actions = AdminOrderActions(_orders);

  /// The order as last streamed.
  late final Rx<OrderModel> _live = _initial.obs;
  StreamSubscription<OrderModel?>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _orders.watchOrder(_initial.userId, _initial.docKey).listen((o) {
      if (o != null) _live.value = o.copyWith(userId: _initial.userId);
    }, onError: (Object _) {});
  }

  /// The current order (read inside Obx).
  OrderModel get order => _live.value;

  String get status => order.status;

  /// The stored total.
  int get total => order.total;

  Future<void> accept() => _actions.change(order, OrderStatus.processing);
  Future<void> cancel() => _actions.change(order, OrderStatus.cancelled);
  Future<void> markDelivered() => _actions.change(order, OrderStatus.delivered);

  /// Figma "Order Status" dropdown → bottom sheet New / Process / Delivered
  /// / Cancelled → confirm → status + statusUpdatedAt written, not awaited
  /// (snackbar after). Choosing the current status does nothing.
  void openStatusPicker() => Get.bottomSheet<void>(
    ActionSheet(
      actions: [
        for (final s in OrderStatus.all)
          SheetAction(
            label: StatusBadge.labelFor(s),
            onTap: () => _actions.change(order, s, anyStatus: true),
          ),
      ],
    ),
  );

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
