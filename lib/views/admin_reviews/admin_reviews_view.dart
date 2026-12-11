import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_reviews_controller.dart';
import '../../models/review_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_icons.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/formatters.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/thumb_image.dart';

/// Figma "Review Screen" (admin theme; drawer "Feedbacks"): standard back
/// button + LEFT-aligned "Reviews" 12 after it. List sides 24, 18 apart:
/// avatar 43 (top-left) · 12 · card (#F6F8FA, r12, padding 14): date
/// dd/MM/yyyy + "..." · 6 · title · 4 · 5 stars (14, #F5B800) · 8 · text.
class AdminReviewsView extends GetView<AdminReviewsController> {
  const AdminReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                title: AppStrings.reviews,
                onBack: controller.goBack,
                centerTitle: false,
                titleGap: AppSizes.adminLeftTitleGap,
              ),
            ),
            const SizedBox(height: AppSizes.reviewsBarToList),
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
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.reviewsPaddingH,
                    0,
                    AppSizes.reviewsPaddingH,
                    AppSizes.adminListBottom,
                  ),
                  itemCount: reviews.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSizes.reviewGap),
                  itemBuilder: (_, i) => _ReviewItem(
                    key: ValueKey('review-${reviews[i].id}'),
                    review: reviews[i],
                    onMore: () => controller.openMenu(reviews[i]),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem({super.key, required this.review, required this.onMore});

  final ReviewModel review;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ThumbImage(
          size: AppSizes.reviewAvatarSize,
          circle: true,
          imageBase64: review.userPhotoBase64,
        ),
        const SizedBox(width: AppSizes.reviewAvatarToCard),
        Expanded(
          child: Container(
            key: const ValueKey('review-card'),
            padding: const EdgeInsets.all(AppSizes.reviewCardPadding),
            decoration: BoxDecoration(
              color: AppColors.reviewCard,
              borderRadius: BorderRadius.circular(AppSizes.reviewCardRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.createdAt == null
                            ? ''
                            : Formatters.dateSlash(review.createdAt!),
                        style: AppTextStyles.reviewDate,
                        maxLines: 1,
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: AppStrings.moreOptions,
                      child: GestureDetector(
                        key: ValueKey('review-more-${review.id}'),
                        onTap: onMore,
                        behavior: HitTestBehavior.opaque,
                        child: const Icon(
                          AppIcons.moreHoriz,
                          size: AppSizes.reviewMoreIconSize,
                          color: AppColors.hint,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.reviewDateToTitle),
                Text(review.title, style: AppTextStyles.reviewTitle),
                const SizedBox(height: AppSizes.reviewTitleToStars),
                Row(
                  key: const ValueKey('review-stars'),
                  children: [
                    for (var s = 1; s <= ReviewModel.maxRating; s++)
                      Icon(
                        s <= review.rating
                            ? AppIcons.star
                            : s - 0.5 <= review.rating
                            ? AppIcons.starHalf
                            : AppIcons.starBorder,
                        size: AppSizes.reviewStarSize,
                        color: AppColors.star,
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.reviewStarsToText),
                Text(review.text, style: AppTextStyles.reviewText),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
