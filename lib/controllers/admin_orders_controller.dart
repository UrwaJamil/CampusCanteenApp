import 'dart:async';

import 'package:clock/clock.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

/// Day / Week / Month filter of the admin Orders tab.
enum OrderPeriod { day, week, month }

/// Admin Orders tab (Figma "Orders"): every Firestore order
/// (collectionGroup, newest first) filtered by [period].
class AdminOrdersController extends GetxController {
  AdminOrdersController(this._orders);

  final OrderService _orders;

  /// Default "Week".
  final period = OrderPeriod.week.obs;

  /// Every order, newest first.
  final allOrders = <OrderModel>[].obs;

  StreamSubscription<List<OrderModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    // Errors (e.g. index) are reported by the Dashboard, which listens to
    // the same query; here the list just keeps its last value.
    _sub = _orders.watchAllOrders().listen(
      allOrders.assignAll,
      onError: (Object _) {},
    );
  }

  /// The orders of the selected period (read inside Obx).
  List<OrderModel> get visibleOrders =>
      filterByPeriod(allOrders, period.value, clock.now());

  /// Day = same calendar day as [now]; Week = the last 7 days; Month = the
  /// last 30 days. A pending createdAt (just placed) counts as now.
  static List<OrderModel> filterByPeriod(
    Iterable<OrderModel> orders,
    OrderPeriod period,
    DateTime now,
  ) {
    bool keep(DateTime at) => switch (period) {
      OrderPeriod.day =>
        at.year == now.year && at.month == now.month && at.day == now.day,
      OrderPeriod.week => !at.isBefore(now.subtract(const Duration(days: 7))),
      OrderPeriod.month => !at.isBefore(now.subtract(const Duration(days: 30))),
    };
    return orders.where((o) => keep(o.createdAt ?? now)).toList();
  }

  void onPeriodChanged(int index) => period.value = OrderPeriod.values[index];

  void openDetails(OrderModel order) =>
      Get.toNamed(AppRoutes.adminOrderSummary, arguments: order);

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
