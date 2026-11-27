import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// Row (24 high): title on the left; optional "See All" + chevron on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.sectionHeaderHeight,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.sectionTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (actionText != null)
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionText!, style: AppTextStyles.seeAll),
                  const Icon(
                    AppIcons.chevronRight,
                    size: AppSizes.seeAllChevronSize,
                    color: AppColors.chevron,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
