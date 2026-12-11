import 'package:flutter/material.dart';

import '../models/deal_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'app_image.dart';
import 'circle_buttons.dart';

/// User Home "Deals" card: 240 x 120, white, radius 8, card shadow,
/// padding 10. Image 100 x 100 (radius 8) · 10 · title (Poppins 500 13),
/// item names (400 10 grey), final price (Prompt 500 16 teal) and the teal
/// "+" (28) that adds the deal to the cart.
class HomeDealCard extends StatelessWidget {
  const HomeDealCard({super.key, required this.deal, required this.onAdd});

  final DealModel deal;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.homeDealCardWidth,
      height: AppSizes.homeDealCardHeight,
      padding: const EdgeInsets.all(AppSizes.homeDealCardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.homeDealCardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.orderCardShadow,
            blurRadius: AppSizes.pfCardShadowBlur,
            offset: Offset(0, AppSizes.pfCardShadowOffsetY),
          ),
        ],
      ),
      child: Row(
        children: [
          AppImage(
            imageBase64: deal.imageBase64,
            imageAsset: deal.imageAsset,
            width: AppSizes.homeDealImageSize,
            height: AppSizes.homeDealImageSize,
            fit: BoxFit.cover,
            radius: AppSizes.homeDealImageRadius,
          ),
          const SizedBox(width: AppSizes.homeDealImageToText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deal.title,
                  style: AppTextStyles.homeDealTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  deal.itemsText,
                  style: AppTextStyles.homeDealItems,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.price(deal.finalPrice),
                        key: const ValueKey('home-deal-price'),
                        style: AppTextStyles.productPrice,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AddCircleButton(
                      key: ValueKey('home-deal-add-${deal.id}'),
                      onTap: onAdd,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
