import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_profile_controller.dart';
import '../../models/review_model.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_icons.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/user_avatar.dart';

/// Admin Profile tab (Figma "Supplier profile", 375 x 812). Figma tops:
/// top bar 46 (assumed) · header 96 (store photo 96 at left 20, info at
/// left 126) · reviews 40 below the header, blocks 158 high, 24 apart.
/// The reviews scroll above the shell's bottom nav.
class AdminProfileView extends GetView<AdminProfileController> {
  const AdminProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.apTopBarTop),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.adminPaddingH,
            ),
            child: BackTitleBar(
              title: AppStrings.profile,
              buttonSize: AppSizes.adminMenuButtonSize,
              onBack: controller.goBack,
              trailing: Semantics(
                button: true,
                label: AppStrings.editProfile,
                child: GestureDetector(
                  key: const ValueKey('admin-profile-edit'),
                  onTap: controller.openEditProfile,
                  behavior: HitTestBehavior.opaque,
                  // 40 wide (= the back button) so the title stays centred;
                  // the 22 pencil sits at its right edge (16 from the screen).
                  child: const SizedBox(
                    width: AppSizes.adminMenuButtonSize,
                    height: AppSizes.adminMenuButtonSize,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: AppIcon(
                        AppAssets.iconPencil,
                        AppSizes.apPencilSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.apTopBarToHeader),
          const _Header(),
          const SizedBox(height: AppSizes.apHeaderToList),
          Expanded(
            child: Obx(() {
              final reviews = controller.reviews;
              if (reviews.isEmpty) {
                return const Center(
                  child: Text(
                    AppStrings.noReviewsYet,
                    style: AppTextStyles.emptyState,
                  ),
                );
              }
              return ListView.separated(
                key: const ValueKey('admin-profile-reviews'),
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.adminPaddingH,
                  0,
                  AppSizes.adminPaddingH,
                  AppSizes.apListBottom,
                ),
                itemCount: reviews.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSizes.apReviewGap),
                itemBuilder: (_, i) => _ReviewBlock(
                  key: ValueKey('profile-review-${reviews[i].id}'),
                  review: reviews[i],
                  onTap: controller.openReviews,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Store photo (96, 2px #F5B800 ring + 3 white) · 10 · business name +
/// rating, email, phone, address (+ directions button), 6 apart.
class _Header extends GetView<AdminProfileController> {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSizes.apPhotoLeft,
        right: AppSizes.apInfoRight,
      ),
      child: Obx(
        () => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(
              key: const ValueKey('admin-profile-photo'),
              photoBase64: controller.photoBase64,
              size: AppSizes.apPhotoSize,
              ring: true,
              ringColor: AppColors.accent,
              ringWidth: AppSizes.storeRingWidth,
              fallbackAsset: AppAssets.zaraStore,
            ),
            const SizedBox(width: AppSizes.apPhotoToInfo),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.businessName,
                          key: const ValueKey('admin-profile-name'),
                          style: AppTextStyles.apBusinessName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        controller.ratingText,
                        key: const ValueKey('admin-profile-rating'),
                        style: AppTextStyles.apRating,
                      ),
                      const SizedBox(width: AppSizes.apRatingToStar),
                      const AppIcon(
                        AppAssets.iconYellowStar,
                        AppSizes.apRatingStar,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.apInfoLineGap),
                  Text(
                    controller.email,
                    style: AppTextStyles.apContact,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSizes.apInfoLineGap),
                  Text(
                    controller.phone,
                    style: AppTextStyles.apContact,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSizes.apInfoLineGap),
                  Row(
                    children: [
                      SizedBox(
                        width: AppSizes.apAddressWidth,
                        child: Text(
                          controller.address,
                          key: const ValueKey('admin-profile-address'),
                          style: AppTextStyles.apAddress,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      Semantics(
                        button: true,
                        label: AppStrings.openDirections,
                        child: GestureDetector(
                          key: const ValueKey('admin-profile-directions'),
                          onTap: controller.openDirections,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            // right 23 from the screen (the header has 16).
                            padding: EdgeInsets.only(
                              right:
                                  AppSizes.apDirectionRight -
                                  AppSizes.apInfoRight,
                            ),
                            child: AppIcon(
                              AppAssets.iconRoundedDirection,
                              AppSizes.apDirectionSize,
                            ),
                          ),
                        ),
                      ),
                    ],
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

/// One review (158 high, no background): quote mark 26 · 10 · "“text”"
/// (2 lines) · 12 · name + rating ★ · 2 · "Order Jan 24, 2024".
class _ReviewBlock extends StatelessWidget {
  const _ReviewBlock({super.key, required this.review, required this.onTap});

  final ReviewModel review;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = review.createdAt;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: AppSizes.apReviewBlockHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // format_quote turned half a circle, like the Figma mark.
            const RotatedBox(
              quarterTurns: 2,
              child: Icon(
                AppIcons.quote,
                size: AppSizes.apQuoteSize,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSizes.apQuoteToText),
            Text(
              AppStrings.quoted(review.text),
              style: AppTextStyles.apReviewText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSizes.apTextToName),
            Row(
              children: [
                Expanded(
                  child: Text(
                    review.userName.trim().isEmpty
                        ? AppStrings.customerFallback
                        : review.userName,
                    style: AppTextStyles.apReviewName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  Formatters.rating(review.rating),
                  style: AppTextStyles.apReviewRating,
                ),
                const SizedBox(width: AppSizes.apRatingToStar),
                const AppIcon(AppAssets.iconYellowStar, AppSizes.apReviewStar),
              ],
            ),
            const SizedBox(height: AppSizes.apNameToDate),
            Text(
              date == null
                  ? AppStrings.reviewOrderPrefix.trim()
                  : '${AppStrings.reviewOrderPrefix}'
                        '${Formatters.monthDayYear(date)}',
              style: AppTextStyles.apReviewDate,
            ),
          ],
        ),
      ),
    );
  }
}
