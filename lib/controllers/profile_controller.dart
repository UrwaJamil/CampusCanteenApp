import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../data/sample_orders.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/order_service.dart';
import '../services/profile_service.dart';
import '../utils/app_constants.dart';
import '../utils/app_strings.dart';
import 'cart_controller.dart';

/// Profile tab (inside HomeView): live user doc, live orders split into
/// Ongoing / History, Re-Order, Settings, Edit Profile.
class ProfileController extends GetxController {
  ProfileController(
    this._auth,
    this._profile,
    this._orders,
    this._cart, {
    this.onShowCartTab,
  });

  final AuthService _auth;
  final ProfileService _profile;
  final OrderService _orders;
  final CartController _cart;

  /// Switches HomeView's bottom nav to the Cart tab (set by HomeBinding).
  final VoidCallback? onShowCartTab;

  static const int tabOngoing = 0;
  static const int tabHistory = 1;

  final user = Rxn<UserModel>();
  final ongoingOrders = <OrderModel>[].obs;
  final historyOrders = <OrderModel>[].obs;
  final tabIndex = tabOngoing.obs;

  List<OrderModel> _allOrders = const [];
  StreamSubscription<UserModel?>? _userSub;
  StreamSubscription<List<OrderModel>>? _ordersSub;
  Timer? _ticker;

  String get fullName => user.value?.fullName ?? '';
  String get email => user.value?.email ?? '';
  String get phone => user.value?.phone ?? '';
  String get photoBase64 => user.value?.photoBase64 ?? '';

  /// "addressLine, city, state, zipCode, country", empty parts skipped.
  String get address {
    final u = user.value;
    if (u == null) return '';
    return [
      u.addressLine,
      u.city,
      u.state,
      u.zipCode,
      u.country,
    ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(', ');
  }

  /// Current time (package:clock, so tests can fake it).
  DateTime get now => clock.now();

  @override
  void onInit() {
    super.onInit();
    final uid = _auth.currentUid;
    if (uid == null) return; // HomeController sends the user to Sign In.
    _userSub = _profile
        .watchUser(uid)
        .listen((value) => user.value = value, onError: (Object _) {});
    _ordersSub = _orders.watchOrders(uid).listen((orders) {
      _allOrders = orders;
      recompute();
    }, onError: (Object _) {});
  }

  /// What a tab shows: its real orders, or (only while that tab has none
  /// and [SampleOrders.enabled]) the 4 Figma sample orders. Read in Obx.
  List<OrderModel> visibleOrders(int tab) {
    final real = tab == tabHistory ? historyOrders : ongoingOrders;
    if (real.isNotEmpty || !SampleOrders.enabled) return real;
    return tab == tabHistory ? SampleOrders.history : SampleOrders.ongoing;
  }

  /// Splits the REAL orders at [now] (samples never drive the timer).
  /// While something is ongoing, re-runs every minute so orders move to
  /// History on time; stops when none is left.
  void recompute() {
    final split = OrderModel.split(_allOrders, now);
    ongoingOrders.assignAll(split.ongoing);
    historyOrders.assignAll(split.history);
    if (split.ongoing.isEmpty) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _ticker ??= Timer.periodic(
        AppConstants.orderStatusRefresh,
        (_) => recompute(),
      );
    }
  }

  void selectTab(int index) => tabIndex.value = index;

  /// Adds every item of [order] back to the cart (merging with the same
  /// product) and switches to the Cart tab.
  void reOrder(OrderModel order) {
    for (final item in order.items) {
      _cart.addItem(
        ProductModel(
          id: item.productId.isNotEmpty
              ? item.productId
              : '${item.name}-${item.price}',
          name: item.name,
          price: item.price,
          image: item.image,
        ),
        item.quantity,
      );
    }
    onShowCartTab?.call();
    Get.snackbar(
      AppStrings.itemsAddedToCart,
      AppStrings.reOrderMessage(AppStrings.orderIdValue(order.orderId)),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void openEditProfile() => Get.toNamed(AppRoutes.editProfile);

  /// Ongoing card (sample orders too) → Track Order. History cards don't
  /// open it.
  void openTracking(OrderModel order) =>
      Get.toNamed(AppRoutes.trackOrder, arguments: order);

  /// Gear icon → Settings screen (Log Out lives there now).
  void openSettings() => Get.toNamed(AppRoutes.settings);

  @override
  void onClose() {
    _userSub?.cancel();
    _ordersSub?.cancel();
    _ticker?.cancel();
    super.onClose();
  }
}
