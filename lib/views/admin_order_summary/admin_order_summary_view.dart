import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_order_summary_controller.dart';
import '../../controllers/order_controller.dart';
import '../../models/order_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/select_field.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/order_summary_row.dart';

/// Figma "Order Summary" (admin). Top bar + "Order ID #id" exactly like the
/// user Order Summary (back 52, id 115, rows 142); item rows + "Delivery
/// Charges"; address card; delivery instructions; right-aligned Total.
/// Nothing else: the Figma frame has no status buttons (no bottom bar).
class AdminOrderSummaryView extends GetView<AdminOrderSummaryController> {
  const AdminOrderSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.osTopBarTop),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.osBackLeft,
              ),
              child: BackTitleBar(
                title: AppStrings.orderSummary,
                onBack: Get.back,
                buttonSize: AppSizes.orderBackButtonSize,
              ),
            ),
            const SizedBox(height: AppSizes.osTopBarToOrderId),
            Padding(
              padding: const EdgeInsets.only(
                left: AppSizes.osOrderIdLeft,
                right: AppSizes.osListPaddingH,
              ),
              child: Obx(() => _Header(controller.order)),
            ),
            const SizedBox(height: AppSizes.osOrderIdToList),
            const Expanded(child: _Body()),
          ],
        ),
      ),
    );
  }
}

/// "Order ID #id".
class _Header extends StatelessWidget {
  const _Header(this.order);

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
                  text: AppStrings.orderIdLabel,
                  style: AppTextStyles.orderIdLabel,
                ),
                TextSpan(
                  text: AppStrings.orderIdValue(order.orderId),
                  style: AppTextStyles.orderIdValue,
                ),
              ],
            ),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

class _Body extends GetView<AdminOrderSummaryController> {
  const _Body();

  static const double _rowsIndent =
      AppSizes.osListPaddingH - AppSizes.aosInstructionsLeft; // 2

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final order = controller.order;
      // The list starts 16 from the edge (Delivery Instructions); rows,
      // card and Total keep the user screen's 18 via [_rowsIndent].
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.aosInstructionsLeft,
          0,
          AppSizes.aosInstructionsLeft, // 16: the Order Status field
          AppSizes.aosBottomPadding,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _rowsIndent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in order.items) ...[
                  OrderSummaryRow(
                    label: AppStrings.orderItemLabel(item.name, item.quantity),
                    amount: OrderController.formatRs(item.lineTotal),
                  ),
                  const SizedBox(height: AppSizes.osRowGap),
                ],
                OrderSummaryRow(
                  label: AppStrings.deliveryCharges,
                  amount: OrderController.formatRs(order.deliveryCharges),
                ),
                const SizedBox(height: AppSizes.aosRowsToCard),
                DecoratedBox(
                  key: const ValueKey('aos-address-card'),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSizes.osRowRadius),
                    border: Border.all(
                      color: AppColors.orderRowBorder,
                      width: AppSizes.borderWidth,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.aosCardPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          AppStrings.addDeliveryAddress,
                          style: AppTextStyles.aosTitle,
                        ),
                        const SizedBox(height: AppSizes.aosCardTitleToText),
                        Text(order.address, style: AppTextStyles.aosText),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.aosCardToInstructions),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppStrings.deliveryInstructions,
                style: AppTextStyles.aosTitle,
              ),
              const SizedBox(height: AppSizes.aosInstructionsTitleToText),
              Text(order.instructions, style: AppTextStyles.aosText),
            ],
          ),
          const SizedBox(height: AppSizes.aosInstructionsToTotal),
          Padding(
            padding: const EdgeInsets.only(right: _rowsIndent),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(AppStrings.total, style: AppTextStyles.orderTotal),
                const SizedBox(width: AppSizes.aosTotalGap),
                Text(
                  OrderController.formatRs(controller.total),
                  key: const ValueKey('aos-total'),
                  style: AppTextStyles.orderTotal,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.aosTotalToStatus),
          // Figma "Order Status" dropdown (16 from the sides, 48, r6).
          SelectField(
            key: const ValueKey('aos-status-field'),
            label: AppStrings.orderStatusLabel,
            hint: AppStrings.orderStatusLabel,
            value: StatusBadge.labelFor(order.status),
            valueStyle: AppTextStyles.aosStatusValue,
            onTap: controller.openStatusPicker,
          ),
        ],
      );
    });
  }
}
