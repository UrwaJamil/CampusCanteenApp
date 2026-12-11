import 'package:flutter/material.dart';

import '../models/deal_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'app_image.dart';
import 'circle_buttons.dart';
import 'discount_price.dart';

/// Admin Deals card: white, radius 6, card shadow, padding 10. Image 64 x
/// 64 (radius 6) · 10 · title (Poppins 500 14), item names
/// (400 11 grey, max 2 lines), final price (Prompt 500 16 teal) with the
/// old price struck through. Right: active Switch (#008C8C) + edit circle.
class DealCard extends StatelessWidget {
  const DealCard({
    super.key,
    required this.deal,
    required this.onActiveChanged,
    required this.onEdit,
  });

  final DealModel deal;
  final ValueChanged<bool> onActiveChanged;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.dealCardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.dealCardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.orderCardShadow,
            blurRadius: AppSizes.pfCardShadowBlur,
            offset: Offset(0, AppSizes.pfCardShadowOffsetY),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppImage(
            imageBase64: deal.imageBase64,
            imageAsset: deal.imageAsset,
            width: AppSizes.dealImageSize,
            height: AppSizes.dealImageSize,
            fit: BoxFit.cover,
            radius: AppSizes.dealImageRadius,
          ),
          const SizedBox(width: AppSizes.dealImageToText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        deal.title,
                        style: AppTextStyles.dealTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.dealTitleToItems),
                Text(
                  deal.itemsText,
                  style: AppTextStyles.dealItems,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.dealItemsToPrice),
                DiscountPrice(
                  finalPrice: deal.finalPrice,
                  oldPrice: deal.hasDiscount ? deal.price : null,
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                key: ValueKey('deal-active-${deal.id}'),
                value: deal.isActive,
                onChanged: onActiveChanged,
                activeTrackColor: AppColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              const SizedBox(height: AppSizes.dealSwitchToEdit),
              EditCircleButton(
                key: ValueKey('deal-edit-${deal.id}'),
                onTap: onEdit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
