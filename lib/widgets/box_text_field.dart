import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// Fixed-height multi-line text box (Add Delivery Address boxes). Same
/// border as [CustomTextField]: 1px #9AA0A6, focused #008C8C, red when
/// [hasError], radius 8, white fill. Text [AppTextStyles.deliveryBoxText]
/// (Lato 12 / 1.4), inset 9 left / 10 top. The box keeps [height]; longer
/// text scrolls inside it. The error message is shown by the screen (below
/// the box) so the box height never changes.
class BoxTextField extends StatelessWidget {
  const BoxTextField({
    super.key,
    required this.controller,
    required this.height,
    this.textAlign = TextAlign.start,
    this.hasError = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final double height;
  final TextAlign textAlign;
  final bool hasError;
  final ValueChanged<String>? onChanged;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSizes.adBoxRadius),
    borderSide: BorderSide(color: color, width: AppSizes.borderWidth),
  );

  @override
  Widget build(BuildContext context) {
    final enabled = _border(hasError ? AppColors.error : AppColors.fieldBorder);
    final focused = _border(hasError ? AppColors.error : AppColors.primary);
    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        expands: true,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textAlign: textAlign,
        textAlignVertical: TextAlignVertical.top,
        style: AppTextStyles.deliveryBoxText,
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.fromLTRB(
            AppSizes.deliveryBoxPaddingLeft,
            AppSizes.deliveryBoxPaddingTop,
            AppSizes.deliveryBoxPaddingRight,
            AppSizes.deliveryBoxPaddingBottom,
          ),
          border: enabled,
          enabledBorder: enabled,
          focusedBorder: focused,
        ),
      ),
    );
  }
}
