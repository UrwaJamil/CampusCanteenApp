import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_dashboard_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/admin_order_card.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/small_stat_card.dart';
import '../../widgets/square_icon_button.dart';
import '../../widgets/stat_card.dart';

/// Admin Dashboard tab (Figma "Home", 375 x 812). Absolute Figma tops:
/// header row 60 · stat cards 148 (129 high) · "New Orders" 305 · cards
/// 12 below the title (assumed). Screen padding 16. Everything scrolls.
class AdminDashboardView extends GetView<AdminDashboardController> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _content(),
        // "Setting up sample data..." while the one-time seed runs; it
        // floats over the list and never blocks a tap elsewhere.
        Positioned(
          left: AppSizes.adminPaddingH,
          right: AppSizes.adminPaddingH,
          bottom: AppSizes.seedBannerBottom,
          child: Obx(
            () => controller.isSeeding.value
                ? const _SeedingBanner()
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _content() {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSizes.adminPaddingH,
              AppSizes.adminHeaderTop,
              AppSizes.adminPaddingH,
              AppSizes.adminTitleToList,
            ),
            sliver: SliverToBoxAdapter(child: _Top()),
          ),
          Obx(() {
            final orders = controller.newOrders;
            if (orders.isEmpty) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.adminPaddingH,
                  ),
                  child: Text(
                    AppStrings.noNewOrders,
                    style: AppTextStyles.emptyState,
                  ),
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.adminPaddingH,
              ),
              sliver: SliverList.separated(
                itemCount: orders.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSizes.adminOrderCardGap),
                itemBuilder: (_, i) {
                  final order = orders[i];
                  return AdminOrderCard(
                    key: ValueKey(order.path),
                    order: order,
                    now: controller.now,
                    onCancel: () => controller.cancelOrder(order),
                    onView: () => controller.viewOrder(order),
                  );
                },
              ),
            );
          }),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSizes.adminListBottom),
          ),
        ],
      ),
    );
  }
}

/// Header row, stat cards and the "New Orders" title.
class _Top extends GetView<AdminDashboardController> {
  const _Top();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Header(),
        const SizedBox(height: AppSizes.adminHeaderToStats),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => StatCard(
                  key: const ValueKey('stat-total'),
                  label: AppStrings.totalReceivedOrders,
                  value: controller.totalOrders,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.statCardGap),
            Expanded(
              child: Obx(
                () => StatCard(
                  key: const ValueKey('stat-completed'),
                  label: AppStrings.totalCompletedOrders,
                  value: controller.completedOrders,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.smallStatTopGap),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => SmallStatCard(
                  key: const ValueKey('stat-running'),
                  value: controller.runningCount,
                  label: AppStrings.runningOrdersLabel,
                  onTap: controller.openRunningOrders,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.smallStatGap),
            Expanded(
              child: Obx(
                () => SmallStatCard(
                  key: const ValueKey('stat-requests'),
                  value: controller.requestCount,
                  label: AppStrings.orderRequestLabel,
                  onTap: controller.openOrderRequests,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.adminStatsToTitle),
        const Text(AppStrings.newOrders, style: AppTextStyles.sectionTitle),
      ],
    );
  }
}

/// Menu button 40 (opens the drawer) · 10 · uni logo 48 · 8 · university
/// name (2 lines) · notification bell 24 on the right.
class _Header extends GetView<AdminDashboardController> {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.adminHeaderHeight,
      child: Row(
        children: [
          SquareIconButton(
            key: const ValueKey('admin-menu-button'),
            asset: AppAssets.iconLeftMenu,
            iconSize: AppSizes.adminMenuIconSize,
            semanticLabel: MaterialLocalizations.of(context)
                .openAppDrawerTooltip,
            // The inner shell Scaffold owns the drawer.
            onTap: () => Scaffold.of(context).openDrawer(),
          ),
          const SizedBox(width: AppSizes.adminMenuToLogo),
          ClipOval(
            child: Image.asset(
              AppAssets.uniLogo,
              width: AppSizes.adminLogoSize,
              height: AppSizes.adminLogoSize,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSizes.adminLogoToName),
          const Expanded(
            child: Text(
              AppConstants.universityName,
              style: AppTextStyles.adminUniversityName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSizes.adminNameToBell),
          // Bell → Notifications; red dot while a new order is unseen.
          Semantics(
            button: true,
            label: AppStrings.notifications,
            child: GestureDetector(
              key: const ValueKey('admin-bell'),
              onTap: controller.openNotifications,
              behavior: HitTestBehavior.opaque,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const AppIcon(
                    AppAssets.iconNotification2,
                    AppSizes.adminBellSize,
                  ),
                  Obx(
                    () => controller.hasUnseenNotifications
                        ? Positioned(
                            key: const ValueKey('admin-bell-dot'),
                            top: 0,
                            right: 0,
                            child: Container(
                              width: AppSizes.bellDotSize,
                              height: AppSizes.bellDotSize,
                              decoration: const BoxDecoration(
                                color: AppColors.unreadDot,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small teal pill: spinner + "Setting up sample data..." (no Figma frame;
/// style assumed).
class _SeedingBanner extends StatelessWidget {
  const _SeedingBanner();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        key: const ValueKey('seeding-banner'),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppSizes.seedBannerRadius),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.seedBannerPaddingH,
            vertical: AppSizes.seedBannerPaddingV,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: AppSizes.seedBannerSpinner,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.seedBannerSpinnerStroke,
                  color: AppColors.white,
                ),
              ),
              SizedBox(width: AppSizes.seedBannerGap),
              Flexible(
                child: Text(
                  AppStrings.seedingBanner,
                  style: AppTextStyles.seedBanner,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
