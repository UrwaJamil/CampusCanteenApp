import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/profile_controller.dart';
import '../../models/order_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/back_square_button.dart';
import '../../widgets/profile_order_card.dart';
import '../../widgets/user_avatar.dart';

/// Figma "User profile" (Ongoing / History), the Profile tab of HomeView
/// (above its bottom nav). Figma tops: back button 46 (x 17, 40) · avatar
/// 98 (x 21, 92 with ring) · name 109 (x 127) · pencil 113 · tabs 250 ·
/// underline 280 · list 283 (#F5F5F5).
class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key, required this.onBack});

  /// Back button: HomeView switches to the Home tab.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.pfTopBarTop),
          _TopBar(onBack: onBack),
          const SizedBox(height: AppSizes.pfTopBarToHeader),
          const _Header(),
          const _Tabs(),
          const Expanded(child: _OrderList()),
        ],
      ),
    );
  }
}

/// Back (x 17) · "Profile" centred on the screen · setting.png 24, 25 from
/// the right.
class _TopBar extends GetView<ProfileController> {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.orderBackButtonSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: AppSizes.pfBackLeft,
            child: BackSquareButton(
              onTap: onBack,
              size: AppSizes.orderBackButtonSize,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.pfTitleSideInset,
            ),
            child: Text(
              AppStrings.profile,
              style: AppTextStyles.sectionTitle,
              maxLines: 1,
            ),
          ),
          // 20px icon, 25 from the right, inside a centred 40 x 40 tap area.
          Positioned(
            right: AppSizes.pfSettingsTapRight,
            child: Semantics(
              button: true,
              label: AppStrings.settings,
              child: GestureDetector(
                onTap: controller.openSettings,
                behavior: HitTestBehavior.opaque,
                child: const SizedBox(
                  width: AppSizes.pfSettingsTapSize,
                  height: AppSizes.pfSettingsTapSize,
                  child: Center(
                    child: AppIcon(
                      AppAssets.iconSetting,
                      AppSizes.pfSettingsSize,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar (with ring) · name / email / phone / address (6 apart, width
/// 181) · pencil → Edit Profile. Fixed 152 high (avatar top → tabs).
class _Header extends GetView<ProfileController> {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.pfHeaderHeight,
      child: Stack(
        children: [
          Positioned(
            left: AppSizes.pfAvatarLeft,
            top: 0,
            child: Obx(
              () => UserAvatar(
                photoBase64: controller.photoBase64,
                size: AppSizes.pfAvatarSize,
                ring: true,
              ),
            ),
          ),
          Positioned(
            left: AppSizes.pfInfoLeft,
            top: AppSizes.pfInfoTop,
            width: AppSizes.pfInfoWidth,
            child: Obx(() {
              final lines = <Widget>[
                Text(
                  controller.fullName,
                  style: AppTextStyles.profileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (controller.email.isNotEmpty)
                  _line(controller.email, AppTextStyles.profileDetail),
                if (controller.phone.isNotEmpty)
                  _line(controller.phone, AppTextStyles.profileDetail),
                if (controller.address.isNotEmpty)
                  _line(
                    controller.address,
                    AppTextStyles.profileAddress,
                    maxLines: 2,
                  ),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < lines.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSizes.pfInfoLineGap),
                    lines[i],
                  ],
                ],
              );
            }),
          ),
          Positioned(
            right: AppSizes.pfPencilRight,
            top: AppSizes.pfPencilTop,
            child: Semantics(
              button: true,
              label: AppStrings.editProfileAction,
              child: GestureDetector(
                onTap: controller.openEditProfile,
                behavior: HitTestBehavior.opaque,
                child: const AppIcon(
                  AppAssets.iconPencil,
                  AppSizes.pfPencilSize,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _line(String text, TextStyle style, {int maxLines = 1}) => Text(
    text,
    style: style,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
  );
}

/// "Ongoing" | "History": equal halves inside 24 side margins, active =
/// teal text + 2px teal underline; 1px #EEEEEE full-width line below.
class _Tabs extends GetView<ProfileController> {
  const _Tabs();

  static const _labels = [AppStrings.ongoing, AppStrings.history];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.pfTabsPaddingH,
          ),
          child: Obx(
            () => Row(
              children: [
                for (var i = 0; i < _labels.length; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: controller.tabIndex.value == i,
                      child: GestureDetector(
                        onTap: () => controller.selectTab(i),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          children: [
                            SizedBox(
                              height: AppSizes.pfTabHeight,
                              child: Center(
                                child: Text(
                                  _labels[i],
                                  style: controller.tabIndex.value == i
                                      ? AppTextStyles.tabActive
                                      : AppTextStyles.tabInactive,
                                ),
                              ),
                            ),
                            ColoredBox(
                              color: controller.tabIndex.value == i
                                  ? AppColors.primary
                                  : AppColors.white,
                              child: const SizedBox(
                                height: AppSizes.pfTabUnderline,
                                width: double.infinity,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const ColoredBox(
          color: AppColors.tabDivider,
          child: SizedBox(height: AppSizes.pfTabDivider),
        ),
      ],
    );
  }
}

/// #F5F5F5 area: cards (21 side padding, 10 top, 10 apart) or the empty
/// state. Scrolls above the bottom nav.
class _OrderList extends GetView<ProfileController> {
  const _OrderList();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.profileListBackground,
      child: Obx(() {
        final history =
            controller.tabIndex.value == ProfileController.tabHistory;
        // Real orders, or the Figma samples while the tab has none.
        final List<OrderModel> orders = controller.visibleOrders(
          controller.tabIndex.value,
        );
        // Only reachable with AppConstants.showSampleOrders = false.
        if (orders.isEmpty) {
          return Center(
            child: Text(
              history ? AppStrings.noPastOrders : AppStrings.noOngoingOrders,
              style: AppTextStyles.emptyState,
            ),
          );
        }
        final now = controller.now;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.pfListPaddingH,
            AppSizes.pfListPaddingTop,
            AppSizes.pfListPaddingH,
            AppSizes.pfListPaddingBottom,
          ),
          itemCount: orders.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSizes.pfCardGap),
          itemBuilder: (_, i) => ProfileOrderCard(
            // By object: the 4 sample orders share one order id.
            key: ObjectKey(orders[i]),
            order: orders[i],
            now: now,
            onReOrder: history ? () => controller.reOrder(orders[i]) : null,
            onTap: history ? null : () => controller.openTracking(orders[i]),
          ),
        );
      }),
    );
  }
}
