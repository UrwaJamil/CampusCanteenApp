import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';

/// Canteen pin (Tracking_01): 56 x 56 #F04C3B circle, white location_on 26.
class CanteenMarker extends StatelessWidget {
  const CanteenMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.toCanteenMarkerSize,
      height: AppSizes.toCanteenMarkerSize,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.canteenPin,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        AppIcons.mapPin,
        size: AppSizes.toCanteenIconSize,
        color: AppColors.white,
      ),
    );
  }
}

/// Delivery point (Tracking_02): 24 x 24 #FFC529 circle with a white centre
/// dot and 2 pulsing #FFC529 rings that grow and fade out (1.5 s loop,
/// half a cycle apart). Lives in a 72 x 72 box so the rings fit.
class DeliveryMarker extends StatefulWidget {
  const DeliveryMarker({super.key});

  static const Duration pulse = Duration(milliseconds: 1500);

  @override
  State<DeliveryMarker> createState() => _DeliveryMarkerState();
}

class _DeliveryMarkerState extends State<DeliveryMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: DeliveryMarker.pulse,
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _ring(double phase) {
    final t = (_pulse.value + phase) % 1.0;
    final size =
        AppSizes.toDeliveryDotSize +
        (AppSizes.toDeliveryMarkerBox - AppSizes.toDeliveryDotSize) * t;
    return Opacity(
      opacity: (1 - t) * 0.6, // assumed start opacity
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.routeYellow,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.toDeliveryMarkerBox,
      height: AppSizes.toDeliveryMarkerBox,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, _) => Stack(
          alignment: Alignment.center,
          children: [
            _ring(0),
            _ring(0.5),
            Container(
              width: AppSizes.toDeliveryDotSize,
              height: AppSizes.toDeliveryDotSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.routeYellow,
                shape: BoxShape.circle,
              ),
              child: Container(
                width: AppSizes.toDeliveryCenterDot,
                height: AppSizes.toDeliveryCenterDot,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Courier: 18 x 18 #FF7622 dot inside a 3px white border, soft shadow
/// (24 x 24 overall).
class CourierMarker extends StatelessWidget {
  const CourierMarker({super.key});

  static const double size =
      AppSizes.toCourierMarkerSize + AppSizes.toCourierMarkerBorder * 2;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.routeOrange,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.white,
          width: AppSizes.toCourierMarkerBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.courierShadow,
            blurRadius: AppSizes.toCourierShadowBlur,
          ),
        ],
      ),
    );
  }
}
