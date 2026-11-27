import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../utils/app_constants.dart';

/// Gallery picker (image_picker) + base64 helpers for the profile photo.
/// The picker is created inside the method, so building the service never
/// touches the platform (keeps widget tests plugin-free).
class PhotoService {
  /// Gallery image resized to max 300 x 300, JPEG quality 70; null if the
  /// user cancels.
  Future<Uint8List?> pickFromGallery() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: AppConstants.photoMaxSize,
      maxHeight: AppConstants.photoMaxSize,
      imageQuality: AppConstants.photoQuality,
    );
    return file?.readAsBytes();
  }

  /// Base64 of [bytes], or null if it exceeds the 500 KB limit.
  static String? encode(Uint8List bytes) {
    final encoded = base64Encode(bytes);
    return encoded.length > AppConstants.photoMaxBase64Length ? null : encoded;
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
