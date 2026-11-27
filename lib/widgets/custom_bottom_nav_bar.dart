import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';

/// One bottom-nav entry. [icon] is a PNG path (AppAssets.icon*), tinted by
/// state, so any tab can be the active one. [activeColor] is this tab's tint
/// when selected (Figma: Home #F5B800, Cart / Profile #008C8C).
class BottomNavItem {
  const BottomNavItem({
    required this.icon,
    required this.label,
    this.activeColor = AppColors.navActive,
  });

  final String icon;
  final String label;
  final Color activeColor;
}

/// White bar, 70 high (+ home-indicator inset), top shadow.
/// Icon 24, label Poppins 10. Active = the item's [BottomNavItem.activeColor],
/// inactive #9AA0A6.
class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<BottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppSizes.shadowBlur,
            offset: Offset(0, -AppSizes.shadowOffsetY),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.bottomNavHeight,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    active: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final BottomNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? item.activeColor : AppColors.navInactive;
    return Semantics(
      selected: active,
      button: true,
      child: InkResponse(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(item.icon, AppSizes.bottomNavIconSize, color: color),
            const SizedBox(height: AppSizes.bottomNavIconToLabel),
            Text(
              item.label,
              style: AppTextStyles.navLabel.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
