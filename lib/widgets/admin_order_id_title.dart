import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';

/// Admin card title: "Order ID " (Poppins 400 14 #090909) + "#id"
/// (#F5B800), one line, ellipsised. Dashboard
/// and Orders cards.
class AdminOrderIdTitle extends StatelessWidget {
  const AdminOrderIdTitle({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: AppStrings.orderIdLabelCard,
                  style: AppTextStyles.adminOrderIdLabel,
                ),
                TextSpan(
                  text: AppStrings.orderIdValue(order.orderId),
                  style: AppTextStyles.adminOrderIdValue,
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
