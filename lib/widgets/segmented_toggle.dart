import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// Segmented control: Sign Up "User" | "Admin", admin Orders "Day" |
/// "Week" | "Month" (any number of equal segments, at least 2).
///
/// Full available width, [AppSizes.accountToggleHeight] (40) high, 1px
/// #E0E0E0 border, radius 8, 3px padding measured from the outer edge
/// (DecoratedBox + Padding, so the border doesn't add a pixel). The
/// selected segment is a #008C8C pill (radius 6) that slides between the
/// segments in [AppSizes.accountToggleDuration]; its label animates to
/// [AppTextStyles.toggleSelected].
class SegmentedToggle extends StatelessWidget {
  const SegmentedToggle({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  }) : assert(labels.length >= 2);

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  /// Pill position: -1 (first segment) … 1 (last).
  double get _pillX => -1 + 2 * selectedIndex / (labels.length - 1);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.accountToggleHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.toggleBorder,
            width: AppSizes.borderWidth,
          ),
          borderRadius: BorderRadius.circular(AppSizes.accountToggleRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.accountTogglePadding),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedAlign(
                  alignment: Alignment(_pillX, 0),
                  duration: AppSizes.accountToggleDuration,
                  curve: Curves.easeInOut,
                  child: FractionallySizedBox(
                    widthFactor: 1 / labels.length,
                    heightFactor: 1,
                    child: DecoratedBox(
                      key: const ValueKey('segmented-toggle-pill'),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(
                          AppSizes.accountToggleSegmentRadius,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(child: _segment(i)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segment(int index) {
    final selected = index == selectedIndex;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: selected ? null : () => onChanged(index),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppSizes.accountToggleDuration,
            style: selected
                ? AppTextStyles.toggleSelected
                : AppTextStyles.toggleUnselected,
            child: Text(labels[index], maxLines: 1),
          ),
        ),
      ),
    );
  }
}
