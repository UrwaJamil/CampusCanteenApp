import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import 'package:smart_canteen/utils/tracking.dart';
import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/track_order_controller.dart';
import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/services/location_service.dart';
import 'package:smart_canteen/services/route_service.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_constants.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/views/profile/profile_view.dart';
import 'package:smart_canteen/views/track_order/track_order_view.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/map_markers.dart';
import 'package:smart_canteen/widgets/profile_order_card.dart';

import 'helpers/fakes.dart';

const _uid = 'test-uid';

/// The screen never "settles" (pulsing delivery marker): step time instead.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openProfile(WidgetTester tester) async {
  await tester.pumpWidget(const SmartCanteenApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.navProfile));
  await tester.pumpAndSettle();
}

/// The user's own Figma "Tracking" order: 3 x Peri Peri Pizza Small
/// (Rs 1,500), processing, placed 2 minutes ago, no saved delivery point
/// (the device location is used).
OrderModel _trackOrder(int id, DateTime placed, String status) => OrderModel(
  orderId: id,
  items: const [
    OrderItem(
      name: AppStrings.periPeriPizzaSmall,
      price: 500,
      quantity: 3,
      image: AppAssets.bigPizza,
      productId: 'seed_pizza_1',
    ),
  ],
  itemsCount: 3,
  subtotal: 1500,
  deliveryCharges: 0,
  total: 1500,
  address: SeedData.address,
  instructions: SeedData.instructions,
  paymentMethod: PaymentMethod.card.name,
  createdAt: placed,
  statusUpdatedAt: placed,
  status: status,
);

/// Signed-in user with one ongoing order (newest) and one delivered one,
/// both in Firestore (the fake).
void _userWithOrders() {
  registerFakeAuth();
  final now = clock.now();
  fakes.orders
    ..seed(
      _uid,
      _trackOrder(
        1947034,
        now.subtract(const Duration(minutes: 2)),
        OrderStatus.processing,
      ),
    )
    ..seed(
      _uid,
      _trackOrder(
        1947035,
        now.subtract(const Duration(days: 1)),
        OrderStatus.delivered,
      ),
    );
}

/// Profile → first Ongoing card → Track Order.
Future<void> _openTracking(WidgetTester tester) async {
  await _openProfile(tester);
  await tester.tap(find.byType(ProfileOrderCard).first);
  await _settle(tester);
  expect(find.byType(TrackOrderView), findsOneWidget);
}

/// Leaves the screen and lets its timers / snackbars finish.
Future<void> _close(WidgetTester tester) async {
  Get.find<TrackOrderController>().goBack();
  await _settle(tester);
  await tester.pump(const Duration(seconds: 4));
  await tester.pump(const Duration(seconds: 1));
}

Finder _icon(String asset) =>
    find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset);

Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

/// Drags the SHEET (from just below its top edge; the
/// DraggableScrollableSheet widget itself spans the whole screen) up by
/// [dy] and lets it snap.
Future<void> _dragSheet(WidgetTester tester, double dy) async {
  final top = _sheetRect(tester).top;
  await tester.dragFrom(Offset(375 / 2, top + 20), Offset(0, dy));
  await _settle(tester);
}

/// Expands the sheet to its upper snap.
Future<void> _expand(WidgetTester tester) => _dragSheet(tester, -600);

Rect _sheetRect(WidgetTester tester) => tester.getRect(
  _in(find.byType(DraggableScrollableSheet), find.byType(DecoratedBox)).first,
);

List<Marker> _markers(WidgetTester tester) =>
    tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers;

List<Polyline> _polylines(WidgetTester tester) =>
    tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines;

void main() {
  tearDown(Get.reset);

  group('Entry', () {
    testWidgets('Ongoing card opens Track Order; History cards do not', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      await _openProfile(tester);
      // History first: tapping a card stays on Profile.
      await tester.tap(
        find.descendant(
          of: find.byType(ProfileView),
          matching: find.text(AppStrings.history),
        ),
      );
      await tester.pump();
      await tester.tapAt(
        tester.getTopLeft(find.byType(ProfileOrderCard).first) +
            const Offset(20, 20),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TrackOrderView), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(ProfileView),
          matching: find.text(AppStrings.ongoing),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(ProfileOrderCard).first);
      await _settle(tester);
      expect(find.byType(TrackOrderView), findsOneWidget);
      expect(Get.find<TrackOrderController>().order.orderId, 1947034);
      await _close(tester);
      expect(find.byType(TrackOrderView), findsNothing);
    });
  });

  group('Layout', () {
    testWidgets('collapsed (Tracking_01): Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      await _openTracking(tester);
      expect(find.text(AppStrings.navHome), findsNothing); // no bottom nav

      // Back 45 circle at (23, 49); title at x 85, centred with it.
      final back = tester.getRect(
        find
            .ancestor(
              of: _icon(AppAssets.iconBackWhite),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(back, const Rect.fromLTWH(23, 49, 45, 45));
      expect(
        tester.getSize(_icon(AppAssets.iconBackWhite)),
        const Size(16, 16),
      );
      final title = find.text(AppStrings.trackOrder);
      expect(tester.getTopLeft(title).dx, 85);
      expect(tester.getCenter(title).dy, back.center.dy);
      expect(tester.widget<Text>(title).style, AppTextStyles.trackTitle);
      expect(tester.widget<Text>(title).style!.fontFamily, 'Sen');

      // Recenter 40 at right 23, centred with the back button.
      final recenter = tester.getRect(
        find
            .ancestor(
              of: find.byIcon(Icons.my_location),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(recenter.size, const Size(40, 40));
      expect(375 - recenter.right, 23);
      expect(recenter.center.dy, back.center.dy);

      // Sheet: 157 high, top radius 24.
      final sheet = _sheetRect(tester);
      expect(sheet.top, 812 - 157);
      expect(sheet.width, 375);

      // Handle 60 x 5 centred, 8 from the sheet top.
      final handle = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints?.maxWidth == 60 &&
              w.constraints?.maxHeight == 5,
        ),
      );
      expect(handle.top - sheet.top, 8);
      expect(handle.center.dx, 375 / 2);

      // Header 20 below the handle: thumbnail 64 r8 + name at x 99.
      final thumb = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == AppAssets.restaurantThumb,
        ),
      );
      expect(thumb, Rect.fromLTWH(23, handle.bottom + 20, 64, 64));
      final name = find.text(AppConstants.canteenName);
      expect(tester.getTopLeft(name), Offset(23 + 64 + 12, thumb.top));
      expect(tester.widget<Text>(name).style, AppTextStyles.trackCanteen);
      final ordered = find.textContaining('Ordered At ');
      expect(tester.widget<Text>(ordered).style, AppTextStyles.trackOrdered);
      expect(tester.getTopLeft(ordered).dy - tester.getBottomLeft(name).dy, 4);
      expect(
        find.textContaining('3x Peri Peri Pizza Small', findRichText: true),
        findsOneWidget,
      );

      // Collapsed = header only: the ETA text starts at the screen bottom.
      expect(
        tester.getTopLeft(find.text('18 min')).dy,
        greaterThanOrEqualTo(812 - 0.5),
      );

      // Map: canteen + delivery + courier markers, road route (2 lines).
      expect(find.byType(CanteenMarker), findsOneWidget);
      expect(find.byType(DeliveryMarker), findsOneWidget);
      expect(find.byType(CourierMarker), findsOneWidget);
      final lines = _polylines(tester);
      expect(lines, hasLength(2));
      expect(lines[0].strokeWidth, 7);
      expect(lines[0].color, AppColors.routeYellow);
      expect(lines[1].strokeWidth, 4);
      expect(lines[1].color, AppColors.routeOrange);
      expect(find.byType(RichAttributionWidget), findsOneWidget);
      // No saved delivery point → device location used.
      expect(fakes.location.calls, 1);
      expect(fakes.routes.calls, 1);
      expect(
        Get.find<TrackOrderController>().deliveryLocation.value,
        FakeLocationService.testDevice,
      );
      await _close(tester);
    });

    testWidgets('expanded (Tracking_02): ETA, timeline, courier bar', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      await _openTracking(tester);
      await _expand(tester);

      final sheet = _sheetRect(tester);
      expect(sheet.top, 812 - 573);

      // Ordered 2 minutes ago → 18 min, step 1 (preparing) active.
      final eta = find.text('18 min');
      expect(tester.widget<Text>(eta).style, AppTextStyles.trackRemaining);
      expect(tester.getCenter(eta).dx, 375 / 2);
      final label = find.text(AppStrings.estimatedDeliveryTime);
      expect(tester.widget<Text>(label).style, AppTextStyles.trackEtaLabel);
      expect(tester.getTopLeft(label).dy - tester.getBottomLeft(eta).dy, 4);

      // Timeline: rows of 47, icons 16 at x 33, texts 16 to the right.
      final done = _icon(AppAssets.iconStepDone);
      final active = _icon(AppAssets.iconStepActive);
      final pending = _icon(AppAssets.iconStepPending);
      expect(done, findsOneWidget);
      expect(active, findsOneWidget);
      expect(pending, findsNWidgets(2));
      final doneRect = tester.getRect(done);
      final activeRect = tester.getRect(active);
      expect(doneRect.size, const Size(16, 16));
      expect(doneRect.left, 23 + 10);
      expect(activeRect.top - doneRect.top, 47);
      expect(tester.getTopLeft(label).dy + 0, lessThan(doneRect.top));
      final received = find.text(AppStrings.stepReceived);
      expect(tester.getTopLeft(received).dx, doneRect.right + 16);
      expect(tester.getCenter(received).dy, doneRect.center.dy);
      expect(tester.widget<Text>(received).style, AppTextStyles.trackStepDone);
      expect(
        tester.widget<Text>(find.text(AppStrings.stepPreparing)).style,
        AppTextStyles.trackStepDone,
      );
      expect(
        tester.widget<Text>(find.text(AppStrings.stepPickedUp)).style,
        AppTextStyles.trackStepPending,
      );
      // Lines: received→preparing orange (lower step active), then grey.
      Color lineColor(int i) => tester
          .widgetList<Container>(
            find.byWidgetPredicate(
              (w) => w is Container && w.constraints?.maxWidth == 1.5,
            ),
          )
          .elementAt(i)
          .color!;
      expect(lineColor(0), AppColors.routeOrange);
      expect(lineColor(1), AppColors.stepPendingLine);
      expect(lineColor(2), AppColors.stepPendingLine);

      // Courier bar at the bottom of the sheet: 115 high, call at x 238.
      final photo = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == AppAssets.courierPhoto,
        ),
      );
      expect(photo.size, const Size(52, 52));
      expect(photo.left, 35);
      expect(photo.center.dy, closeTo(812 - 115 / 2, 0.5));
      final courierName = find.text(AppConstants.courierName);
      expect(tester.getTopLeft(courierName).dx, 35 + 52 + 12);
      expect(
        tester.widget<Text>(courierName).style,
        AppTextStyles.trackCourierName,
      );
      final call = tester.getRect(
        find
            .ancestor(
              of: _icon(AppAssets.iconPhoneWhite),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(call.size, const Size(45, 45));
      expect(call.left, 238);
      expect(call.center.dy, photo.center.dy);
      expect(
        tester.getSize(_icon(AppAssets.iconPhoneWhite)),
        const Size(18, 18),
      );

      await tester.tap(_icon(AppAssets.iconPhoneWhite));
      await tester.pump();
      expect(fakes.launcher.calledNumbers, [AppConstants.courierPhone]);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('call fails → snackbar', (tester) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      fakes.launcher.succeed = false;
      await _openTracking(tester);
      await _expand(tester);
      await tester.tap(_icon(AppAssets.iconPhoneWhite));
      await tester.pump();
      expect(find.text(AppStrings.callFailed), findsOneWidget);
      await _close(tester);
    });
  });

  group('Real orders', () {
    testWidgets('saved delivery location, step by status, live courier', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      const delivery = LatLng(28.42, 70.30);
      final order = _trackOrder(1, clock.now(), OrderStatus.processing)
          .copyWith(
            createdAt: clock.now().subtract(const Duration(minutes: 12)),
          )
          .withDelivery(delivery);
      final real = OrderModel.fromMap({...order.toMap(), 'orderId': 7654321});
      // Ordered 12 min ago, processing for 9 min.
      fakes.orders.seed(
        _uid,
        real.copyWith(
          createdAt: clock.now().subtract(const Duration(minutes: 12)),
          status: OrderStatus.processing,
          statusUpdatedAt: clock.now().subtract(const Duration(minutes: 9)),
        ),
      );
      await _openTracking(tester);

      final c = Get.find<TrackOrderController>();
      expect(c.order.orderId, 7654321);
      expect(fakes.location.calls, 0); // order's own delivery point
      expect(c.deliveryLocation.value, delivery);
      expect(c.currentStep.value, 2); // processing 8–14 min → picked up
      expect(c.remainingMins.value, 8);
      // Simulated courier left the canteen (minute 12 of 20 → 25%).
      final simulated = c.courierLocation.value!;
      expect(simulated, isNot(AppConstants.canteenLocation));

      // A future rider app writes courierLat / courierLng → followed live.
      const live = LatLng(28.40, 70.33);
      fakes.orders.moveCourier(_uid, 7654321, live);
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.courierLocation.value, live);
      expect(_markers(tester).last.point, live);
      // Simulation no longer moves it.
      await tester.pump(const Duration(seconds: 6));
      expect(c.courierLocation.value, live);

      // 30 s refresh: after 6 more minutes (processing 15) → arriving
      // soon, 2 min left.
      await tester.pump(const Duration(minutes: 6));
      expect(c.currentStep.value, 3);
      expect(c.remainingMins.value, 2);

      // The admin marks it delivered → every step done, 0 min (live).
      await fakes.orders.updateStatus(_uid, '7654321', OrderStatus.delivered);
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.status.value, OrderStatus.delivered);
      expect(c.currentStep.value, Tracking.stepCount);
      expect(c.remainingMins.value, 0);
      await _close(tester);
    });

    testWidgets('Pay & Confirm saves deliveryLat / deliveryLng', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.navCart));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.proceedToOrder));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.paypal));
      await tester.pump();
      await tester.tap(find.text(AppStrings.payAndConfirm));
      await tester.pumpAndSettle();
      final saved = fakes.orders.ordersOf(_uid).single;
      expect(saved.deliveryLocation, FakeLocationService.testDevice);
      expect(saved.courierLocation, isNull);
    });

    testWidgets('location refused at payment → saved without a location', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      fakes.location.result = const LocationResult(LocationStatus.denied);
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.navCart));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.proceedToOrder));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.paypal));
      await tester.pump();
      await tester.tap(find.text(AppStrings.payAndConfirm));
      await tester.pumpAndSettle();
      final saved = fakes.orders.ordersOf(_uid).single;
      expect(saved.deliveryLat, isNull);
      expect(saved.deliveryLng, isNull);
    });
  });

  group('Errors', () {
    testWidgets('OSRM offline → dashed straight line + snackbar', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      fakes.routes.failWith = const RouteFailure(RouteFailureReason.offline);
      await _openTracking(tester);
      expect(find.text(AppStrings.noInternetRoute), findsOneWidget);
      final lines = _polylines(tester);
      expect(lines, hasLength(1));
      expect(lines.single.points, [
        AppConstants.canteenLocation,
        FakeLocationService.testDevice,
      ]);
      expect(lines.single.pattern, isNot(const StrokePattern.solid()));
      // Markers still shown.
      expect(find.byType(DeliveryMarker), findsOneWidget);
      await _close(tester);
    });

    testWidgets('OSRM server error → "Road route unavailable"', (tester) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      fakes.routes.failWith = const RouteFailure(RouteFailureReason.server);
      await _openTracking(tester);
      expect(find.text(AppStrings.routeUnavailable), findsOneWidget);
      await _close(tester);
    });

    testWidgets('permission permanently denied → Open settings dialog', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      fakes.location.result = const LocationResult(
        LocationStatus.deniedForever,
      );
      await _openTracking(tester);
      expect(find.text(AppStrings.locationDeniedTitle), findsOneWidget);
      await tester.tap(
        _in(find.byType(AlertDialog), find.text(AppStrings.openSettings)),
      );
      await _settle(tester);
      expect(fakes.location.openAppSettingsCalls, 1);
      // No delivery point → no route, map on the canteen.
      expect(fakes.routes.calls, 0);
      expect(find.byType(DeliveryMarker), findsNothing);
      expect(find.byType(CanteenMarker), findsOneWidget);
      expect(
        Get.find<TrackOrderController>().courierLocation.value,
        AppConstants.canteenLocation,
      );
      await _close(tester);
    });

    testWidgets('location services off → Turn on dialog', (tester) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      fakes.location.result = const LocationResult(
        LocationStatus.serviceDisabled,
      );
      await _openTracking(tester);
      expect(find.text(AppStrings.locationOffTitle), findsOneWidget);
      await tester.tap(
        _in(find.byType(AlertDialog), find.text(AppStrings.turnOn)),
      );
      await _settle(tester);
      expect(fakes.location.openLocationSettingsCalls, 1);
      await _close(tester);
    });

    testWidgets('permission denied → snackbar, centred on the canteen', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      _userWithOrders();
      fakes.location.result = const LocationResult(LocationStatus.denied);
      await _openTracking(tester);
      expect(find.text(AppStrings.locationUnavailable), findsOneWidget);
      expect(find.byType(DeliveryMarker), findsNothing);
      await _close(tester);
    });
  });

  group('No overflow', () {
    for (final size in [figmaFrame, smallPhone]) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';
      testWidgets('collapsed + expanded + recenter at $label', (tester) async {
        useScreen(tester, size);
        _userWithOrders();
        await _openTracking(tester);
        expect(tester.takeException(), isNull);
        expect(_sheetRect(tester).top, size.height - 157);

        await _expand(tester);
        expect(tester.takeException(), isNull);
        // The expanded sheet never covers the back button.
        final backBottom = 44 + 5 + 45.0;
        expect(_sheetRect(tester).top, greaterThan(backBottom));
        // Content scrolls inside the sheet to the courier bar.
        await _dragSheet(tester, -600);
        expect(tester.takeException(), isNull);
        expect(find.text(AppConstants.courierName), findsOneWidget);

        await tester.tap(find.byIcon(Icons.my_location));
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _close(tester);
      });
    }
  });
}
