import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'custom_text_field.dart';

/// CustomTextField with the Add New Menu / Create a Deal look: label 400 10
/// #9AA0A6 (box 15, inset 6, gap 6), field 48 r6 #9AA0A6 (focus teal),
/// hint / text 400 11. [digitsOnly]: number keyboard + digits filter.
class MenuTextField extends StatelessWidget {
  const MenuTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.digitsOnly = false,
    this.last = false,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final bool digitsOnly;

  /// Done instead of Next on the keyboard.
  final bool last;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: label,
      hint: hint,
      controller: controller,
      validator: validator,
      keyboardType: digitsOnly ? TextInputType.number : TextInputType.text,
      inputFormatters: digitsOnly
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      labelStyle: AppTextStyles.menuLabel,
      labelHeight: AppSizes.menuLabelHeight,
      labelInset: AppSizes.menuLabelInset,
      labelGap: AppSizes.menuLabelGap,
      fieldHeight: AppSizes.menuFieldHeight,
      fieldRadius: AppSizes.menuFieldRadius,
      hintStyle: AppTextStyles.menuHint,
      inputStyle: AppTextStyles.menuInput,
    );
  }
}
