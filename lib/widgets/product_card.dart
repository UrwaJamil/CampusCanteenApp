import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';

/// Popular product card: white, radius 8, soft shadow, 8px padding.
/// Image 138 high (fills width, contain) → name (Prompt 12, 2 lines, 36 box)
/// → price "Rs 500" (Prompt 16, teal) + round 28px add button.
/// Fixed height [AppSizes.productCardHeight]; use it as the grid's
/// mainAxisExtent.
///
/// [onTap]: whole-card tap with an InkWell ripple clipped to radius 8 (the
/// white fill lives on the Material so the ripple paints on it; the shadow
/// stays on the outer box). The "+" button handles its own tap ([onAdd]).
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onAdd, this.onTap});

  final ProductModel product;
  final VoidCallback? onAdd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.productCardRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppSizes.shadowBlur,
            offset: Offset(0, AppSizes.shadowOffsetY),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.productCardPadding),
            child: _content(),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.productImageRadius),
          child: SizedBox(
            height: AppSizes.productImageHeight,
            child: Image.asset(product.image, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: AppSizes.productImageToName),
        SizedBox(
          height: AppSizes.productNameHeight,
          child: Text(
            product.name,
            style: AppTextStyles.productName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: AppSizes.productNameToPriceRow),
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.price(product.price),
                style: AppTextStyles.productPrice,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _AddButton(onTap: onAdd),
          ],
        ),
      ],
    );
  }
}

/// 28 x 28 teal circle with the white plus.png (14 x 14) centred.
class _AddButton extends StatelessWidget {
  const _AddButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSizes.addButtonSize,
        height: AppSizes.addButtonSize,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        // plus.png is already white: no tint.
        child: const AppIcon(AppAssets.iconPlus, AppSizes.plusIconSize),
      ),
    );
  }
}
