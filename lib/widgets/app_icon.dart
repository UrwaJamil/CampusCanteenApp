import 'package:flutter/material.dart';

/// A PNG icon from assets/icons/ (AppAssets.icon*), [size] x [size],
/// BoxFit.contain, high filter quality. [color] tints every opaque pixel
/// (BlendMode.srcIn) and is applied only when given; leave it null for
/// multi-colour icons (bell with dot, search circle, plus).
class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, this.size, {super.key, this.color});

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
    );
  }
}
