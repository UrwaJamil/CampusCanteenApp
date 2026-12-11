import 'dart:typed_data';

import '../services/photo_service.dart';
import 'app_constants.dart';
import 'app_snackbars.dart';
import 'app_strings.dart';

/// Admin menu / deal photo: gallery (max 600 wide, JPEG 70) → base64.
/// Returns null when cancelled, failed or over 700 KB (snackbar shown).
class MenuPhotoPicker {
  MenuPhotoPicker._();

  static Future<String?> pick(PhotoService photos) async {
    Uint8List? bytes;
    try {
      bytes = await photos.pickFromGallery(
        maxWidth: AppConstants.menuPhotoMaxWidth,
        maxHeight: null,
        quality: AppConstants.menuPhotoQuality,
      );
    } catch (_) {
      AppSnackbars.error(AppStrings.photoPickFailed);
      return null;
    }
    if (bytes == null) return null;
    final encoded = PhotoService.encode(
      bytes,
      maxLength: AppConstants.menuPhotoMaxBase64Length,
    );
    if (encoded == null) {
      AppSnackbars.error(
        AppStrings.menuPhotoTooLargeMessage,
        title: AppStrings.photoTooLarge,
      );
    }
    return encoded;
  }
}
