import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'app_image.dart';

/// Admin "Upload Photo" box: full width, [height] high (Add New Menu 160,
/// Create a Deal 92), radius 4.
///
/// - Empty: dashed 1px #9AA0A6 border (dash 4, gap 3), centred image icon
///   18 #9AA0A6 · 6 · "Upload Photo" (Poppins 400 10 #9AA0A6).
/// - With an image ([imageBase64], else [imageAsset]): the image fills the
///   box (cover, radius 4) with a small white "Change" chip bottom-right.
///
/// The whole box is one tap target ([onTap] → gallery).
class MenuPhotoBox extends StatelessWidget {
  const MenuPhotoBox({
    super.key,
    required this.onTap,
    this.imageBase64,
    this.imageAsset,
    this.height = AppSizes.menuPhotoHeight,
  });

  /// 160 on Add New Menu, 92 on Create a Deal.
  final double height;

  final VoidCallback onTap;
  final String? imageBase64;
  final String? imageAsset;

  bool get _hasImage => imageBase64 != null || imageAsset != null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: _hasImage ? AppStrings.change : AppStrings.uploadPhoto,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: _hasImage ? _image() : _empty(),
        ),
      ),
    );
  }

  Widget _empty() => CustomPaint(
    painter: const _DashedBorderPainter(),
    child: const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.uploadPhoto,
            size: AppSizes.menuPhotoIconSize,
            color: AppColors.hint,
          ),
          SizedBox(height: AppSizes.menuPhotoIconToText),
          Text(AppStrings.uploadPhoto, style: AppTextStyles.photoLabel),
        ],
      ),
    ),
  );

  Widget _image() => Stack(
    fit: StackFit.expand,
    children: [
      AppImage(
        imageBase64: imageBase64,
        imageAsset: imageAsset,
        width: double.infinity,
        height: height,
        radius: AppSizes.menuPhotoRadius,
        fit: BoxFit.cover,
      ),
      Positioned(
        right: AppSizes.changeChipInset,
        bottom: AppSizes.changeChipInset,
        child: Container(
          key: const ValueKey('menu-photo-change'),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.changeChipPaddingH,
            vertical: AppSizes.changeChipPaddingV,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.changeChipRadius),
          ),
          child: const Text(AppStrings.change, style: AppTextStyles.changeChip),
        ),
      ),
    ],
  );
}

/// 1px #9AA0A6 dashed rounded rectangle (dash 4, gap 3, radius 4), drawn
/// inside the bounds.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const half = AppSizes.borderWidth / 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(half, half, size.width - 2 * half, size.height - 2 * half),
      const Radius.circular(AppSizes.menuPhotoRadius),
    );
    final paint = Paint()
      ..color = AppColors.fieldBorder
      ..strokeWidth = AppSizes.borderWidth
      ..style = PaintingStyle.stroke;
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = distance + AppSizes.menuPhotoDash;
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + AppSizes.menuPhotoDashGap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}
