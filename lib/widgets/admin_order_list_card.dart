import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import '../utils/formatters.dart';
import 'admin_order_id_title.dart';
import 'status_badge.dart';

/// Admin Orders card (Figma "Orders"): white, r6, soft shadow, padding 12.
/// Row 1: Order ID + status badge. Row 2: date | "Expected Delivery:" ·
/// 8 · date. Row 3: "Quantity:" count | "Total Amount:" Rs. "View
/// Details" (Poppins 400 10 #3DA34A) right-aligned 8 below. Small text
/// Poppins 400 11 (labels #9AA0A6, values #090909).
class AdminOrderListCard extends StatelessWidget {
  const AdminOrderListCard({
    super.key,
    required this.order,
    required this.now,
    required this.onViewDetails,
  });

  final OrderModel order;

  /// Used for a just-placed order whose createdAt is still pending.
  final DateTime now;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final created = order.createdAt ?? now;
    final expected = order.expectedAt ?? now;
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
              StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: AppSizes.adminOrderRowGap),
          _row(
            Text(
              Formatters.date(created),
              style: AppTextStyles.ordersCardLabel,
            ),
            _pair(
              AppStrings.expectedDeliveryLabel,
              Formatters.date(expected),
              AppSizes.adminOrderLabelGap,
            ),
          ),
          const SizedBox(height: AppSizes.adminOrderRowGap),
          _row(
            _pair(
              AppStrings.quantityLabel,
              '${order.itemsCount}',
              AppSizes.adminOrderSmallLabelGap,
            ),
            _pair(
              AppStrings.totalAmountLabel,
              Formatters.rupees(order.total),
              AppSizes.adminOrderSmallLabelGap,
            ),
          ),
          const SizedBox(height: AppSizes.adminOrderDetailsTop),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: onViewDetails,
              behavior: HitTestBehavior.opaque,
              child: const Text(
                AppStrings.viewDetails,
                style: AppTextStyles.viewDetails,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(Widget left, Widget right) => Row(
    children: [
      Flexible(child: left),
      const Spacer(),
      Flexible(flex: 3, child: right),
    ],
  );

  Widget _pair(String label, String value, double gap) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: AppTextStyles.ordersCardLabel),
      SizedBox(width: gap),
      Flexible(
        child: Text(
          value,
          style: AppTextStyles.ordersCardValue,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
