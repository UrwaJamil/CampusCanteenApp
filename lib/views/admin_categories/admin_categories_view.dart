import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_categories_controller.dart';
import '../../controllers/admin_shell_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/admin_category_card.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/search_field.dart';
import '../../widgets/square_icon_button.dart';

/// Figma "Categories" (admin), the shell's Categories tab. Padding 18.
/// Top bar (assumed top 56): back 40 (→ Dashboard tab) · "Categories"
/// (Poppins 500 16, centred) · greenplus 40 (→ Adding New Category).
/// Search at 112 like the user screen; grid from 169: 2 columns 157 x 114,
/// gaps 25 / 16, [AdminCategoryCard] (tap → products, long-press →
/// Rename / Delete).
class AdminCategoriesView extends GetView<AdminCategoriesController> {
  const AdminCategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.homePaddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.adminCatTopBarTop),
            BackTitleBar(
              title: AppStrings.categories,
              buttonSize: AppSizes.adminMenuButtonSize,
              onBack: () => Get.find<AdminShellController>().showDashboard(),
              trailing: SquareIconButton(
                key: const ValueKey('admin-add-category'),
                asset: AppAssets.iconGreenPlus,
                iconSize: AppSizes.adminPlusIconSize,
                semanticLabel: AppStrings.addCategory,
                onTap: controller.showAddDialog,
              ),
            ),
            const SizedBox(height: AppSizes.adminCatTopBarToSearch),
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
                // Read here so count changes rebuild the grid.
                final counts = Map.of(controller.itemCounts);
                return GridView.builder(
                  padding: const EdgeInsets.only(
                    bottom: AppSizes.categoryGridBottomPadding,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSizes.categoryGridSpacingH,
                    mainAxisSpacing: AppSizes.categoryGridSpacingV,
                    mainAxisExtent: AppSizes.categoryCardHeight,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final category = items[i];
                    return AdminCategoryCard(
                      key: ValueKey('admin-category-${category.id}'),
                      name: category.name,
                      itemCount: counts[category.id] ?? 0,
                      onTap: () => controller.openCategory(category),
                      onLongPress: () => controller.showActions(category),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
