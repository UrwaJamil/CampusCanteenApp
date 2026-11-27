import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';

/// 42 x 42 #EEEEEE circle with a black close icon (18). Add Card top bar.
class CircleCloseButton extends StatelessWidget {
  const CircleCloseButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.close,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSizes.acCloseSize,
          height: AppSizes.acCloseSize,
          alignment: Alignment.center, // icon keeps its own 18px size
          decoration: const BoxDecoration(
            color: AppColors.closeButtonBackground,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            AppIcons.close,
            size: AppSizes.acCloseIconSize,
            color: AppColors.closeIcon,
          ),
        ),
      ),
    );
  }
}
