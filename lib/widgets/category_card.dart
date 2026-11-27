import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import 'category_item.dart';

/// Categories grid card: #EBEBEB, radius 4, no shadow, 114 high.
/// Image 16px from the top, centred; label 4px below.
class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, this.onTap});

  final CategoryModel category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.categoryCardHeight,
      decoration: BoxDecoration(
        color: AppColors.categoryCard,
        borderRadius: BorderRadius.circular(AppSizes.categoryCardRadius),
      ),
      padding: const EdgeInsets.only(top: AppSizes.categoryCardImageTop),
      alignment: Alignment.topCenter,
      child: CategoryItem(category: category, onTap: onTap),
    );
  }
}
