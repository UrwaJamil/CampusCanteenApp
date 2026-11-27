import 'package:flutter/material.dart';

import 'app_icon.dart';

/// Round quantity button: a [size] circle filled with [color] and a white
/// PNG glyph (AppAssets.iconMinus / iconPlus, no tint) of [iconSize] centred.
/// Sheet pill: 24 circle, white 25%, glyph 14. Cart card: 20, teal, 10.
class QuantityButton extends StatelessWidget {
  const QuantityButton({
    super.key,
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.color,
    required this.semanticLabel,
    this.onTap,
  });

  final String icon;
  final double size;
  final double iconSize;
  final Color color;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: AppIcon(icon, iconSize),
        ),
      ),
    );
  }
}
