import 'package:flutter/material.dart';

/// Material icons for the icons that have NO exported PNG yet.
/// Exported icons live in assets/icons/ (see AppAssets.icon*) and are
/// rendered with the AppIcon widget. When a PNG is added for one of these,
/// move it to AppAssets and delete it here.
class AppIcons {
  AppIcons._();

  // Auth: password field toggle
  static const IconData passwordHidden = Icons.visibility_off_outlined;
  static const IconData passwordVisible = Icons.visibility_outlined;

  // Home: "See All" chevron
  static const IconData chevronRight = Icons.chevron_right;

  // Categories: back button
  static const IconData back = Icons.arrow_back_ios_new;

  // Home header avatar until assets/images/user_avatar.png exists
  static const IconData avatarFallback = Icons.person;

  // Add Card: close button
  static const IconData close = Icons.close;

  // Payment Methods: selected option
  static const IconData checkCircle = Icons.check_circle;

  // Edit Profile: camera badge on the avatar (no PNG exported)
  static const IconData camera = Icons.camera_alt;

  // Track Order map (no PNGs exported)
  static const IconData mapPin = Icons.location_on;
  static const IconData myLocation = Icons.my_location;

  // Action sheets (Profile settings, Edit Profile photo)
  static const IconData logout = Icons.logout;
  static const IconData gallery = Icons.photo_library_outlined;
  static const IconData removePhoto = Icons.delete_outline;
}
