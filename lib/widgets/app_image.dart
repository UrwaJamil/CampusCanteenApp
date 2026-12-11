import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';

/// Menu image (categories, products, cart lines, deals):
/// [imageBase64] (admin upload) → MemoryImage; else [imageAsset] (seeded
/// items) → Image.asset; else a grey box with a fastfood icon.
/// Base64 decoding is cached until the string changes; a broken base64
/// falls back to the placeholder.
class AppImage extends StatefulWidget {
  const AppImage({
    super.key,
    this.imageBase64,
    this.imageAsset,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.radius = 0,
  });

  final String? imageBase64;
  final String? imageAsset;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Corner radius of the placeholder box (images are drawn unclipped).
  final double radius;

  @override
  State<AppImage> createState() => _AppImageState();
}

class _AppImageState extends State<AppImage> {
  String? _decodedFrom;
  Uint8List? _bytes;

  Uint8List? get _decoded {
    final source = widget.imageBase64;
    if (source == null || source.isEmpty) return null;
    if (_decodedFrom != source) {
      _decodedFrom = source;
      try {
        _bytes = base64Decode(source);
      } catch (_) {
        _bytes = null;
      }
    }
    return _bytes;
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _decoded;
    if (bytes != null) {
      return Image.memory(
        bytes,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    final asset = widget.imageAsset;
    if (asset != null && asset.isNotEmpty) {
      return Image.asset(
        asset,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() => SizedBox(
    width: widget.width,
    height: widget.height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.imagePlaceholder,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final side = c.biggest.shortestSide;
          final size = side.isFinite
              ? side * AppSizes.imagePlaceholderIconFactor
              : AppSizes.imagePlaceholderIconMax;
          return Center(
            child: Icon(
              AppIcons.imagePlaceholder,
              size: size,
              color: AppColors.hint,
            ),
          );
        },
      ),
    ),
  );
}
