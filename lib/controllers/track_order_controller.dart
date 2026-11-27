import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../data/sample_orders.dart';
import '../models/order_model.dart';
import '../services/auth_service.dart';
import '../services/launcher_service.dart';
import '../services/location_service.dart';
import '../services/order_service.dart';
import '../services/route_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/tracking.dart';
import '../widgets/app_dialogs.dart';

/// Track Order (route argument = the OrderModel): real map (CARTO tiles),
/// OSRM road route canteen → delivery, courier (live from the order doc,
/// else simulated along the route), ETA + timeline.
class TrackOrderController extends GetxController {
  TrackOrderController(
    this._auth,
    this._orders,
    this._routes,
    this._location,
    this._launcher, {
    OrderModel? order,
  }) : order =
           order ??
           (Get.arguments is OrderModel
               ? Get.arguments as OrderModel
               : SampleOrders.ongoing.first);

  final AuthService _auth;
  final OrderService _orders;
  final RouteService _routes;
  final LocationService _location;
  final LauncherService _launcher;

  final OrderModel order;
  late final bool isSample = SampleOrders.isSample(order);

  /// When the order was placed (samples: 2 minutes before opening).
  late final DateTime orderedAt = isSample
      ? clock.now().subtract(AppConstants.sampleOrderAge)
      : (order.createdAt ?? clock.now());

  static const LatLng canteenLocation = AppConstants.canteenLocation;

  final deliveryLocation = Rxn<LatLng>();
  final routePoints = <LatLng>[].obs;

  /// True when the road route failed and a dashed straight line is shown.
  final isRouteFallback = false.obs;
  final courierLocation = Rxn<LatLng>();
  final isLoadingRoute = true.obs;

  final remainingMins = 0.obs;
  final currentStep = 0.obs;

  /// Current sheet height in px (from the view), for camera padding and
  /// the attribution position.
  final sheetHeight = AppSizes.toSheetMin.obs;

  final mapController = MapController();
  bool _mapReady = false;
  bool _liveCourier = false;

  Timer? _clockTimer;
  Timer? _courierTimer;
  StreamSubscription<OrderModel?>? _orderSub;

  String get orderedAtText => Tracking.orderedAtText(orderedAt);

  /// Item lines: ("2x", "Burger") per order line.
  List<(String, String)> get itemLines => [
    for (final i in order.items) (AppStrings.itemLineQty(i.quantity), i.name),
  ];

  String get remainingText => remainingMins.value == 0
      ? AppStrings.arriving
      : AppStrings.remainingMins(remainingMins.value);

  int get elapsedMins => Tracking.elapsedMins(orderedAt, clock.now());

  @override
  void onInit() {
    super.onInit();
    _tick();
    _clockTimer = Timer.periodic(AppConstants.trackRefresh, (_) => _tick());
    courierLocation.value = canteenLocation;
    _listenCourier();
    _prepareMap();
  }

  /// remainingMins + currentStep from the elapsed minutes.
  void _tick() {
    final elapsed = elapsedMins;
    remainingMins.value = Tracking.remainingMins(
      order.expectedDeliveryMins,
      elapsed,
    );
    currentStep.value = Tracking.currentStep(elapsed);
  }

  // ───────── Delivery location + route ─────────

  Future<void> _prepareMap() async {
    deliveryLocation.value = order.deliveryLocation ?? await _deviceLocation();
    final delivery = deliveryLocation.value;
    if (delivery != null) await _loadRoute(delivery);
    isLoadingRoute.value = false;
    _updateSimulatedCourier();
    _startSimulation();
    fitRoute();
  }

  /// Device location with the error dialogs; null if unavailable (the map
  /// then centres on the canteen).
  Future<LatLng?> _deviceLocation() async {
    final result = await _location.currentLocation();
    switch (result.status) {
      case LocationStatus.ok:
        return result.position;
      case LocationStatus.serviceDisabled:
        if (await AppDialogs.confirm(
          title: AppStrings.locationOffTitle,
          message: AppStrings.locationOffMessage,
          confirmText: AppStrings.turnOn,
        )) {
          await _location.openLocationSettings();
        }
      case LocationStatus.deniedForever:
        if (await AppDialogs.confirm(
          title: AppStrings.locationDeniedTitle,
          message: AppStrings.locationDeniedMessage,
          confirmText: AppStrings.openSettings,
        )) {
          await _location.openAppSettings();
        }
      case LocationStatus.denied:
      case LocationStatus.error:
        _info(AppStrings.locationTitle, AppStrings.locationUnavailable);
    }
    return null;
  }

  Future<void> _loadRoute(LatLng delivery) async {
    try {
      routePoints.assignAll(
        await _routes.fetchRoute(canteenLocation, delivery),
      );
      isRouteFallback.value = false;
    } on RouteFailure catch (e) {
      routePoints.assignAll([canteenLocation, delivery]);
      isRouteFallback.value = true;
      _info(
        AppStrings.routeTitle,
        e.reason == RouteFailureReason.offline
            ? AppStrings.noInternetRoute
            : AppStrings.routeUnavailable,
      );
    }
  }

  // ───────── Courier ─────────

  /// Real orders: follow courierLat / courierLng from the order doc (set
  /// by a future rider app). Until they exist, the courier is simulated.
  void _listenCourier() {
    final uid = _auth.currentUid;
    if (isSample || uid == null) return;
    _orderSub = _orders.watchOrder(uid, order.orderId).listen((live) {
      final position = live?.courierLocation;
      if (position == null) return;
      _liveCourier = true;
      _courierTimer?.cancel();
      courierLocation.value = position;
    }, onError: (Object _) {});
  }

  void _startSimulation() {
    if (_liveCourier) return;
    _courierTimer ??= Timer.periodic(
      AppConstants.courierTick,
      (_) => _updateSimulatedCourier(),
    );
  }

  /// At the canteen until minute 10, then along the route by the elapsed
  /// fraction up to expectedDeliveryMins.
  void _updateSimulatedCourier() {
    if (_liveCourier) return;
    final fraction = Tracking.courierFraction(
      clock.now().difference(orderedAt),
      order.expectedDeliveryMins,
    );
    courierLocation.value =
        Tracking.pointAlong(routePoints, fraction) ?? canteenLocation;
  }

  // ───────── Camera ─────────

  void onMapReady() {
    _mapReady = true;
    fitRoute();
  }

  /// Sheet moved (px). Re-fits when it rests on a snap size.
  void onSheetChanged(double heightPx, {required bool snapped}) {
    sheetHeight.value = heightPx;
    if (snapped) fitRoute();
  }

  /// Fits the route (or canteen + delivery) with padding top 120, sides
  /// 40, bottom = sheet height + 20; a single point is centred.
  void fitRoute() {
    if (!_mapReady) return;
    final points = <LatLng>[
      ...routePoints,
      if (routePoints.isEmpty) canteenLocation,
      if (routePoints.isEmpty && deliveryLocation.value != null)
        deliveryLocation.value!,
    ];
    try {
      if (points.length < 2) {
        mapController.move(points.first, AppConstants.mapSinglePointZoom);
        return;
      }
      mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          maxZoom: AppConstants.mapMaxFitZoom,
          padding: EdgeInsets.only(
            top: AppSizes.toFitTop,
            left: AppSizes.toFitSides,
            right: AppSizes.toFitSides,
            bottom: sheetHeight.value + AppSizes.toFitAboveSheet,
          ),
        ),
      );
    } catch (_) {
      // Map not laid out yet; the next snap / recenter fits again.
    }
  }

  // ───────── Actions ─────────

  void goBack() => Get.back();

  Future<void> callCourier() async {
    if (!await _launcher.call(AppConstants.courierPhone)) {
      Get.snackbar(
        AppStrings.errorTitle,
        AppStrings.callFailed,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    }
  }

  void _info(String title, String message) =>
      Get.snackbar(title, message, snackPosition: SnackPosition.TOP);

  @override
  void onClose() {
    _clockTimer?.cancel();
    _courierTimer?.cancel();
    _orderSub?.cancel();
    mapController.dispose();
    super.onClose();
  }
}
