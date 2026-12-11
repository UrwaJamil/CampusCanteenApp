import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../utils/app_constants.dart';

/// Gallery picker (image_picker) + base64 helpers (profile photo, admin
/// menu photos). The picker is created inside the method, so building the
/// service never touches the platform (keeps widget tests plugin-free).
class PhotoService {
  /// Gallery image resized to fit [maxWidth] x [maxHeight] (null = no
  /// limit), JPEG [quality]; null if the user cancels. Defaults = the
  /// profile photo (300 x 300, quality 70).
  Future<Uint8List?> pickFromGallery({
    double? maxWidth = AppConstants.photoMaxSize,
    double? maxHeight = AppConstants.photoMaxSize,
    int quality = AppConstants.photoQuality,
  }) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: quality,
    );
    return file?.readAsBytes();
  }

  /// Base64 of [bytes], or null if it exceeds [maxLength] (default: the
  /// 500 KB profile photo limit).
  static String? encode(
    Uint8List bytes, {
    int maxLength = AppConstants.photoMaxBase64Length,
  }) {
    final encoded = base64Encode(bytes);
    return encoded.length > maxLength ? null : encoded;
  }

  /// Bytes of a stored photo, or null if empty / corrupt.
  static Uint8List? decode(String photoBase64) {
    if (photoBase64.isEmpty) return null;
    try {
      return base64Decode(photoBase64);
    } on FormatException {
      return null;
    }
  }
}
