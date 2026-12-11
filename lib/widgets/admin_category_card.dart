import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';

/// Admin Categories grid card: #EEF6F6, radius 4, no shadow, 114 high
/// (157 wide at 375). Centred column: name (Poppins 400 10) · 8 · item
/// count (400 14) · "Items" (400 14). Tap and long-press with a ripple.
class AdminCategoryCard extends StatelessWidget {
  const AdminCategoryCard({
    super.key,
    required this.name,
    required this.itemCount,
    this.onTap,
    this.onLongPress,
  });

  final String name;
  final int itemCount;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.categoryCardRadius);
    return Material(
      color: AppColors.adminCategoryCard,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          height: AppSizes.categoryCardHeight,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                style: AppTextStyles.adminCategoryName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSizes.adminCatNameToCount),
              Text('$itemCount', style: AppTextStyles.adminCategoryCount),
              const Text(
                AppStrings.items,
                style: AppTextStyles.adminCategoryCount,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
