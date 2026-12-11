import 'package:flutter/material.dart';

import '../models/product_model.dart';
import 'app_image.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'circle_buttons.dart';
import 'discount_price.dart';

/// Popular product card: white, radius 8, soft shadow, 8px padding.
/// Image 138 high (fills width, contain) → name (Prompt 12, 2 lines, 36 box)
/// → price "Rs 500" (Prompt 16, teal) + round 28px add button.
/// Fixed height [AppSizes.productCardHeight]; use it as the grid's
/// mainAxisExtent.
///
/// Discount: when [ProductModel.hasDiscount] the price row shows the final
/// price (Prompt 500 16 teal) and the old price struck through (Poppins 400
/// 11 #9AA0A6) [AppSizes.oldPriceGap] after it.
///
/// [onEdit] (admin): replaces the teal "+" with greenEdit.png (14) in a 28
/// #CDE9E9 circle.
///
/// [onTap]: whole-card tap with an InkWell ripple clipped to radius 8 (the
/// white fill lives on the Material so the ripple paints on it; the shadow
/// stays on the outer box). The "+" button handles its own tap ([onAdd]).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onAdd,
    this.onTap,
    this.onEdit,
  });

  final ProductModel product;
  final VoidCallback? onAdd;
  final VoidCallback? onTap;

  /// Admin: shows the edit circle instead of "+" (and [onAdd] is unused).
  final VoidCallback? onEdit;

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
            child: AppImage(
              imageBase64: product.imageBase64,
              imageAsset: product.imageAsset,
              width: double.infinity,
            ),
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
              child: DiscountPrice(
                finalPrice: product.finalPrice,
                oldPrice: product.hasDiscount ? product.price : null,
              ),
            ),
            if (onEdit != null)
              EditCircleButton(onTap: onEdit!)
            else
              AddCircleButton(onTap: onAdd),
          ],
        ),
      ],
    );
  }
}
