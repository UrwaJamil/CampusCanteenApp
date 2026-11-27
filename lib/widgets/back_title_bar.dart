import 'package:flutter/material.dart';

import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';
import 'back_square_button.dart';

/// Screen top bar: [BackSquareButton] ([buttonSize]) on the left and the
/// [title], vertically centred with it. Height = [buttonSize].
///
/// - [centerTitle] true (default): title centred in the bar (Categories,
///   Category Products, Cart, Order Summary). Wrap the bar in symmetric
///   horizontal padding so the title is centred on the screen.
/// - [centerTitle] false: title left-aligned [titleGap] after the button
///   (Add Delivery Address).
class BackTitleBar extends StatelessWidget {
  const BackTitleBar({
    super.key,
    required this.title,
    required this.onBack,
    this.buttonSize = AppSizes.backButtonSize,
    this.centerTitle = true,
    this.titleStyle = AppTextStyles.sectionTitle,
    this.titleGap = AppSizes.adTitleGap,
  });

  final String title;
  final VoidCallback onBack;
  final double buttonSize;
  final bool centerTitle;
  final TextStyle titleStyle;
  final double titleGap;

  @override
  Widget build(BuildContext context) {
    final button = BackSquareButton(onTap: onBack, size: buttonSize);
    final text = Text(
      title,
      style: titleStyle,
      textAlign: centerTitle ? TextAlign.center : TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return SizedBox(
      height: buttonSize,
      child: centerTitle
          ? Stack(
              alignment: Alignment.center,
              children: [
                Align(alignment: Alignment.centerLeft, child: button),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: buttonSize + AppSizes.topBarTitleMinGap,
                  ),
                  child: text,
                ),
              ],
            )
          : Row(
              children: [
                button,
                SizedBox(width: titleGap),
                Expanded(child: text),
              ],
            ),
    );
  }
}
