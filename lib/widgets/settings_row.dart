import 'package:flutter/material.dart';

import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';

/// Settings list row: 62 high (1px #E0E0E0 divider at its bottom when
/// [divider]), 20px icon 9 from the left, label (Poppins 500 12) at 49,
/// optional black chevron 16 on the right. Give either a PNG [icon] or a
/// Material [materialIcon] (Log Out has no PNG).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.materialIcon,
    this.chevron = false,
    this.divider = true,
  }) : assert(icon != null || materialIcon != null);

  final String label;
  final VoidCallback onTap;
  final String? icon;
  final IconData? materialIcon;
  final bool chevron;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.stRowHeight,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const SizedBox(width: AppSizes.stRowIconLeft),
                    if (icon != null)
                      AppIcon(icon!, AppSizes.stRowIconSize)
                    else
                      Icon(
                        materialIcon,
                        size: AppSizes.stRowIconSize,
                        color: AppColors.text,
                      ),
                    const SizedBox(
                      width:
                          AppSizes.stRowLabelLeft -
                          AppSizes.stRowIconLeft -
                          AppSizes.stRowIconSize,
                    ),
                    Expanded(
                      child: Text(
                        label,
                        style: AppTextStyles.settingsRow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (chevron)
                      const AppIcon(
                        AppAssets.iconForwardBlack,
                        AppSizes.stChevronSize,
                      ),
                  ],
                ),
              ),
              ColoredBox(
                color: divider ? AppColors.settingsDivider : AppColors.white,
                child: const SizedBox(
                  height: AppSizes.stDividerHeight,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
