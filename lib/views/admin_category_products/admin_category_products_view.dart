import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_category_products_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/search_field.dart';
import '../../widgets/square_icon_button.dart';

/// Figma "Categories / Pizza" (admin): the user screen's layout (padding
/// 18, search 112, grid 161 of 165-wide ProductCards, gaps 9 / 30) with a
/// greenplus button right of the title (→ Add New Menu, category
/// preselected) and the edit circle on every card (→ Edit Menu). No sheet,
/// no cart. Back button 40 like the other admin bars.
class AdminCategoryProductsView
    extends GetView<AdminCategoryProductsController> {
  const AdminCategoryProductsView({super.key});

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
              const SizedBox(height: AppSizes.adminCatTopBarTop),
              BackTitleBar(
                title: controller.categoryName,
                buttonSize: AppSizes.adminMenuButtonSize,
                onBack: controller.goBack,
                trailing: SquareIconButton(
                  key: const ValueKey('admin-add-item'),
                  asset: AppAssets.iconGreenPlus,
                  iconSize: AppSizes.adminPlusIconSize,
                  semanticLabel: AppStrings.addItem,
                  onTap: controller.openAdd,
                ),
              ),
              const SizedBox(height: AppSizes.adminCatTopBarToSearch),
              SearchField(
                hint: AppStrings.searchHint,
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
              ),
              const SizedBox(height: AppSizes.cpSearchToGrid),
              Expanded(
                child: Obx(() {
                  final items = controller.filtered;
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        controller.items.isEmpty
                            ? AppStrings.noItemsYet
                            : AppStrings.noProductFound,
                        style: AppTextStyles.emptyState,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.only(
                      bottom: AppSizes.cpGridBottomPadding,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSizes.cpGridSpacingH,
                          mainAxisSpacing: AppSizes.cpGridSpacingV,
                          mainAxisExtent: AppSizes.productCardHeight,
                        ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => ProductCard(
                      key: ValueKey('admin-product-${items[i].id}'),
                      product: items[i],
                      onTap: () => controller.openEdit(items[i]),
                      onEdit: () => controller.openEdit(items[i]),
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
