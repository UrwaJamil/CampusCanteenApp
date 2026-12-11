import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_dashboard_controller.dart';
import '../../controllers/order_controller.dart';
import '../../models/order_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/thumb_image.dart';

/// Figma "Running Orders" bottom sheet over the Dashboard (scrim black
/// 40%): 80% of the screen high, white, top radius 24, handle 60 x 5
/// (#E8E8E8, r3) 12 from the top; title 24 below it (left 24); rows 102
/// high, 24 apart, sides 24. [kind] = running (Done / Cancel) or order
/// requests (Accept / Cancel).
class OrdersSheet extends GetView<AdminDashboardController> {
  const OrdersSheet({super.key, required this.kind});

  final OrdersSheetKind kind;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height:
          MediaQuery.sizeOf(context).height * AppSizes.ordersSheetHeightFactor,
      child: Material(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.ordersSheetRadius),
        ),
        child: SafeArea(
          top: false,
          child: Obx(() {
            final orders = controller.sheetOrders(kind);
            final count = controller.sheetCount(kind);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSizes.ordersSheetHandleTop),
                Center(
                  child: Container(
                    width: AppSizes.sheetHandleWidthFigma,
                    height: AppSizes.sheetHandleHeightFigma,
                    decoration: BoxDecoration(
                      color: AppColors.sheetHandle,
                      borderRadius: BorderRadius.circular(
                        AppSizes.sheetHandleRadiusFigma,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.ordersSheetHandleToTitle),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.ordersSheetPaddingH,
                  ),
                  child: Text(
                    kind == OrdersSheetKind.running
                        ? AppStrings.runningOrdersTitle(count)
                        : AppStrings.orderRequestsTitle(count),
                    key: const ValueKey('orders-sheet-title'),
                    style: AppTextStyles.ordersSheetTitle,
                  ),
                ),
                const SizedBox(height: AppSizes.ordersSheetTitleToList),
                Expanded(
                  child: orders.isEmpty
                      ? Center(
                          child: Text(
                            kind == OrdersSheetKind.running
                                ? AppStrings.noRunningOrders
                                : AppStrings.noOrderRequests,
                            style: AppTextStyles.emptyState,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSizes.ordersSheetPaddingH,
                            0,
                            AppSizes.ordersSheetPaddingH,
                            AppSizes.ordersSheetBottom,
                          ),
                          itemCount: orders.length,
                          separatorBuilder: (_, _) => const SizedBox(
                            height: AppSizes.ordersSheetRowGap,
                          ),
                          itemBuilder: (_, i) => _Row(
                            key: ValueKey(orders[i].path),
                            order: orders[i],
                            kind: kind,
                          ),
                        ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// Image 102 (r20) · 14 · "#category", item name, "ID: id", then total +
/// the two 30-high buttons.
class _Row extends GetView<AdminDashboardController> {
  const _Row({super.key, required this.order, required this.kind});

  final OrderModel order;
  final OrdersSheetKind kind;

  @override
  Widget build(BuildContext context) {
    final image = controller.imageFor(order);
    final category = controller.categoryFor(order);
    final first = order.items.isEmpty ? '' : order.items.first.name;
    final name = order.items.length > 1
        ? AppStrings.moreItems(first, order.items.length - 1)
        : first;
    return SizedBox(
      height: AppSizes.ordersSheetRowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ThumbImage(
            size: AppSizes.ordersSheetImageSize,
            radius: AppSizes.ordersSheetImageRadius,
            imageBase64: image.base64,
            imageAsset: image.asset,
          ),
          const SizedBox(width: AppSizes.ordersSheetImageToText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.isEmpty ? '' : AppStrings.categoryTag(category),
                  style: AppTextStyles.ordersSheetCategory,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.ordersSheetLineGap),
                Text(
                  name,
                  style: AppTextStyles.ordersSheetName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.ordersSheetLineGap),
                Text(
                  AppStrings.orderIdShort(order.orderId),
                  style: AppTextStyles.ordersSheetId,
                  maxLines: 1,
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        OrderController.formatRs(order.total),
                        style: AppTextStyles.ordersSheetTotal,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSizes.ordersSheetTotalToButtons),
                    _SheetButton(
                      key: ValueKey('sheet-primary-${order.orderId}'),
                      text: kind == OrdersSheetKind.running
                          ? AppStrings.done
                          : AppStrings.accept,
                      filled: true,
                      onTap: () =>
                          controller.changeFromSheet(order, kind.primaryTo),
                    ),
                    const SizedBox(width: AppSizes.ordersSheetButtonGap),
                    _SheetButton(
                      key: ValueKey('sheet-cancel-${order.orderId}'),
                      text: AppStrings.cancel,
                      filled: false,
                      onTap: () => controller.changeFromSheet(
                        order,
                        OrderStatus.cancelled,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 30 high, radius 6, Poppins 500 12: filled #008C8C (white text) or
/// outlined 1px #F04C3B (red text).
class _SheetButton extends StatelessWidget {
  const _SheetButton({
    super.key,
    required this.text,
    required this.filled,
    required this.onTap,
  });

  final String text;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.ordersSheetButtonRadius);
    return Material(
      color: filled ? AppColors.primary : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: filled
            ? BorderSide.none
            : const BorderSide(
                color: AppColors.statusCancelled,
                width: AppSizes.borderWidth,
              ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: AppSizes.ordersSheetButtonHeight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.ordersSheetButtonPaddingH,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: filled
                ? AppTextStyles.ordersSheetButton
                : AppTextStyles.ordersSheetCancel,
          ),
        ),
      ),
    );
  }
}
