import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/photo_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_sizes.dart';

/// The user's photo (base64 from users/{uid}.photoBase64, shown with
/// MemoryImage) in a [size] circle; empty / invalid → [fallbackAsset]
/// (cover) if given, else a grey circle with a person icon. [ring]: a
/// [ringWidth] [ringColor] ring + 3px white gap, included in [size]
/// (Profile 92 / Edit Profile 95: 1.5 teal; admin store photo 96 / 94:
/// 2 #F5B800). Home header: 46, no ring.
///
/// Decoding is cached until [photoBase64] changes.
class UserAvatar extends StatefulWidget {
  const UserAvatar({
    super.key,
    required this.photoBase64,
    required this.size,
    this.ring = false,
    this.ringColor = AppColors.primary,
    this.ringWidth = AppSizes.avatarRingWidth,
    this.fallbackAsset,
  });

  final String photoBase64;
  final double size;
  final bool ring;
  final Color ringColor;
  final double ringWidth;

  /// Image shown (BoxFit.cover) while there is no photo: the admin's
  /// default store photo (zaraStore.png). Never stored.
  final String? fallbackAsset;

  @override
  State<UserAvatar> createState() => _UserAvatarState();
}

class _UserAvatarState extends State<UserAvatar> {
  Uint8List? _bytes;
  String? _decodedFrom;

  Uint8List? get _photo {
    if (_decodedFrom != widget.photoBase64) {
      _decodedFrom = widget.photoBase64;
      _bytes = PhotoService.decode(widget.photoBase64);
    }
    return _bytes;
  }

  @override
  Widget build(BuildContext context) {
    final inset = widget.ring ? widget.ringWidth + AppSizes.avatarRingGap : 0.0;
    final inner = widget.size - inset * 2;
    final bytes = _photo;
    final fallback = widget.fallbackAsset;

    final Widget circle = bytes != null
        ? CircleAvatar(
            radius: inner / 2,
            backgroundColor: AppColors.avatarBackground,
            backgroundImage: MemoryImage(bytes),
          )
        : fallback != null
        ? CircleAvatar(
            key: const ValueKey('avatar-fallback-asset'),
            radius: inner / 2,
            backgroundColor: AppColors.avatarBackground,
            backgroundImage: AssetImage(fallback),
          )
        : CircleAvatar(
            radius: inner / 2,
            backgroundColor: AppColors.avatarBackground,
            child: Icon(
              AppIcons.avatarFallback,
              size: inner * AppSizes.avatarIconRatio,
              color: AppColors.hint,
            ),
          );

    if (!widget.ring) {
      return SizedBox(width: widget.size, height: widget.size, child: circle);
    }
    // DecoratedBox + Padding: the ring never adds to the size.
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: widget.ringColor, width: widget.ringWidth),
        ),
        child: Padding(padding: EdgeInsets.all(inset), child: circle),
      ),
    );
  }
}
