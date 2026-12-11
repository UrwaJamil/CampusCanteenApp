import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import '../utils/formatters.dart';
import 'admin_order_id_title.dart';
import 'custom_button.dart';
import 'profile_order_card.dart';

/// Admin Dashboard "New Orders" card: white, radius 6, soft shadow,
/// padding 12.
/// Row 1 "Order ID " + "#id" (#F5B800) | time "h:mm a" · 12 · rows 2-3 as
/// the Profile order card ([OrderCardDetails]) · 10 · "Cancel" (outlined
/// red) | "View Order" (teal), equal widths, 14 apart, 28 high, radius 6.
class AdminOrderCard extends StatelessWidget {
  const AdminOrderCard({
    super.key,
    required this.order,
    required this.now,
    required this.onCancel,
    required this.onView,
  });

  final OrderModel order;

  /// Shown for a just-placed order whose createdAt is still pending.
  final DateTime now;
  final VoidCallback onCancel;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.adminOrderCardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.adminOrderCardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.orderCardShadow,
            blurRadius: AppSizes.pfCardShadowBlur,
            offset: Offset(0, AppSizes.pfCardShadowOffsetY),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: AdminOrderIdTitle(order: order)),
              Text(
                Formatters.time12(order.createdAt ?? now),
                style: AppTextStyles.adminOrderTime,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.pfRow1ToRow2),
          OrderCardDetails(order: order, now: now),
          const SizedBox(height: AppSizes.adminCardRowsToButtons),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: AppStrings.cancel,
                  onPressed: onCancel,
                  height: AppSizes.adminCardButtonHeight,
                  radius: AppSizes.adminCardButtonRadius,
                  textStyle: AppTextStyles.adminCancelButton,
                  backgroundColor: AppColors.white,
                  borderColor: AppColors.cancelled,
                ),
              ),
              const SizedBox(width: AppSizes.adminCardButtonGap),
              Expanded(
                child: CustomButton(
                  text: AppStrings.viewOrder,
                  onPressed: onView,
                  height: AppSizes.adminCardButtonHeight,
                  radius: AppSizes.adminCardButtonRadius,
                  textStyle: AppTextStyles.adminViewButton,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
