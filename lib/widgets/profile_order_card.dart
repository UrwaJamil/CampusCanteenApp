import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import '../utils/formatters.dart';
import 'custom_button.dart';

/// Profile order card: white, radius 6, soft shadow (black 6%, blur 8,
/// offset 0,2), min height 125, padding 12 / 16.
/// Row 1 "Order ID #1947034" · 12 · row 2 date | Expected Delivery · 4 ·
/// row 3 Items | Total Amount. The right column is a Table so both values
/// line up. With [onReOrder] (History) a centred 138 x 28 "Re-Order"
/// button follows, 10 below row 3 and 10 above the card bottom.
class ProfileOrderCard extends StatelessWidget {
  const ProfileOrderCard({
    super.key,
    required this.order,
    required this.now,
    this.onReOrder,
    this.onTap,
  });

  final OrderModel order;

  /// Used for the date of a just-placed order (createdAt still pending).
  final DateTime now;
  final VoidCallback? onReOrder;

  /// Whole-card tap (Ongoing → Track Order); null = not tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = _card();
    if (onTap == null) return card;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      ),
    );
  }

  Widget _card() {
    final reorder = onReOrder != null;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.pfCardMinHeight),
      padding: EdgeInsets.fromLTRB(
        AppSizes.pfCardPaddingH,
        AppSizes.pfCardPaddingTop,
        AppSizes.pfCardPaddingH,
        reorder ? AppSizes.pfReorderBottom : AppSizes.pfCardPaddingBottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.pfCardRadius),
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
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: AppStrings.orderIdLabelCard,
                        style: AppTextStyles.orderCardIdLabel,
                      ),
                      TextSpan(
                        text: AppStrings.orderIdValue(order.orderId),
                        style: AppTextStyles.orderCardIdValue,
                      ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ),
              // Small red label on cancelled orders (History).
              if (order.isCancelled)
                const Text(
                  AppStrings.cancelled,
                  style: AppTextStyles.cancelledLabel,
                ),
            ],
          ),
          const SizedBox(height: AppSizes.pfRow1ToRow2),
          OrderCardDetails(order: order, now: now),
          if (reorder) ...[
            const SizedBox(height: AppSizes.pfRowsToButton),
            Center(
              child: SizedBox(
                width: AppSizes.pfReorderWidth,
                child: CustomButton(
                  text: AppStrings.reOrder,
                  onPressed: onReOrder,
                  height: AppSizes.pfReorderHeight,
                  radius: AppSizes.pfReorderRadius,
                  textStyle: AppTextStyles.reorderButton,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Rows 2-3 of an order card: date | "Expected Delivery: 20 Mins" over
/// "Items 3" | "Total Amount: Rs 1,500" (right column a Table so the
/// values line up). Shared by [ProfileOrderCard] and the admin
/// Dashboard's new order cards.
class OrderCardDetails extends StatelessWidget {
  const OrderCardDetails({super.key, required this.order, required this.now});

  final OrderModel order;

  /// Date of a just-placed order (createdAt still pending).
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Formatters.date(order.createdAt ?? now),
                style: AppTextStyles.orderCardMeta,
                maxLines: 1,
              ),
              const SizedBox(height: AppSizes.pfRow2ToRow3),
              Row(
                children: [
                  const Text(
                    AppStrings.items,
                    style: AppTextStyles.orderCardMeta,
                  ),
                  const SizedBox(width: AppSizes.pfLabelToValue),
                  Text(
                    '${order.itemsCount}',
                    style: AppTextStyles.orderCardValue,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.pfMetaToValues),
        Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          children: [
            TableRow(
              children: [
                const Text(
                  AppStrings.expectedDelivery,
                  style: AppTextStyles.orderCardMeta,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: AppSizes.pfLabelToValue),
                  child: Text(
                    AppStrings.deliveryMins(order.expectedDeliveryMins),
                    style: AppTextStyles.orderCardValue,
                  ),
                ),
              ],
            ),
            TableRow(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: AppSizes.pfRow2ToRow3),
                  child: Text(
                    AppStrings.totalAmount,
                    style: AppTextStyles.orderCardMeta,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppSizes.pfRow2ToRow3,
                    left: AppSizes.pfLabelToValue,
                  ),
                  child: Text(
                    Formatters.rupees(order.total),
                    style: AppTextStyles.orderCardValue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
