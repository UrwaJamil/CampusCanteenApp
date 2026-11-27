import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/order_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/bottom_action_panel.dart';
import '../../widgets/order_summary_row.dart';

/// Figma "Order Summary". Figma tops: back button 52 (x 25, 40 x 40) ·
/// "Order ID" 115 (x 27) · first row 142 (rows 46 high, 8 apart, x 18).
/// Fixed bottom panel 150 high: Total 19 from its top, Continue at Figma
/// top 713. No bottom nav.
class OrderSummaryView extends GetView<OrderController> {
  const OrderSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.osTopBarTop),
            // Symmetric padding keeps the title centred on the screen.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.osBackLeft,
              ),
              child: BackTitleBar(
                title: AppStrings.orderSummary,
                onBack: controller.goBack,
                buttonSize: AppSizes.orderBackButtonSize,
              ),
            ),
            const SizedBox(height: AppSizes.osTopBarToOrderId),
            Padding(
              padding: const EdgeInsets.only(
                left: AppSizes.osOrderIdLeft,
                right: AppSizes.osListPaddingH,
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: AppStrings.orderIdLabel,
                      style: AppTextStyles.orderIdLabel,
                    ),
                    TextSpan(
                      text: controller.orderIdText,
                      style: AppTextStyles.orderIdValue,
                    ),
                  ],
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(height: AppSizes.osOrderIdToList),
            const Expanded(child: _OrderRows()),
          ],
        ),
      ),
      // Same panel as the other screens, taller (150) with the Total row.
      bottomNavigationBar: BottomActionPanel(
        text: AppStrings.continueText,
        onPressed: controller.continueToAddress,
        height: AppSizes.osPanelHeight,
        buttonTop: AppSizes.osPanelButtonTop,
        headerTop: AppSizes.osPanelTotalTop,
        header: SizedBox(
          height: AppSizes.osPanelTotalHeight,
          child: Row(
            children: [
              const Text(AppStrings.total, style: AppTextStyles.orderTotal),
              const Spacer(),
              Obx(
                () => Text(
                  OrderController.formatRs(controller.total),
                  style: AppTextStyles.orderTotal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row per cart item ("Noodle Ex (3)" · line total), then
/// "Delivery Charges". Scrolls above the panel when the list is long.
class _OrderRows extends GetView<OrderController> {
  const _OrderRows();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.items;
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.osListPaddingH,
          0,
          AppSizes.osListPaddingH,
          AppSizes.osListBottomPadding,
        ),
        itemCount: items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSizes.osRowGap),
        itemBuilder: (_, i) {
          if (i == items.length) {
            return OrderSummaryRow(
              label: AppStrings.deliveryCharges,
              amount: OrderController.formatRs(controller.deliveryCharges),
            );
          }
          final item = items[i];
          return OrderSummaryRow(
            label: AppStrings.orderItemLabel(item.name, item.quantity),
            amount: OrderController.formatRs(item.lineTotal),
          );
        },
      );
    });
  }
}
