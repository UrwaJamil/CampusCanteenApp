import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// Admin Dashboard stat card: #E6F4F4, radius 8, soft shadow (black 6%,
/// blur 8), padding 12, 129 high. 2-line label at the top, big number at
/// the bottom-left.
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.statCardHeight,
      padding: const EdgeInsets.all(AppSizes.statCardPadding),
      decoration: BoxDecoration(
        color: AppColors.statCard,
        borderRadius: BorderRadius.circular(AppSizes.statCardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.orderCardShadow,
            blurRadius: AppSizes.statCardShadowBlur,
            offset: Offset(0, AppSizes.statCardShadowOffsetY),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.statLabel, maxLines: 2),
          const Spacer(),
          Text('$value', style: AppTextStyles.statValue, maxLines: 1),
        ],
      ),
    );
  }
}
