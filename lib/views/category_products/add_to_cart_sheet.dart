import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/category_products_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/quantity_button.dart';

/// Add-to-cart panel ("Categories / Pizza" bottom sheet): full width,
/// 185 high, #EEF2F6, top radius 24, no shadow. Inside (from the panel top):
/// total "Rs 500" (Sen 28, box 34 high) at (24, 28) · quantity pill 125 x 48 at top 20, right 20 ·
/// ADD TO CART 62 high at top 92, left/right 24.
class AddToCartSheet extends GetView<CategoryProductsController> {
  const AddToCartSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.sheetHeight,
      decoration: const BoxDecoration(
        color: AppColors.sheetBackground,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.sheetRadius),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: AppSizes.sheetPaddingH,
            top: AppSizes.sheetTotalTop,
            right:
                AppSizes.sheetPillRight +
                AppSizes.sheetPillWidth +
                AppSizes.sheetTotalToPill,
            height: AppSizes.sheetTotalBoxHeight,
            child: Obx(
              () => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.price(controller.total),
                  style: AppTextStyles.sheetTotal,
                  maxLines: 1,
                ),
              ),
            ),
          ),
          const Positioned(
            top: AppSizes.sheetPillTop,
            right: AppSizes.sheetPillRight,
            child: _QuantityPill(),
          ),
          Positioned(
            left: AppSizes.sheetPaddingH,
            right: AppSizes.sheetPaddingH,
            top: AppSizes.sheetButtonTop,
            child: CustomButton(
              text: AppStrings.addToCart,
              onPressed: controller.addToCart,
              height: AppSizes.sheetButtonHeight,
              radius: AppSizes.sheetButtonRadius,
              textStyle: AppTextStyles.addToCart,
            ),
          ),
        ],
      ),
    );
  }
}

/// 125 x 48 teal pill: [-] quantity [+]. Buttons are 24 circles of white
/// 25% with white 14 x 14 glyphs. Minus stops at 1.
class _QuantityPill extends GetView<CategoryProductsController> {
  const _QuantityPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.sheetPillWidth,
      height: AppSizes.sheetPillHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sheetPillPaddingH,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSizes.sheetPillHeight / 2),
      ),
      child: Row(
        children: [
          QuantityButton(
            icon: AppAssets.iconMinus,
            size: AppSizes.sheetQtyButtonSize,
            iconSize: AppSizes.sheetQtyIconSize,
            color: AppColors.quantityButtonOnPrimary,
            semanticLabel: AppStrings.decreaseQuantity,
            onTap: controller.decrement,
          ),
          Expanded(
            child: Obx(
              () => Text(
                '${controller.quantity.value}',
                style: AppTextStyles.sheetQuantity,
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ),
          ),
          QuantityButton(
            icon: AppAssets.iconPlus,
            size: AppSizes.sheetQtyButtonSize,
            iconSize: AppSizes.sheetQtyIconSize,
            color: AppColors.quantityButtonOnPrimary,
            semanticLabel: AppStrings.increaseQuantity,
            onTap: controller.increment,
          ),
        ],
      ),
    );
  }
}
