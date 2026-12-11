import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';

/// Shared text field (Sign In, Sign Up, Add Card).
///
/// - Optional [label] sits ABOVE the field, never overlapping it: a
///   [labelHeight] box, [labelInset] from the field's left edge, then
///   [labelGap] to the field. Defaults = the auth screens (box 18, inset 9,
///   gap 5, `fieldLabel`). Add Card passes box 12, inset 8, gap 6,
///   `cardFieldLabel` (line height 1.0). Half-width fields without a label
///   (City/State, Zip Code/Country) pass no label.
/// - Field: exactly 48 high, radius 8, 1px #9AA0A6 border (focused
///   #008C8C, error red), white fill, 14px horizontal content padding, text
///   and hint vertically centred.
/// - [isPassword] adds an eye-slash toggle on the right; [hideText]
///   obscures without it (CVV).
/// - [width] defaults to the full available (padded) width. For half fields
///   put two fields in a Row, each wrapped in Expanded, separated by the
///   screen's gap ([AppSizes.halfFieldGap], [AppSizes.acHalfGap]).
class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.isPassword = false,
    this.width,
    this.onFieldSubmitted,
    this.focusNode,
    this.obscureText,
    this.onToggleObscure,
    this.inputFormatters,
    this.hideText = false,
    this.labelStyle = AppTextStyles.fieldLabel,
    this.labelHeight = AppSizes.fieldLabelHeight,
    this.labelInset = AppSizes.fieldLabelInset,
    this.labelGap = AppSizes.labelToFieldGap,
    this.readOnly = false,
    this.fieldHeight = AppSizes.fieldHeight,
    this.fieldRadius = AppSizes.fieldRadius,
    this.borderColor = AppColors.fieldBorder,
    this.eyeAsset,
    this.eyeSize = AppSizes.passwordIconSize,
    this.hintStyle = AppTextStyles.fieldHint,
    this.inputStyle = AppTextStyles.fieldInput,
    this.maxLines = 1,
  });

  /// Hint / typed text styles (Add New Menu: 11px `menuHint` / `menuInput`).
  final TextStyle hintStyle;
  final TextStyle inputStyle;

  /// > 1: a fixed-height multi-line box ([fieldHeight] tall, [maxLines]
  /// lines, text from the top), e.g. the admin Edit Profile Address (82).
  final int maxLines;

  /// Field box (defaults: 48 high, radius 8, #9AA0A6 border). Password
  /// Manager: 44 / 6 / #E0E0E0. The text stays vertically centred.
  final double fieldHeight;
  final double fieldRadius;
  final Color borderColor;

  /// Password toggle as a PNG (e.g. viewpassword.png, shown while hidden)
  /// instead of the Material eye-slash; [eyeSize] px, 14 from the right.
  final String? eyeAsset;
  final double eyeSize;

  /// Shown greyed, not focusable or editable (Edit Profile phone number,
  /// which is the login ID). Border stays #9AA0A6.
  final bool readOnly;

  /// Label text style, box height, left inset and gap to the field.
  final TextStyle labelStyle;
  final double labelHeight;
  final double labelInset;
  final double labelGap;

  /// e.g. CardNumberInputFormatter, ExpiryDateInputFormatter.
  final List<TextInputFormatter>? inputFormatters;

  /// Obscure the text WITHOUT the eye toggle (CVV). [isPassword] adds the
  /// toggle.
  final bool hideText;

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool isPassword;
  final double? width;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;

  /// Optional external obscure state for password fields (e.g. an RxBool
  /// in a controller, wrapped in Obx). If null the field manages it itself.
  final bool? obscureText;

  /// Called when the eye icon is tapped while [obscureText] is controlled.
  final VoidCallback? onToggleObscure;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _localObscure = widget.isPassword;

  bool get _obscure =>
      widget.isPassword && (widget.obscureText ?? _localObscure);

  void _toggleObscure() {
    if (widget.obscureText != null) {
      widget.onToggleObscure?.call();
    } else {
      setState(() => _localObscure = !_localObscure);
    }
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(widget.fieldRadius),
    borderSide: BorderSide(color: color, width: AppSizes.borderWidth),
    // Material 3 adds gapPadding (default 4) to the content's left inset
    // (room for a floating label, which we never use). 0 keeps the text
    // exactly AppSizes.fieldPaddingH (14) from the border.
    gapPadding: 0,
  );

  /// Tallest text line box (font size x line height) of input and hint:
  /// 18 for the default 12px styles, 16.5 for the 11px menu styles (text
  /// layout rounds it up to whole pixels, hence the ceil below).
  double get _lineBox {
    double box(TextStyle s) =>
        (s.fontSize ?? AppSizes.fontInput) * (s.height ?? AppSizes.lineHeight);
    final input = box(widget.inputStyle);
    final hint = box(widget.hintStyle);
    return input > hint ? input : hint;
  }

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      validator: widget.validator,
      keyboardType: widget.isPassword
          ? TextInputType.visiblePassword
          : widget.keyboardType,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      inputFormatters: widget.inputFormatters,
      obscureText: _obscure || widget.hideText,
      minLines: widget.maxLines > 1 ? widget.maxLines : null,
      maxLines: widget.maxLines,
      enabled: !widget.readOnly,
      enableSuggestions: !(widget.isPassword || widget.hideText),
      autocorrect: !(widget.isPassword || widget.hideText),
      // Read-only (phone): the field's own input style, greyed.
      style: widget.readOnly
          ? widget.inputStyle.copyWith(color: AppTextStyles.readOnlyInput.color)
          : widget.inputStyle,
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: widget.hintStyle,
        errorStyle: AppTextStyles.fieldError,
        filled: true,
        fillColor: AppColors.white,
        isDense: true,
        // 18px text line box centred in the field (48 → 15, 44 → 13).
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.fieldPaddingH,
          vertical:
              (widget.fieldHeight - widget.maxLines * _lineBox.ceilToDouble()) /
              2,
        ),
        border: _border(widget.borderColor),
        enabledBorder: _border(widget.borderColor),
        focusedBorder: _border(AppColors.primary),
        disabledBorder: _border(widget.borderColor),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error),
        suffixIcon: widget.isPassword ? _eyeToggle() : null,
        suffixIconConstraints: BoxConstraints(minHeight: widget.fieldHeight),
      ),
    );

    return SizedBox(
      width: widget.width ?? double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            SizedBox(
              height: widget.labelHeight,
              child: Padding(
                padding: EdgeInsets.only(left: widget.labelInset),
                child: Text(
                  widget.label!,
                  style: widget.labelStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            SizedBox(height: widget.labelGap),
          ],
          field,
        ],
      ),
    );
  }

  /// Eye toggle, 14px from the field's right edge: Material eye-slash 20
  /// (#9AA0A6), or [CustomTextField.eyeAsset] (PNG, no tint) while hidden.
  /// Once the text is shown, the Material open eye is used (no PNG for it).
  Widget _eyeToggle() => GestureDetector(
    onTap: _toggleObscure,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.only(
        left: AppSizes.passwordIconLeftInset,
        right: AppSizes.passwordIconRightInset,
      ),
      child: _obscure && widget.eyeAsset != null
          // Center: the suffix slot is as tall as the field.
          ? Center(
              widthFactor: 1,
              child: AppIcon(widget.eyeAsset!, widget.eyeSize),
            )
          : Icon(
              _obscure ? AppIcons.passwordHidden : AppIcons.passwordVisible,
              size: widget.eyeSize,
              color: AppColors.hint,
            ),
    ),
  );
}
