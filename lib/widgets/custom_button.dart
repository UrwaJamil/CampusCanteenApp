import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// Primary teal button: full content width. Defaults: 48 high, radius 8,
/// [AppTextStyles.button]. Other screens pass their Figma [height],
/// [radius] and [textStyle] (Proceed to Order 46/4, ADD TO CART 62/12).
/// While [isLoading] is true it shows a small white spinner and ignores taps.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.height = AppSizes.buttonHeight,
    this.radius = AppSizes.buttonRadius,
    this.textStyle = AppTextStyles.button,
    this.backgroundColor = AppColors.primary,
    this.borderColor,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final double radius;
  final TextStyle textStyle;

  /// Fill (default teal). An outlined button passes white + [borderColor]
  /// (admin "Cancel": white, 1px #F04C3B, red text via [textStyle]).
  final Color backgroundColor;

  /// 1px border; defaults to [backgroundColor].
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: borderColor ?? backgroundColor,
        width: AppSizes.borderWidth,
      ),
    );

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textStyle.color ?? AppColors.white,
          // Keep the fill while loading (disabled state).
          disabledBackgroundColor: backgroundColor,
          disabledForegroundColor: textStyle.color ?? AppColors.white,
          elevation: 0,
          shape: shape,
          // Text is centred in the fixed height: horizontal padding only.
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.buttonPaddingH,
          ),
          textStyle: textStyle,
        ),
        child: isLoading
            ? const SizedBox(
                width: AppSizes.buttonLoaderSize,
                height: AppSizes.buttonLoaderSize,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.buttonLoaderStroke,
                  color: AppColors.white,
                ),
              )
            : Text(text, style: textStyle, maxLines: 1),
      ),
    );
  }
}
