import 'package:flutter/material.dart';

import '../models/address_model.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'app_icon.dart';

/// Address list card: #EBEBEB, radius 8, padding 16, min height 100.
/// Type ("HOME", Poppins 500 10) · 10 · address (Poppins 400 10 / 1.5,
/// #6B6B6B, max 3 lines, text ends 60 from the card's right edge).
/// Top-right, 14 from top and right: blueedit.png 16 · 10 · bin.png 16.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
  });

  final AddressModel address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.adrCardMinHeight),
      decoration: BoxDecoration(
        color: AppColors.addressCard,
        borderRadius: BorderRadius.circular(AppSizes.adrCardRadius),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.adrCardPadding,
              AppSizes.adrCardPadding,
              AppSizes.adrTextRight,
              AppSizes.adrCardPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  address.type,
                  style: AppTextStyles.addressType,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.adrTypeToText),
                Text(
                  address.displayText,
                  style: AppTextStyles.addressText,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Positioned(
            top: AppSizes.adrActionInset,
            right: AppSizes.adrActionInset,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Action(
                  icon: AppAssets.iconEditBlue,
                  label: AppStrings.editAddressAction,
                  onTap: onEdit,
                ),
                const SizedBox(width: AppSizes.adrActionGap),
                _Action(
                  icon: AppAssets.iconBin,
                  label: AppStrings.deleteAddressAction,
                  onTap: onDelete,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AppIcon(icon, AppSizes.adrActionSize),
      ),
    );
  }
}
