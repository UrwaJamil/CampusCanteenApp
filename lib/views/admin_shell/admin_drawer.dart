import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../controllers/admin_shell_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/user_avatar.dart';

/// Admin side drawer: 78% of the screen width (290 on 375), gradient
/// #0E8C8C (top-left) → #4DB3B3 (bottom-right), no corner radius.
/// Header (Figma top 60, left 20): the store photo (else zaraStore.png) in a
/// 48 circle · 12 · businessName /
/// city. Items from top 150, left 24, rows 44: icon 20 (white) · 14 ·
/// label. Bottom: white 50% divider (inset 20) 80 above the bottom, then
/// Log Out centred in those 80.
class AdminDrawer extends GetView<AdminShellController> {
  const AdminDrawer({super.key});

  static const _items = [
    (AppAssets.iconDeals, AppStrings.deals, AppRoutes.adminDeals),
    (AppAssets.iconFeedbacks, AppStrings.feedbacks, AppRoutes.adminFeedbacks),
    (AppAssets.iconSettings, AppStrings.setting, AppRoutes.adminSettings),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.sizeOf(context).width * AppSizes.adminDrawerWidthFactor,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.drawerGradientStart,
              AppColors.drawerGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.adminHeaderTop),
              const _DrawerHeader(),
              const SizedBox(height: AppSizes.drawerHeaderToItems),
              for (final (icon, label, route) in _items)
                _DrawerRow(
                  icon: icon,
                  label: label,
                  onTap: () {
                    Scaffold.of(context).closeDrawer();
                    controller.openFromDrawer(route);
                  },
                ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.drawerDividerInset,
                ),
                child: Container(
                  height: AppSizes.borderWidth,
                  color: AppColors.drawerDivider,
                ),
              ),
              SizedBox(
                height: AppSizes.drawerDividerFromBottom - AppSizes.borderWidth,
                child: Center(
                  child: _DrawerRow(
                    icon: AppAssets.iconLogout,
                    label: AppStrings.logOut,
                    onTap: () {
                      Scaffold.of(context).closeDrawer();
                      controller.logOut();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The store photo in the 48 circle (photoBase64, else the default
/// zaraStore.png) · 12 · businessName (else "Smart Canteen") + the city
/// line.
class _DrawerHeader extends GetView<AdminShellController> {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSizes.drawerHeaderLeft),
      child: Obx(
        () => Row(
          children: [
            UserAvatar(
              key: const ValueKey('drawer-store-photo'),
              photoBase64: controller.photoBase64,
              size: AppSizes.drawerLogoCircle,
              fallbackAsset: AppAssets.zaraStore,
            ),
            const SizedBox(width: AppSizes.drawerLogoToText),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    controller.businessName,
                    key: const ValueKey('drawer-business-name'),
                    style: AppTextStyles.drawerTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Text(
                    AppConstants.canteenCity,
                    style: AppTextStyles.drawerSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 44-high row: white icon 20 · 14 · label (Poppins 400 16 white).
class _DrawerRow extends StatelessWidget {
  const _DrawerRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: AppSizes.drawerItemHeight,
          child: Padding(
            padding: const EdgeInsets.only(left: AppSizes.drawerItemLeft),
            child: Row(
              children: [
                AppIcon(icon, AppSizes.drawerIconSize, color: AppColors.white),
                const SizedBox(width: AppSizes.drawerIconToLabel),
                Text(label, style: AppTextStyles.drawerItem),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
