import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';

/// Order status pill: 80 x 24, radius 12, Poppins 400 11 white on the
/// status colour: "New" #0047CC, "Process" #F5B800, "Cancelled" #F04C3B,
/// "Delivered" #3DA34A.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  static String labelFor(String status) => switch (status) {
    OrderStatus.newOrder => AppStrings.statusNew,
    OrderStatus.processing => AppStrings.statusProcess,
    OrderStatus.cancelled => AppStrings.cancelled,
    _ => AppStrings.statusDelivered,
  };

  static Color colorFor(String status) => switch (status) {
    OrderStatus.newOrder => AppColors.statusNew,
    OrderStatus.processing => AppColors.statusProcess,
    OrderStatus.cancelled => AppColors.statusCancelled,
    _ => AppColors.statusDelivered,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.statusBadgeWidth,
      height: AppSizes.statusBadgeHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorFor(status),
        borderRadius: BorderRadius.circular(AppSizes.statusBadgeRadius),
      ),
      child: Text(labelFor(status), style: AppTextStyles.statusBadge),
    );
  }
}
