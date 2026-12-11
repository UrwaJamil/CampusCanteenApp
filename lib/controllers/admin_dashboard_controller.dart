import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../services/auth_service.dart';
import '../services/menu_service.dart';
import '../services/notification_seen_service.dart';
import '../services/order_service.dart';
import '../services/seed_service.dart';
import '../views/admin_dashboard/orders_sheet.dart';
import 'admin_order_actions.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbars.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_errors.dart';
import '../utils/firestore_writes.dart';

/// Which orders the Running Orders sheet lists (Figma "Running Orders").
enum OrdersSheetKind {
  /// "RUNNING ORDERS": status processing; buttons Done (delivered) / Cancel.
  running(OrderStatus.processing, OrderStatus.delivered),

  /// "ORDER REQUEST": status new; buttons Accept (processing) / Cancel.
  requests(OrderStatus.newOrder, OrderStatus.processing);

  const OrdersSheetKind(this.status, this.primaryTo);

  /// Status of the listed orders.
  final String status;

  /// Status the filled button sets (the outlined one always cancels).
  final String primaryTo;
}

/// Admin Dashboard tab (Figma "Home"): live order counts and the list of
/// new orders (Cancel / View Order), all from Firestore. Writes the Figma
/// example data once ([SeedService.seedIfNeeded]).
class AdminDashboardController extends GetxController {
  AdminDashboardController(
    this._orders,
    this._menu,
    this._seen,
    this._seed,
    this._auth,
  );

  final OrderService _orders;
  final MenuService _menu;
  final NotificationSeenService _seen;
  final SeedService _seed;
  final AuthService _auth;

  /// Every order of every user (collectionGroup).
  final allOrders = <OrderModel>[].obs;

  /// True while the one-time seed runs ("Setting up sample data..."
  /// banner; nothing waits on it).
  final isSeeding = false.obs;

  late final AdminOrderActions _actions = AdminOrderActions(_orders);

  /// "Total Received Orders": all orders.
  int get totalOrders => allOrders.length;

  /// "Total Completed Orders": delivered orders.
  int get completedOrders => summarize(allOrders).completed;

  /// Status 'new', newest first.
  List<OrderModel> get newOrders => summarize(allOrders).newOrders;

  StreamSubscription<List<OrderModel>>? _ordersSub;

  DateTime get now => clock.now();

  @override
  void onInit() {
    super.onInit();
    _ordersSub = _orders.watchAllOrders().listen(
      allOrders.assignAll,
      onError: _onOrdersError,
    );
    _productsSub = _menu.watchProducts().listen(
      products.assignAll,
      onError: (Object _) {},
    );
    seedSampleData();
  }

  /// One-time seed of the Figma example data (meta/seed.version below
  /// AppConstants.seedVersion). Not awaited by anything: the banner shows
  /// while it runs; a failure → snackbar + debugPrint (retried on the next
  /// dashboard visit, since meta/seed is written only with the data).
  Future<void> seedSampleData() async {
    try {
      if (!await _seed.needsSeed()) return;
      // Only the demo admin (AppConstants.demoAdminPhone) seeds.
      if (!await _seed.isDemoAdmin(_auth.currentUid)) return;
      isSeeding.value = true;
      await _seed.seed(adminUid: _auth.currentUid);
    } catch (e) {
      debugPrint('[Seed] failed: $e');
      AppSnackbars.error(
        FirestoreWrites.messageFor(e),
        title: AppStrings.seedFailed,
      );
    } finally {
      isSeeding.value = false;
    }
  }

  /// Counts + new orders from all orders (any order; the new list is
  /// returned newest first).
  static ({int total, int completed, List<OrderModel> newOrders}) summarize(
    List<OrderModel> orders,
  ) => (
    total: orders.length,
    completed: orders.where((o) => o.isDelivered).length,
    newOrders: OrderService.newestFirst(
      orders.where((o) => o.status == OrderStatus.newOrder).toList(),
    ),
  );

  /// "requires an index": print the full link (open it once) and tell the
  /// admin. Other errors keep the last values.
  void _onOrdersError(Object error) {
    final link = FirestoreErrors.indexLink(error);
    if (link == null) return;
    debugPrint('Firestore index needed. Open this link once: $link');
    _showError(AppStrings.indexNeeded);
  }

  /// Confirm → 'cancelled' (written, not awaited) → snackbar. The card
  /// leaves the list when the stream updates.
  Future<void> cancelOrder(OrderModel order) =>
      _actions.change(order, OrderStatus.cancelled);

  // ───────── "RUNNING ORDERS" / "ORDER REQUEST" (+ their sheet) ─────────

  /// Status 'processing' count.
  int get runningCount =>
      allOrders.where((o) => o.status == OrderStatus.processing).length;

  /// Status 'new' count.
  int get requestCount =>
      allOrders.where((o) => o.status == OrderStatus.newOrder).length;

  /// Rows of the sheet for [kind]: orders with that status, newest first.
  /// Read inside Obx (a row leaves the sheet as soon as its status
  /// changes).
  List<OrderModel> sheetOrders(OrdersSheetKind kind) =>
      OrderService.newestFirst(
        allOrders.where((o) => o.status == kind.status).toList(),
      );

  /// Sheet title count = the stat card's number.
  int sheetCount(OrdersSheetKind kind) =>
      kind == OrdersSheetKind.running ? runningCount : requestCount;

  /// Live products (category + image of an order's first item).
  final products = <ProductModel>[].obs;
  StreamSubscription<List<ProductModel>>? _productsSub;

  ProductModel? _productOf(OrderModel order) {
    if (order.items.isEmpty) return null;
    final id = order.items.first.productId;
    return products.firstWhereOrNull((p) => p.id == id);
  }

  /// "#Breakfast": the first item's category ('' when unknown).
  String categoryFor(OrderModel order) => _productOf(order)?.categoryName ?? '';

  /// The first item's image: the product's upload, else the asset stored
  /// on the order line; both null → grey placeholder.
  ({String? base64, String? asset}) imageFor(OrderModel order) {
    if (order.items.isEmpty) return (base64: null, asset: null);
    final product = _productOf(order);
    final asset = order.items.first.image;
    return (
      base64: product?.imageBase64,
      asset: asset.isNotEmpty ? asset : product?.imageAsset,
    );
  }

  void openRunningOrders() => _openSheet(OrdersSheetKind.running);
  void openOrderRequests() => _openSheet(OrdersSheetKind.requests);

  void _openSheet(OrdersSheetKind kind) => Get.bottomSheet<void>(
    OrdersSheet(kind: kind),
    isScrollControlled: true,
    barrierColor: AppColors.sheetBarrier,
    backgroundColor: Colors.transparent,
  );

  /// Sheet buttons: confirm → status (+ statusUpdatedAt) written, not
  /// awaited → snackbar; the row leaves the sheet.
  Future<void> changeFromSheet(OrderModel order, String to) =>
      _actions.change(order, to);

  // ───────── Notifications bell ─────────

  /// Red dot: a new order newer than the last visit to Notifications, or
  /// Notifications never opened.
  bool get hasUnseenNotifications {
    final seen = _seen.lastSeen.value;
    return newOrders.any(
      (o) => seen == null || (o.createdAt ?? now).isAfter(seen),
    );
  }

  void openNotifications() => Get.toNamed(AppRoutes.adminNotifications);

  /// Admin Order Summary for [order].
  void viewOrder(OrderModel order) =>
      Get.toNamed(AppRoutes.adminOrderSummary, arguments: order);

  void _showError(String message) => Get.snackbar(
    AppStrings.errorTitle,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: AppColors.error,
    colorText: AppColors.white,
  );

  @override
  void onClose() {
    _ordersSub?.cancel();
    _productsSub?.cancel();
    super.onClose();
  }
}
