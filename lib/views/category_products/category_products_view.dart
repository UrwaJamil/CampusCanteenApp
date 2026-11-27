import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/category_products_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/search_field.dart';
import 'add_to_cart_sheet.dart';

/// Figma frame "Categories / Pizza". Top bar + search identical to
/// Categories (search top 112). Product grid: first row top 161, 2 columns
/// of ProductCard (165 wide, column gap 9, row gap 30). No bottom nav.
/// Tapping a card's + slides the add-to-cart sheet up from the bottom.
class CategoryProductsView extends GetView<CategoryProductsController> {
  const CategoryProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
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
                    title: controller.categoryName,
                    onBack: controller.goBack,
                  ),
                  const SizedBox(height: AppSizes.catTopBarToSearch),
                  SearchField(
                    hint: AppStrings.searchHint,
                    controller: controller.searchController,
                    onChanged: controller.onSearchChanged,
                  ),
                  const SizedBox(height: AppSizes.cpSearchToGrid),
                  const Expanded(child: _ProductGrid()),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Obx(() {
              final open = controller.isSheetOpen;
              return IgnorePointer(
                ignoring: !open,
                child: AnimatedSlide(
                  offset: open ? Offset.zero : const Offset(0, 1),
                  duration: AppSizes.sheetAnimation,
                  curve: Curves.easeOutCubic,
                  child: const AddToCartSheet(),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ProductGrid extends GetView<CategoryProductsController> {
  const _ProductGrid();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.filtered;
      if (items.isEmpty) {
        return const Center(
          child: Text(
            AppStrings.noProductFound,
            style: AppTextStyles.emptyState,
          ),
        );
      }
      return GridView.builder(
        // While the sheet is open, the last cards can scroll above it.
        padding: EdgeInsets.only(
          bottom: controller.isSheetOpen
              ? AppSizes.sheetGridBottomPadding
              : AppSizes.cpGridBottomPadding,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSizes.cpGridSpacingH,
          mainAxisSpacing: AppSizes.cpGridSpacingV,
          mainAxisExtent: AppSizes.productCardHeight,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => ProductCard(
          product: items[i],
          onAdd: () => controller.selectProduct(items[i]),
        ),
      );
    });
  }
}
