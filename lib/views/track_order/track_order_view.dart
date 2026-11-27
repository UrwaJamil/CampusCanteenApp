import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';

import '../../controllers/track_order_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_icons.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/tracking.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/map_markers.dart';

/// Figma "Tracking Order_01" (sheet collapsed) + "Tracking Order_02" (sheet
/// expanded) as ONE screen: a real map (flutter_map, CARTO light tiles)
/// behind everything, back button + title + recenter on top, and a
/// snapping DraggableScrollableSheet (157 px ↔ 573 px). All text is Sen.
class TrackOrderView extends GetView<TrackOrderController> {
  const TrackOrderView({super.key});

  /// Tests swap the network tiles for blank ones.
  @visibleForTesting
  static TileProvider? tileProviderOverride;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenH = media.size.height;
    final safeTop = media.padding.top;

    // Sheet extents from px; the expanded sheet stays below the back button.
    final topBarBottom =
        safeTop + AppSizes.toBackTopInSafeArea + AppSizes.toBackSize;
    final maxPx = math.max(
      AppSizes.toSheetMin,
      math.min(
        AppSizes.toSheetMax,
        screenH - topBarBottom - AppSizes.toSheetTopClearance,
      ),
    );
    final minFrac = AppSizes.toSheetMin / screenH;
    final maxFrac = maxPx / screenH;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark, // dark status bar icons
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: _TrackMap()),
            Positioned(
              left: AppSizes.toBackLeft,
              top: safeTop + AppSizes.toBackTopInSafeArea,
              child: _BackButton(onTap: controller.goBack),
            ),
            Positioned(
              left: AppSizes.toTitleLeft,
              right:
                  AppSizes.toRecenterRight +
                  AppSizes.toRecenterSize +
                  AppSizes.toThumbToText,
              top: safeTop + AppSizes.toBackTopInSafeArea,
              height: AppSizes.toBackSize,
              child: const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.trackOrder,
                  style: AppTextStyles.trackTitle,
                  maxLines: 1,
                ),
              ),
            ),
            Positioned(
              right: AppSizes.toRecenterRight,
              top: safeTop + AppSizes.toRecenterTopInSafeArea,
              child: _RecenterButton(onTap: controller.fitRoute),
            ),
            NotificationListener<DraggableScrollableNotification>(
              onNotification: (n) {
                const eps = 0.002;
                controller.onSheetChanged(
                  n.extent * screenH,
                  snapped:
                      (n.extent - minFrac).abs() < eps ||
                      (n.extent - maxFrac).abs() < eps,
                );
                return false;
              },
              child: DraggableScrollableSheet(
                initialChildSize: minFrac,
                minChildSize: minFrac,
                maxChildSize: maxFrac,
                snap: true,
                builder: (_, scroll) => _Sheet(scroll: scroll),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Map ─────────────────────────

class _TrackMap extends GetView<TrackOrderController> {
  const _TrackMap();

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller.mapController,
      options: MapOptions(
        initialCenter: TrackOrderController.canteenLocation,
        initialZoom: AppConstants.mapSinglePointZoom - 2,
        onMapReady: controller.onMapReady,
      ),
      children: [
        TileLayer(
          urlTemplate: AppConstants.mapTileUrl,
          subdomains: AppConstants.mapTileSubdomains,
          retinaMode: RetinaMode.isHighDensity(context),
          userAgentPackageName: AppConstants.appId,
          tileProvider: TrackOrderView.tileProviderOverride,
        ),
        Obx(() => PolylineLayer(polylines: _polylines())),
        Obx(() {
          final delivery = controller.deliveryLocation.value;
          final courier = controller.courierLocation.value;
          return MarkerLayer(
            markers: [
              const Marker(
                point: TrackOrderController.canteenLocation,
                width: AppSizes.toCanteenMarkerSize,
                height: AppSizes.toCanteenMarkerSize,
                child: CanteenMarker(),
              ),
              if (delivery != null)
                Marker(
                  point: delivery,
                  width: AppSizes.toDeliveryMarkerBox,
                  height: AppSizes.toDeliveryMarkerBox,
                  child: const DeliveryMarker(),
                ),
              if (courier != null)
                Marker(
                  point: courier,
                  width: CourierMarker.size,
                  height: CourierMarker.size,
                  child: const CourierMarker(),
                ),
            ],
          );
        }),
        // Required attribution, just above the sheet.
        Obx(
          () => Padding(
            padding: EdgeInsets.only(
              bottom: controller.sheetHeight.value + AppSizes.toAttributionGap,
            ),
            child: const RichAttributionWidget(
              showFlutterMapAttribution: false,
              attributions: [
                TextSourceAttribution(AppConstants.mapAttributionOsm),
                TextSourceAttribution(AppConstants.mapAttributionCarto),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Road route: 4px #FF7622 on a 7px #FFC529 line. Fallback: dashed
  /// straight 4px #FF7622 line.
  List<Polyline> _polylines() {
    final points = controller.routePoints.toList();
    if (points.length < 2) return const [];
    if (controller.isRouteFallback.value) {
      return [
        Polyline(
          points: points,
          strokeWidth: AppSizes.toRouteWidth,
          color: AppColors.routeOrange,
          pattern: StrokePattern.dashed(
            segments: [AppSizes.toRouteDash, AppSizes.toRouteGap],
          ),
        ),
      ];
    }
    return [
      Polyline(
        points: points,
        strokeWidth: AppSizes.toRouteBorderWidth,
        color: AppColors.routeYellow,
      ),
      Polyline(
        points: points,
        strokeWidth: AppSizes.toRouteWidth,
        color: AppColors.routeOrange,
      ),
    ];
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSizes.toBackSize,
          height: AppSizes.toBackSize,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.trackDark,
            shape: BoxShape.circle,
          ),
          child: const AppIcon(
            AppAssets.iconBackWhite,
            AppSizes.toBackIconSize,
          ),
        ),
      ),
    );
  }
}

class _RecenterButton extends StatelessWidget {
  const _RecenterButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.recenterMap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSizes.toRecenterSize,
          height: AppSizes.toRecenterSize,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.mapButtonShadow,
                blurRadius: AppSizes.toMapButtonShadowBlur,
              ),
            ],
          ),
          child: const Icon(
            AppIcons.myLocation,
            size: AppSizes.toRecenterIconSize,
            color: AppColors.trackDark,
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Sheet ─────────────────────────

/// White, top radius 24, shadow. Handle · header · ETA · timeline, then the
/// courier bar pinned to the bottom of the (expanded) sheet.
class _Sheet extends GetView<TrackOrderController> {
  const _Sheet({required this.scroll});

  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.toSheetRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.sheetShadow,
            blurRadius: AppSizes.toSheetShadowBlur,
            offset: Offset(0, AppSizes.toSheetShadowOffsetY),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.toSheetRadius),
        ),
        child: CustomScrollView(
          controller: scroll,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSizes.toHandleTop),
                  const _Handle(),
                  const SizedBox(height: AppSizes.toHandleToHeader),
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.toSheetPaddingH,
                    ),
                    child: _Header(),
                  ),
                  const SizedBox(height: AppSizes.toHeaderToRemaining),
                  Obx(
                    () => Text(
                      controller.remainingText,
                      style: AppTextStyles.trackRemaining,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSizes.toRemainingToLabel),
                  const Text(
                    AppStrings.estimatedDeliveryTime,
                    style: AppTextStyles.trackEtaLabel,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSizes.toRemainingToTimeline),
                  const Padding(
                    padding: EdgeInsets.only(
                      left:
                          AppSizes.toSheetPaddingH +
                          AppSizes.toTimelineExtraInset,
                      right: AppSizes.toSheetPaddingH,
                    ),
                    child: _Timeline(),
                  ),
                ],
              ),
            ),
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _CourierBar(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: AppSizes.toHandleWidth,
        height: AppSizes.toHandleHeight,
        decoration: BoxDecoration(
          color: AppColors.sheetHandle,
          borderRadius: BorderRadius.circular(AppSizes.toHandleRadius),
        ),
      ),
    );
  }
}

/// Thumbnail 64 (r8, cover) · 12 · canteen name / "Ordered At …" / items.
class _Header extends GetView<TrackOrderController> {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final lines = controller.itemLines;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.toHeaderMinHeight),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.toThumbRadius),
            child: Image.asset(
              AppAssets.restaurantThumb,
              width: AppSizes.toThumbSize,
              height: AppSizes.toThumbSize,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSizes.toThumbToText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.canteenName,
                  style: AppTextStyles.trackCanteen,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.toNameToOrdered),
                Text(
                  controller.orderedAtText,
                  style: AppTextStyles.trackOrdered,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.toOrderedToItems),
                for (var i = 0; i < lines.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSizes.toItemLineGap),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: lines[i].$1,
                          style: AppTextStyles.trackItemQty,
                        ),
                        TextSpan(
                          text: ' ${lines[i].$2}',
                          style: AppTextStyles.trackItemName,
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 4 rows of 47: step icon 16 (done / active / pending PNG) with a 1.5px
/// line down to the next icon (#FF7622 when the lower step is done or
/// active, else #C4C4C4); text 16 to the right.
class _Timeline extends GetView<TrackOrderController> {
  const _Timeline();

  static const _texts = [
    AppStrings.stepReceived,
    AppStrings.stepPreparing,
    AppStrings.stepPickedUp,
    AppStrings.stepArriving,
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = controller.currentStep.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < Tracking.stepCount; i++)
            SizedBox(
              height: AppSizes.toStepRowHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: AppSizes.toStepIconSize,
                    child: Column(
                      children: [
                        AppIcon(
                          i < current
                              ? AppAssets.iconStepDone
                              : i == current
                              ? AppAssets.iconStepActive
                              : AppAssets.iconStepPending,
                          AppSizes.toStepIconSize,
                        ),
                        if (i < Tracking.stepCount - 1)
                          Expanded(
                            child: Container(
                              width: AppSizes.toStepLineWidth,
                              color: i + 1 <= current
                                  ? AppColors.routeOrange
                                  : AppColors.stepPendingLine,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.toStepIconToText),
                  Expanded(
                    child: SizedBox(
                      height: AppSizes.toStepIconSize,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _texts[i],
                          style: i <= current
                              ? AppTextStyles.trackStepDone
                              : AppTextStyles.trackStepPending,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

/// White bar (1px #F0F0F0 border, top radius 24), 115 high, padding 35 /
/// 23: courier photo 52 · 12 · name / "Courier" · call button at x 238.
class _CourierBar extends GetView<TrackOrderController> {
  const _CourierBar();

  @override
  Widget build(BuildContext context) {
    // SizedBox + DecoratedBox + Padding (not Container): a Container would
    // add the 1px border to the padding (photo at 36 instead of 35).
    return SizedBox(
      height: AppSizes.toCourierBarHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          // Uniform border (radius needs it); its left / right / bottom
          // edges sit on the screen edges, so only the top line shows.
          border: Border.all(color: AppColors.courierBarBorder),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSizes.toSheetRadius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppSizes.toCourierBarPaddingLeft,
            right: AppSizes.toCourierBarPaddingRight,
          ),
          child: _row(),
        ),
      ),
    );
  }

  Widget _row() {
    return Row(
      children: [
        ClipOval(
          child: Image.asset(
            AppAssets.courierPhoto,
            width: AppSizes.toCourierPhotoSize,
            height: AppSizes.toCourierPhotoSize,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: AppSizes.toCourierPhotoToText),
        const SizedBox(
          width: AppSizes.toCourierTextWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.courierName,
                style: AppTextStyles.trackCourierName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: AppSizes.toCourierNameToRole),
              Text(
                AppStrings.courier,
                style: AppTextStyles.trackCourierRole,
                maxLines: 1,
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: AppStrings.callCourier,
          child: GestureDetector(
            onTap: controller.callCourier,
            child: Container(
              width: AppSizes.toCallSize,
              height: AppSizes.toCallSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.routeOrange,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.callShadow,
                    blurRadius: AppSizes.toCallShadowBlur,
                    offset: Offset(0, AppSizes.toCallShadowOffsetY),
                  ),
                ],
              ),
              child: const AppIcon(
                AppAssets.iconPhoneWhite,
                AppSizes.toCallIconSize,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
