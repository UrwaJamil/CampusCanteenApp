import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import '../utils/formatters.dart';

/// Figma "20 RUNNING ORDERS" / "05 ORDER REQUEST": white, 90 high, radius
/// 20, soft shadow (black 6%, blur 10), padding 14; 2-digit number
/// (Poppins 700 34 #181C2E) · 4 · uppercase label (Poppins 500 10
/// #9AA0A6, letter spacing 0.5). Tappable.
class SmallStatCard extends StatelessWidget {
  const SmallStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.smallStatRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: AppColors.orderCardShadow,
            blurRadius: AppSizes.smallStatShadowBlur,
            offset: Offset(0, AppSizes.smallStatShadowOffsetY),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: AppSizes.smallStatHeight,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.smallStatPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Formatters.twoDigits(value),
                    style: AppTextStyles.smallStatNumber,
                    maxLines: 1,
                  ),
                  const SizedBox(height: AppSizes.smallStatNumberToLabel),
                  Text(
                    label,
                    style: AppTextStyles.smallStatLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
