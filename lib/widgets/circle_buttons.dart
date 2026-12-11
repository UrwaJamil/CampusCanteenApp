import 'package:flutter/material.dart';

import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import 'app_icon.dart';

/// Admin: 28 x 28 #CDE9E9 circle with greenEdit.png (14 x 14, untinted).
class EditCircleButton extends StatelessWidget {
  const EditCircleButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.editItem,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSizes.editButtonSize,
          height: AppSizes.editButtonSize,
          decoration: const BoxDecoration(
            color: AppColors.editButton,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const AppIcon(AppAssets.iconGreenEdit, AppSizes.editIconSize),
        ),
      ),
    );
  }
}

/// 28 x 28 teal circle with the white plus.png (14 x 14) centred.
class AddCircleButton extends StatelessWidget {
  const AddCircleButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSizes.addButtonSize,
        height: AppSizes.addButtonSize,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        // plus.png is already white: no tint.
        child: const AppIcon(AppAssets.iconPlus, AppSizes.plusIconSize),
      ),
    );
  }
}
