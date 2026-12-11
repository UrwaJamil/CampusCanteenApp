import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// A field that looks like the Add New Menu text fields but opens a picker
/// ([onTap]): label above (Poppins 400 10 #9AA0A6, 6 inset, 6 gap), 48-high
/// box (r6, 1px #9AA0A6, red with [errorText]), [value] or the [hint]
/// (400 11 #9AA0A6), keyboard_arrow_down 22 #9AA0A6 on the right. The
/// error text shows below the box, like a TextFormField error.
class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.hint,
    required this.onTap,
    this.value,
    this.errorText,
    this.valueStyle = AppTextStyles.menuInput,
  });

  final String label;
  final String hint;
  final String? value;
  final String? errorText;

  /// Style of the chosen value (admin Order Status: Poppins 400 12 grey).
  final TextStyle valueStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AppSizes.menuLabelHeight,
          child: Padding(
            padding: const EdgeInsets.only(left: AppSizes.menuLabelInset),
            child: Text(label, style: AppTextStyles.menuLabel),
          ),
        ),
        const SizedBox(height: AppSizes.menuLabelGap),
        Semantics(
          button: true,
          label: label,
          value: hasValue ? value : hint,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: AppSizes.menuFieldHeight,
              padding: const EdgeInsets.only(
                left: AppSizes.fieldPaddingH,
                right: AppSizes.fieldPaddingH,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.menuFieldRadius),
                border: Border.all(
                  color: errorText != null
                      ? AppColors.error
                      : AppColors.fieldBorder,
                  width: AppSizes.borderWidth,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      hasValue ? value! : hint,
                      style: hasValue ? valueStyle : AppTextStyles.menuHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    AppIcons.dropdown,
                    size: AppSizes.menuDropdownIconSize,
                    color: AppColors.hint,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSizes.fieldPaddingH,
              top: AppSizes.selectErrorTop,
            ),
            child: Text(errorText!, style: AppTextStyles.fieldError),
          ),
      ],
    );
  }
}
