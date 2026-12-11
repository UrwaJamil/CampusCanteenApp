import 'package:flutter/material.dart';

import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'custom_button.dart';

/// Fixed white bottom bar of the admin forms (Add New Menu, Create a Deal):
/// one teal button (sides 16, 46, r4, Poppins 500 14 white) at Figma top
/// 714. With [deleteText] (edit mode) a red text button (Poppins 500 14
/// #F04C3B, 40-high row, 4 below) is added and the bar grows upwards.
/// Use as `Scaffold.bottomNavigationBar` (the keyboard covers it).
class FormButtonBar extends StatelessWidget {
  const FormButtonBar({
    super.key,
    required this.text,
    required this.onPressed,
    this.deleteText,
    this.onDelete,
    this.isLoading = false,
    this.buttonKey,
    this.deleteKey,
  });

  final String text;
  final VoidCallback onPressed;
  final String? deleteText;
  final VoidCallback? onDelete;
  final bool isLoading;
  final Key? buttonKey;
  final Key? deleteKey;

  @override
  Widget build(BuildContext context) {
    final hasDelete = deleteText != null;
    final extra = hasDelete
        ? AppSizes.menuButtonToDelete + AppSizes.menuDeleteRowHeight
        : 0.0;
    return SizedBox(
      height: AppSizes.menuButtonBarHeight + extra,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.menuButtonPaddingH,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomButton(
              key: buttonKey,
              text: text,
              onPressed: onPressed,
              isLoading: isLoading,
              height: AppSizes.stButtonHeight,
              radius: AppSizes.stButtonRadius,
              textStyle: AppTextStyles.stButton,
            ),
            if (hasDelete) ...[
              const SizedBox(height: AppSizes.menuButtonToDelete),
              SizedBox(
                height: AppSizes.menuDeleteRowHeight,
                child: TextButton(
                  key: deleteKey,
                  onPressed: onDelete,
                  child: Text(deleteText!, style: AppTextStyles.deleteItem),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
