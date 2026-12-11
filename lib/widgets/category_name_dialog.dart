import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'custom_button.dart';
import 'custom_text_field.dart';

/// Figma "Adding New Category" (also Rename, prefilled): white, 300 wide,
/// radius 8, padding 24. Title (Poppins 400 12, centred) · 24 · field (48,
/// r6, #9AA0A6, hint "Category Name") · 24 · Save (full width, 40, r4,
/// teal, Poppins 500 12 white; no spinner: the write is never awaited).
///
/// [validator] checks the name (empty / duplicate) against the already
/// loaded list, BEFORE any write. [onSave] then STARTS the write without
/// awaiting the server and calls `close` (pops this dialog with `true`);
/// see `FirestoreWrites.fireAndReport`. The dialog never waits for
/// Firestore. Open with `Get.dialog<bool>(CategoryNameDialog(...))`. Owns
/// its text controller.
class CategoryNameDialog extends StatefulWidget {
  const CategoryNameDialog({
    super.key,
    required this.title,
    required this.validator,
    required this.onSave,
    this.initialName = '',
  });

  final String title;
  final String initialName;
  final FormFieldValidator<String> validator;
  final void Function(String name, VoidCallback close) onSave;

  @override
  State<CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<CategoryNameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);
  final _formKey = GlobalKey<FormState>();
  bool _closed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Validate → start the write (not awaited) → close. [_closed] guards
  /// against a double tap during the closing animation.
  void _save() {
    if (_closed || !_formKey.currentState!.validate()) return;
    widget.onSave(_controller.text.trim(), _close);
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      insetPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.categoryDialogRadius),
      ),
      child: SizedBox(
        width: AppSizes.categoryDialogWidth,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.categoryDialogPadding),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.title,
                  style: AppTextStyles.categoryDialogTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.categoryDialogGap),
                CustomTextField(
                  key: const ValueKey('category-name-field'),
                  hint: AppStrings.categoryNameHint,
                  controller: _controller,
                  validator: widget.validator,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _save(),
                  fieldHeight: AppSizes.categoryFieldHeight,
                  fieldRadius: AppSizes.categoryFieldRadius,
                ),
                const SizedBox(height: AppSizes.categoryDialogGap),
                CustomButton(
                  text: AppStrings.save,
                  onPressed: _save,
                  height: AppSizes.categoryDialogButtonHeight,
                  radius: AppSizes.categoryDialogButtonRadius,
                  textStyle: AppTextStyles.categoryDialogButton,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
