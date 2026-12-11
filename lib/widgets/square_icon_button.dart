import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import 'app_icon.dart';

/// Admin 40 x 40 rounded square (radius 8, 1px #E0E0E0) with a PNG icon
/// centred, untinted: the Dashboard menu button (leftMenu 20) and the "+"
/// buttons (greenplus 18) on Categories / Category Products.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.asset,
    required this.iconSize,
    required this.onTap,
    required this.semanticLabel,
  });

  final String asset;
  final double iconSize;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: AppSizes.adminMenuButtonSize,
          height: AppSizes.adminMenuButtonSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.adminMenuButtonRadius),
            border: Border.all(
              color: AppColors.adminMenuBorder,
              width: AppSizes.borderWidth,
            ),
          ),
          child: AppIcon(asset, iconSize),
        ),
      ),
    );
  }
}
