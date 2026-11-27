import 'package:flutter/material.dart';

import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';

/// Search box: 40 high, 1px #008C8C border, radius 4, white.
/// Prefix: search.png (20 x 20, includes the teal circle), 10px from the left.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  OutlineInputBorder get _border => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSizes.searchRadius),
    borderSide: const BorderSide(
      color: AppColors.primary,
      width: AppSizes.borderWidth,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.searchHeight,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        expands: true,
        maxLines: null,
        textAlignVertical: TextAlignVertical.center,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.searchInput,
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.searchHint,
          filled: true,
          fillColor: AppColors.white,
          isDense: true,
          contentPadding: const EdgeInsets.only(
            right: AppSizes.searchPrefixLeft,
          ),
          border: _border,
          enabledBorder: _border,
          focusedBorder: _border,
          prefixIconConstraints: const BoxConstraints(),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(
              left: AppSizes.searchPrefixLeft,
              right: AppSizes.searchPrefixToHint,
            ),
            // search.png already includes the teal circle: no tint.
            child: const AppIcon(AppAssets.iconSearch, AppSizes.searchIconSize),
          ),
        ),
      ),
    );
  }
}
