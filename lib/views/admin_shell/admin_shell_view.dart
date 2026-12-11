import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_shell_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/custom_bottom_nav_bar.dart';
import '../admin_categories/admin_categories_view.dart';
import '../admin_dashboard/admin_dashboard_view.dart';
import '../admin_orders/admin_orders_view.dart';
import '../admin_profile/admin_profile_view.dart';
import 'admin_drawer.dart';

/// Admin app shell: IndexedStack of 4 tabs (Dashboard, Categories, Orders,
/// Profile = AdminProfileView) + bottom nav (Dashboard,
/// Categories, Orders, Profile; active #008C8C, Profile #F5B800, inactive
/// #9AA0A6).
///
/// The drawer belongs to an INNER Scaffold (the outer one holds the bottom
/// nav), so the drawer and its black 30% scrim cover only the area above
/// the nav, which stays visible.
class AdminShellView extends GetView<AdminShellController> {
  const AdminShellView({super.key});

  static const _navItems = [
    BottomNavItem(
      icon: AppAssets.iconDashboard,
      label: AppStrings.dashboard,
      activeColor: AppColors.primary,
    ),
    BottomNavItem(
      icon: AppAssets.iconCategories,
      label: AppStrings.categories,
      activeColor: AppColors.primary,
    ),
    BottomNavItem(
      icon: AppAssets.iconOrders,
      label: AppStrings.orders,
      activeColor: AppColors.primary,
    ),
    BottomNavItem(
      icon: AppAssets.iconProfile2,
      label: AppStrings.profile,
      // Figma "Supplier profile": the Profile tab is active in #F5B800.
      activeColor: AppColors.accent,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: Obx(
        () => CustomBottomNavBar(
          items: _navItems,
          currentIndex: controller.tabIndex.value,
          onTap: controller.onNavTap,
        ),
      ),
      body: Scaffold(
        backgroundColor: AppColors.background,
        drawer: const AdminDrawer(),
        drawerScrimColor: AppColors.drawerScrim,
        body: Obx(
          () => IndexedStack(
            index: controller.tabIndex.value,
            children: const [
              AdminDashboardView(),
              AdminCategoriesView(),
              AdminOrdersView(),
              AdminProfileView(),
            ],
          ),
        ),
      ),
    );
  }
}
