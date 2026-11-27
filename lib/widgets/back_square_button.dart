import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';

/// [size] x [size] rounded square (radius 8, 1px #E0E0E0, white) with a
/// teal arrow_back_ios_new (16). Default 36 (Categories, Category Products,
/// Cart); the order screens pass [AppSizes.orderBackButtonSize] (40).
class BackSquareButton extends StatelessWidget {
  const BackSquareButton({
    super.key,
    required this.onTap,
    this.size = AppSizes.backButtonSize,
  });

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.backButtonRadius),
            border: Border.all(
              color: AppColors.backButtonBorder,
              width: AppSizes.borderWidth,
            ),
          ),
          child: const Icon(
            AppIcons.back,
            size: AppSizes.backIconSize,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
