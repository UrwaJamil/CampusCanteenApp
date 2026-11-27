import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/custom_bottom_nav_bar.dart';
import '../cart/cart_view.dart';
import '../profile/profile_view.dart';
import 'home_content.dart';

/// Figma frame "Home": tab content + fixed CustomBottomNavBar
/// (Home / Cart / Profile). Cart = CartView (Figma "Cart"), Profile =
/// ProfileView (Figma "User profile"). Active tint per tab: Home #F5B800,
/// Cart / Profile #008C8C.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const List<BottomNavItem> _navItems = [
    BottomNavItem(
      icon: AppAssets.iconHome,
      label: AppStrings.navHome,
      activeColor: AppColors.navActiveHome,
    ),
    BottomNavItem(
      icon: AppAssets.iconCart,
      label: AppStrings.navCart,
      activeColor: AppColors.navActiveCart,
    ),
    BottomNavItem(
      icon: AppAssets.iconProfile,
      label: AppStrings.navProfile,
      activeColor: AppColors.navActiveProfile,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.bottomNavIndex.value,
          children: [
            const HomeContent(),
            CartView(
              onBack: controller.showHomeTab,
              onAddMore: controller.showHomeTab,
            ),
            ProfileView(onBack: controller.showHomeTab),
          ],
        ),
        bottomNavigationBar: CustomBottomNavBar(
          items: _navItems,
          currentIndex: controller.bottomNavIndex.value,
          onTap: controller.onNavTap,
        ),
      ),
    );
  }
}
