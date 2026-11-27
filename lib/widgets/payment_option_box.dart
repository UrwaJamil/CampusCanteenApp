import 'package:flutter/material.dart';

import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';

/// Payment Methods container: white, radius 8, 1px #F0F0F0 border (teal
/// when [selected]), soft shadow (black 5%, blur 8, offset 0,2). Used for
/// the card row and the "More Payment Options" group. DecoratedBox, so the
/// border never shifts the content.
class PaymentOptionBox extends StatelessWidget {
  const PaymentOptionBox({
    super.key,
    required this.child,
    this.selected = false,
  });

  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.pmBoxRadius),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.paymentBorder,
          width: AppSizes.borderWidth,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.paymentShadow,
            blurRadius: AppSizes.pmShadowBlur,
            offset: Offset(0, AppSizes.pmShadowOffsetY),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.pmBoxRadius),
        child: child,
      ),
    );
  }
}

/// One tappable payment row: PNG icon (20, no tint) at [iconLeft], label
/// at [labelLeft] (teal when [selected]), optional [trailing] widget, and a
/// 18px teal check_circle 12 from the right when [selected].
/// Card row: height 50, icon 13, label 48. Group rows: 47, 12, 37.
class PaymentOptionRow extends StatelessWidget {
  const PaymentOptionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.height,
    required this.iconLeft,
    required this.labelLeft,
    required this.onTap,
    this.selected = false,
    this.selectedTextTeal = true,
    this.trailing,
    this.chevron = false,
  });

  /// Settings mode: yellowforward.png 16 x 16, 14 from the right (the
  /// check icon, when selected, sits 8 before it).
  final bool chevron;

  final String icon;
  final String label;
  final double height;
  final double iconLeft;
  final double labelLeft;
  final VoidCallback onTap;
  final bool selected;

  /// Group rows show selection with teal text; the card row uses its
  /// border instead.
  final bool selectedTextTeal;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final teal = selected && selectedTextTeal;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              SizedBox(width: iconLeft),
              AppIcon(icon, AppSizes.pmIconSize),
              SizedBox(width: labelLeft - iconLeft - AppSizes.pmIconSize),
              Expanded(
                child: Text(
                  label,
                  style: teal
                      ? AppTextStyles.paymentOptionSelected
                      : AppTextStyles.paymentOption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                trailing!,
                SizedBox(
                  width: (selected || chevron)
                      ? AppSizes.pmChangeToCheck
                      : AppSizes.pmCheckRight,
                ),
              ],
              if (selected) ...[
                const Icon(
                  AppIcons.checkCircle,
                  size: AppSizes.pmCheckSize,
                  color: AppColors.primary,
                ),
                SizedBox(
                  width: chevron
                      ? AppSizes.pmChangeToCheck
                      : AppSizes.pmCheckRight,
                ),
              ],
              if (chevron) ...[
                const AppIcon(
                  AppAssets.iconForwardYellow,
                  AppSizes.pmChevronSize,
                ),
                const SizedBox(width: AppSizes.pmChevronRight),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
