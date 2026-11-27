import 'package:flutter/material.dart';

import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'custom_button.dart';

/// Plain white bottom bar (no grey panel) with one teal button at its top:
/// 46 high, radius 4, Poppins 500 14. [height] = frame bottom − the
/// button's Figma top (720 → 92, 733 → 79). Use as
/// `Scaffold.bottomNavigationBar` (the keyboard covers it).
class BottomButtonBar extends StatelessWidget {
  const BottomButtonBar({
    super.key,
    required this.text,
    required this.onPressed,
    this.height = AppSizes.stButtonBarHeight,
    this.paddingH = AppSizes.stButtonPaddingH,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final double height;
  final double paddingH;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: paddingH),
        child: Align(
          alignment: Alignment.topCenter,
          child: CustomButton(
            text: text,
            onPressed: onPressed,
            isLoading: isLoading,
            height: AppSizes.stButtonHeight,
            radius: AppSizes.stButtonRadius,
            textStyle: AppTextStyles.stButton,
          ),
        ),
      ),
    );
  }
}
