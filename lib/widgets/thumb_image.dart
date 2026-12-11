import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'app_image.dart';

/// Image spot of the admin Running Orders / Notification / Review frames:
/// the image (base64 → asset, through [AppImage], cover) clipped to
/// [radius] or a circle; with no image, the Figma grey #98A8B8 box.
class ThumbImage extends StatelessWidget {
  const ThumbImage({
    super.key,
    required this.size,
    this.imageBase64,
    this.imageAsset,
    this.radius = 0,
    this.circle = false,
  });

  final double size;
  final String? imageBase64;
  final String? imageAsset;
  final double radius;
  final bool circle;

  bool get hasImage =>
      (imageBase64?.isNotEmpty ?? false) || (imageAsset?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    if (!hasImage) {
      return Container(
        key: const ValueKey('thumb-placeholder'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.figmaPlaceholder,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(radius),
        ),
      );
    }
    final image = AppImage(
      imageBase64: imageBase64,
      imageAsset: imageAsset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      radius: radius,
    );
    return circle
        ? ClipOval(child: image)
        : ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}
