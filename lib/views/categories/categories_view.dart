import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/categories_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/category_card.dart';
import '../../widgets/search_field.dart';

/// Figma frame "Categories". Figma tops: search 112 · first card 169
/// (image 185, label 247). Grid: 2 columns, gaps 25 / 16, card 114 high.
/// Tapping a card opens Category Products for that category.
class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.homePaddingH,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.catTopBarTop),
              BackTitleBar(
                title: AppStrings.categories,
                onBack: controller.goBack,
              ),
              const SizedBox(height: AppSizes.catTopBarToSearch),
              SearchField(
                hint: AppStrings.searchHint,
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
              ),
              const SizedBox(height: AppSizes.catSearchToGrid),
              Expanded(
                child: Obx(() {
                  final items = controller.filtered;
                  if (items.isEmpty) {
                    return const Center(
                      child: Text(
                        AppStrings.noCategoryFound,
                        style: AppTextStyles.emptyState,
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.only(
                      bottom: AppSizes.categoryGridBottomPadding,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSizes.categoryGridSpacingH,
                          mainAxisSpacing: AppSizes.categoryGridSpacingV,
                          mainAxisExtent: AppSizes.categoryCardHeight,
                        ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => CategoryCard(
                      category: items[i],
                      onTap: () => controller.openCategory(items[i]),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
