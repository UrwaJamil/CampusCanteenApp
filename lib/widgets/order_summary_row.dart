import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_text_styles.dart';

/// Order Summary line: 46 high, white, 1px #E5E5E5, radius 4.
/// [label] (Poppins 400 14) 12 from the left, [amount] (Poppins 600 11,
/// #9AA0A6) 10 from the right, both vertically centred.
class OrderSummaryRow extends StatelessWidget {
  const OrderSummaryRow({super.key, required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    // DecoratedBox (not Container) so the border doesn't add 1px to the
    // padding: 12 / 10 are measured from the row's outer edge, like Figma.
    return SizedBox(
      height: AppSizes.osRowHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.osRowRadius),
          border: Border.all(
            color: AppColors.orderRowBorder,
            width: AppSizes.borderWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppSizes.osRowPaddingLeft,
            right: AppSizes.osRowPaddingRight,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.orderItemName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSizes.osRowLabelToAmount),
              Text(amount, style: AppTextStyles.orderItemAmount, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}
