import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'custom_button.dart';

/// Fixed bottom panel with one teal button: full width, #F3F3F3, top
/// radius 16. Default 118 high with the button (48 high, radius 4,
/// "Continue" style, 16 from the sides) 20 below the panel top = Figma top
/// 714. Height is measured from the physical screen bottom (home indicator
/// included).
///
/// - [height] / [buttonTop]: screens whose Figma differs pass their own
///   (Add Delivery Address 119 / 20, Order Summary 150 / 51).
/// - [header]: optional widget above the button at [headerTop] (Order
///   Summary's Total row).
///
/// Put it in `Scaffold.bottomNavigationBar`: the keyboard then covers it
/// instead of pushing it up, so the body keeps the most room to scroll.
class BottomActionPanel extends StatelessWidget {
  const BottomActionPanel({
    super.key,
    required this.text,
    required this.onPressed,
    this.height = AppSizes.actionPanelHeight,
    this.buttonTop = AppSizes.actionPanelButtonTop,
    this.header,
    this.headerTop = 0,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final double height;
  final double buttonTop;
  final Widget? header;
  final double headerTop;

  /// Spinner in the button, taps ignored (e.g. Pay & Confirm saving).
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.bottomPanel,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.bottomPanelRadius),
        ),
      ),
      child: Stack(
        children: [
          if (header != null)
            Positioned(
              top: headerTop,
              left: AppSizes.bottomPanelPaddingH,
              right: AppSizes.bottomPanelPaddingH,
              child: header!,
            ),
          Positioned(
            top: buttonTop,
            left: AppSizes.bottomPanelPaddingH,
            right: AppSizes.bottomPanelPaddingH,
            child: CustomButton(
              text: text,
              onPressed: onPressed,
              isLoading: isLoading,
              height: AppSizes.continueButtonHeight,
              radius: AppSizes.continueButtonRadius,
              textStyle: AppTextStyles.continueButton,
            ),
          ),
        ],
      ),
    );
  }
}
