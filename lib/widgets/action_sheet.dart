import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// One row of an [ActionSheet].
class SheetAction {
  const SheetAction({
    this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  /// Leading icon; null = text only (e.g. the category picker).
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  /// Red text + icon (Logout, Remove photo).
  final bool destructive;
}

/// Simple bottom sheet (white, top radius 16) with tappable rows. A row
/// closes the sheet first, then runs its action. Used for Profile settings
/// (Logout) and the Edit Profile photo options. Open with
/// `Get.bottomSheet(ActionSheet(...))`.
class ActionSheet extends StatelessWidget {
  const ActionSheet({super.key, required this.actions});

  final List<SheetAction> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.bottomPanelRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        // Scrolls when there are more rows than fit (category picker).
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSizes.sheetPaddingV,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final action in actions)
                  InkWell(
                    onTap: () {
                      Get.back();
                      action.onTap();
                    },
                    child: SizedBox(
                      height: AppSizes.sheetRowHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.homePaddingH,
                        ),
                        child: Row(
                          children: [
                            if (action.icon != null) ...[
                              Icon(
                                action.icon,
                                size: AppSizes.sheetIconSize,
                                color: action.destructive
                                    ? AppColors.error
                                    : AppColors.text,
                              ),
                              const SizedBox(width: AppSizes.homePaddingH),
                            ],
                            Expanded(
                              child: Text(
                                action.label,
                                style: action.destructive
                                    ? AppTextStyles.sheetActionDestructive
                                    : AppTextStyles.sheetAction,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
