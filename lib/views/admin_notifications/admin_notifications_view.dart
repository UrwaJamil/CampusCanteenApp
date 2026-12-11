import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_notifications_controller.dart';
import '../../models/admin_notification.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/formatters.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/thumb_image.dart';

/// Figma "Notification" (admin theme): standard back button + LEFT-aligned
/// "Notifications" 12 after it; full-width tabs "Notifications" |
/// "Messages (0)" (active 500 13 teal + 2px underline = text + 24, inactive
/// 400 13 grey, 1px #EEEEEE line); rows 76 high (sides 24, 1px #F0F0F0
/// between): avatar 54 · 12 · name + action (2 lines max) · 6 · "20 min
/// ago" · square 54 (r8). No bottom nav.
class AdminNotificationsView extends GetView<AdminNotificationsController> {
  const AdminNotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.adminCatTopBarTop),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.homePaddingH,
                ),
                child: BackTitleBar(
                  title: AppStrings.notifications,
                  onBack: controller.goBack,
                  centerTitle: false,
                  titleGap: AppSizes.adminLeftTitleGap,
                ),
              ),
              const SizedBox(height: AppSizes.notifBarToTabs),
              SizedBox(
                height: AppSizes.notifTabHeight,
                child: TabBar(
                  key: const ValueKey('notif-tabs'),
                  labelStyle: AppTextStyles.notifTabActive,
                  unselectedLabelStyle: AppTextStyles.notifTabInactive,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.hint,
                  indicatorSize: TabBarIndicatorSize.label,
                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: AppSizes.notifTabIndicator,
                    ),
                    // Underline = text width + 24.
                    insets: EdgeInsets.symmetric(
                      horizontal: -AppSizes.notifTabIndicatorExtra / 2,
                    ),
                  ),
                  dividerColor: AppColors.tabDivider,
                  dividerHeight: AppSizes.borderWidth,
                  tabs: [
                    const Tab(text: AppStrings.notifications),
                    Tab(text: AppStrings.messagesTab(controller.messagesCount)),
                  ],
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    _NotificationList(),
                    Center(
                      child: Text(
                        AppStrings.comingSoon,
                        style: AppTextStyles.emptyState,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationList extends GetView<AdminNotificationsController> {
  const _NotificationList();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.items;
      if (items.isEmpty) {
        return const Center(
          child: Text(
            AppStrings.noNotifications,
            style: AppTextStyles.emptyState,
          ),
        );
      }
      final now = controller.now;
      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.notifPaddingH),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(
          height: AppSizes.borderWidth,
          thickness: AppSizes.borderWidth,
          color: AppColors.notificationDivider,
        ),
        itemBuilder: (_, i) => _NotificationRow(
          key: ValueKey('notif-$i'),
          item: items[i],
          time: Formatters.relativeTime(items[i].at, now),
          onTap: () => controller.open(items[i]),
        ),
      );
    });
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    super.key,
    required this.item,
    required this.time,
    required this.onTap,
  });

  final AdminNotification item;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: AppSizes.notifRowHeight,
        child: Row(
          children: [
            ThumbImage(
              size: AppSizes.notifAvatarSize,
              circle: true,
              imageBase64: item.avatarBase64,
            ),
            const SizedBox(width: AppSizes.notifAvatarToText),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: item.name,
                          style: AppTextStyles.notifName,
                        ),
                        const TextSpan(text: ' '),
                        TextSpan(
                          text: item.action,
                          style: AppTextStyles.notifAction,
                        ),
                      ],
                    ),
                    style: AppTextStyles.notifAction,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSizes.notifTextToTime),
                  Text(time, style: AppTextStyles.notifTime, maxLines: 1),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.notifTextToImage),
            ThumbImage(
              size: AppSizes.notifImageSize,
              radius: AppSizes.notifImageRadius,
              imageAsset: item.imageAsset,
            ),
          ],
        ),
      ),
    );
  }
}
