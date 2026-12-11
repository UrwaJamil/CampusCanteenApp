import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';
import 'app_image.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';
import 'quantity_button.dart';

/// Cart line (Figma "Cart"): fills the padded width, 98 high, white,
/// 1px #E5E5E5 border, radius 6, no shadow. Positions are measured from the
/// card's outer edge (DecoratedBox adds no padding for the border):
/// image 80 x 80 at (9, 9) · name at (108, 14) · bin.png 20 at 10 from
/// top/right · unit price 18 from the bottom · quantity row 12 from
/// bottom/right (minus 20 · 14 · qty · 14 · plus 20).
class CartItemCard extends StatelessWidget {
  const CartItemCard({
    super.key,
    required this.item,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
  });

  final CartItem item;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.cartCardHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.cartCardRadius),
          border: Border.all(
            color: AppColors.cartCardBorder,
            width: AppSizes.borderWidth,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: AppSizes.cartImageInset,
              top: AppSizes.cartImageInset,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.cartImageRadius),
                child: AppImage(
                  imageBase64: item.imageBase64,
                  imageAsset: item.image,
                  width: AppSizes.cartImageSize,
                  height: AppSizes.cartImageSize,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              left: AppSizes.cartNameLeft,
              top: AppSizes.cartNameTop,
              right:
                  AppSizes.cartDeleteInset +
                  AppSizes.cartDeleteSize +
                  AppSizes.cartNameToDelete,
              child: Text(
                item.name,
                style: AppTextStyles.cartItemName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Positioned(
              top: AppSizes.cartDeleteInset,
              right: AppSizes.cartDeleteInset,
              child: Semantics(
                button: true,
                label: AppStrings.removeItem,
                child: GestureDetector(
                  onTap: onRemove,
                  behavior: HitTestBehavior.opaque,
                  // Red bin PNG: no tint.
                  child: const AppIcon(
                    AppAssets.iconBin,
                    AppSizes.cartDeleteSize,
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSizes.cartNameLeft,
              bottom: AppSizes.cartPriceBottom,
              child: Text(
                AppStrings.price(item.price),
                style: AppTextStyles.cartItemPrice,
                maxLines: 1,
              ),
            ),
            Positioned(
              right: AppSizes.cartQtyInset,
              bottom: AppSizes.cartQtyRowBottom,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  QuantityButton(
                    icon: AppAssets.iconMinus,
                    size: AppSizes.cartQtyButtonSize,
                    iconSize: AppSizes.cartQtyIconSize,
                    color: AppColors.primary,
                    semanticLabel: AppStrings.decreaseQuantity,
                    onTap: onDecrement,
                  ),
                  const SizedBox(width: AppSizes.cartQtyGap),
                  Text('${item.quantity}', style: AppTextStyles.cartQuantity),
                  const SizedBox(width: AppSizes.cartQtyGap),
                  QuantityButton(
                    icon: AppAssets.iconPlus,
                    size: AppSizes.cartQtyButtonSize,
                    iconSize: AppSizes.cartQtyIconSize,
                    color: AppColors.primary,
                    semanticLabel: AppStrings.increaseQuantity,
                    onTap: onIncrement,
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
