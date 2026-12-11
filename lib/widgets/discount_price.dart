import 'package:flutter/material.dart';

import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';

/// Final price (Prompt 500 16 #008C8C) and, when [oldPrice] is given, the
/// old price struck through (Poppins 400 11 #9AA0A6) 4 after it, on one
/// baseline. The old price gives way (ellipsis) first. Used by ProductCard
/// and the admin DealCard.
class DiscountPrice extends StatelessWidget {
  const DiscountPrice({super.key, required this.finalPrice, this.oldPrice});

  final int finalPrice;

  /// Null = no discount (only the final price).
  final int? oldPrice;

  @override
  Widget build(BuildContext context) {
    final price = Text(
      AppStrings.price(finalPrice),
      key: const ValueKey('product-final-price'),
      style: AppTextStyles.productPrice,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (oldPrice == null) return price;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(child: price),
        const SizedBox(width: AppSizes.oldPriceGap),
        Flexible(
          child: Text(
            AppStrings.price(oldPrice!),
            key: const ValueKey('product-old-price'),
            style: AppTextStyles.oldPrice,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
