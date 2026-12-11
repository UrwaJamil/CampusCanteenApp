import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_orders_controller.dart';
import '../../controllers/admin_shell_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/admin_order_list_card.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/segmented_toggle.dart';

/// Figma "Orders" (admin), the shell's Orders tab. Top bar (assumed top
/// 56): back 40 (→ Dashboard tab) · "Orders" (Poppins 500 16, centred).
/// "Day" | "Week" | "Month" toggle at top 133 (sides 16, 40 high); order
/// cards 16 below it (sides 16, 10 apart), newest first.
class AdminOrdersView extends GetView<AdminOrdersController> {
  const AdminOrdersView({super.key});

  static const _periods = [AppStrings.day, AppStrings.week, AppStrings.month];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.adminOrdersTopBarTop),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.homePaddingH,
            ),
            child: BackTitleBar(
              title: AppStrings.orders,
              buttonSize: AppSizes.adminMenuButtonSize,
              onBack: () => Get.find<AdminShellController>().showDashboard(),
            ),
          ),
          const SizedBox(height: AppSizes.adminOrdersBarToToggle),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.adminOrdersPaddingH,
            ),
            child: Obx(
              () => SegmentedToggle(
                key: const ValueKey('orders-period-toggle'),
                labels: _periods,
                selectedIndex: controller.period.value.index,
                onChanged: controller.onPeriodChanged,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.adminOrdersToggleToList),
          Expanded(
            child: Obx(() {
              final orders = controller.visibleOrders;
              if (orders.isEmpty) {
                return const Center(
                  child: Text(
                    AppStrings.noOrdersInPeriod,
                    style: AppTextStyles.emptyState,
                  ),
                );
              }
              final now = clock.now();
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.adminOrdersPaddingH,
                  0,
                  AppSizes.adminOrdersPaddingH,
                  AppSizes.adminListBottom,
                ),
                itemCount: orders.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSizes.adminOrderCardGap),
                itemBuilder: (_, i) => AdminOrderListCard(
                  key: ValueKey(orders[i].path),
                  order: orders[i],
                  now: now,
                  onViewDetails: () => controller.openDetails(orders[i]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
