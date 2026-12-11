import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/category_item.dart';
import '../../widgets/home_deal_card.dart';
import '../../widgets/product_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/user_avatar.dart';

/// Home tab body. Figma tops: Categories header 173 · category images 214 ·
/// labels 276 · "Most Popular" 335. Everything scrolls together; the bottom
/// nav (in HomeView) stays fixed.
class HomeContent extends GetView<HomeController> {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.homePaddingH,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSizes.homeHeaderTop),
                  const _HomeHeader(),
                  const SizedBox(height: AppSizes.homeAvatarToGreeting),
                  const _Greeting(),
                  const SizedBox(height: AppSizes.homeGreetingToCategories),
                  SectionHeader(
                    title: AppStrings.categories,
                    actionText: AppStrings.seeAll,
                    onAction: controller.openCategories,
                  ),
                  const SizedBox(height: AppSizes.homeCategoriesHeaderToList),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: AppSizes.categoryItemHeight,
              // Live categories (Firestore).
              child: Obx(
                () => ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.categoryListPaddingLeft,
                  ),
                  itemCount: controller.categories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSizes.categoryListSpacing),
                  itemBuilder: (_, i) => CategoryItem(
                    category: controller.categories[i],
                    onTap: () => controller.openCategoryProducts(
                      controller.categories[i],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // "Deals": only while there are active Firestore deals.
          SliverToBoxAdapter(
            child: Obx(() {
              final deals = controller.visibleDeals;
              if (deals.isEmpty) return const SizedBox.shrink();
              return Column(
                key: const ValueKey('home-deals'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(
                      left: AppSizes.homeMostPopularLeft,
                      right: AppSizes.homePaddingH,
                      top: AppSizes.homeListToMostPopular,
                      bottom: AppSizes.homeDealsTitleToList,
                    ),
                    child: Text(
                      AppStrings.deals,
                      style: AppTextStyles.sectionTitleTight,
                    ),
                  ),
                  SizedBox(
                    height:
                        AppSizes.homeDealCardHeight +
                        2 * AppSizes.homeDealListPaddingV,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.homePaddingH,
                        vertical: AppSizes.homeDealListPaddingV,
                      ),
                      itemCount: deals.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSizes.homeDealSpacing),
                      itemBuilder: (_, i) => HomeDealCard(
                        deal: deals[i],
                        onAdd: () => controller.addDealToCart(deals[i]),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppSizes.homeMostPopularLeft,
                right: AppSizes.homePaddingH,
                top: AppSizes.homeListToMostPopular,
                bottom: AppSizes.homeMostPopularToGrid,
              ),
              child: Text(
                AppStrings.mostPopular,
                style: AppTextStyles.sectionTitleTight,
              ),
            ),
          ),
          // Live popular products (Firestore).
          Obx(
            () => SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.homePaddingH,
                0,
                AppSizes.homePaddingH,
                AppSizes.productGridBottomPadding,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSizes.productGridSpacingH,
                  mainAxisSpacing: AppSizes.productGridSpacingV,
                  mainAxisExtent: AppSizes.productCardHeight,
                ),
                itemCount: controller.popularProducts.length,
                itemBuilder: (_, i) {
                  final product = controller.popularProducts[i];
                  return ProductCard(
                    product: product,
                    onTap: () => controller.openProduct(product),
                    onAdd: () => controller.quickAdd(product),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar (46) · name (#F5B800) over city (#9AA0A6) · notification.png (24).
class _HomeHeader extends GetView<HomeController> {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Profile photo (base64) or the grey person fallback.
        Obx(
          () => UserAvatar(
            photoBase64: controller.photoBase64,
            size: AppSizes.avatarSize,
          ),
        ),
        const SizedBox(width: AppSizes.avatarToName),
        Expanded(
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.fullName,
                  style: AppTextStyles.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  controller.city,
                  style: AppTextStyles.userCity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        // Black bell + yellow dot are both in the PNG: no tint, no extra dot.
        const AppIcon(AppAssets.iconNotification, AppSizes.bellIconSize),
      ],
    );
  }
}

/// "Hey `firstName`, " (400) + "Good Afternoon!" (600), one RichText.
class _Greeting extends GetView<HomeController> {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.greetingHeight,
      child: Obx(
        () => Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: AppStrings.heyName(controller.firstName),
                style: AppTextStyles.greeting,
              ),
              TextSpan(
                text: controller.greeting,
                style: AppTextStyles.greetingBold,
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
