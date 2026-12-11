import 'package:flutter/material.dart';

import '../models/category_model.dart';
import 'app_image.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// Category image (58 x 58) + 4px gap + centred label (76 x 21).
/// Used in the Home horizontal list and inside [CategoryCard].
class CategoryItem extends StatelessWidget {
  const CategoryItem({super.key, required this.category, this.onTap});

  final CategoryModel category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: AppSizes.categoryItemWidth,
        height: AppSizes.categoryItemHeight,
        child: Column(
          children: [
            AppImage(
              imageBase64: category.imageBase64,
              imageAsset: category.imageAsset,
              width: AppSizes.categoryImageSize,
              height: AppSizes.categoryImageSize,
              radius: AppSizes.categoryCardRadius,
            ),
            const SizedBox(height: AppSizes.categoryImageToLabel),
            SizedBox(
              height: AppSizes.categoryLabelHeight,
              child: Text(
                category.name,
                style: AppTextStyles.categoryLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
