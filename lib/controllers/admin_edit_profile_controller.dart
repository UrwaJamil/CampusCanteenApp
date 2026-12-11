import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/photo_service.dart';
import '../services/profile_service.dart';
import '../utils/app_snackbars.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_writes.dart';

/// Admin Edit Profile (Figma "Edit Profile" with Business Name): the
/// admin's own users/{uid}. Business Name (required), Email (optional,
/// format checked), Phone (the login ID: read-only), Address (multi-line)
/// and the store photo. Users keep their own `EditProfileController`.
///
/// The photo picked with the camera badge is shown at once and saved with
/// the fields on "Update" (one write, never awaited: the admin write
/// pattern).
class AdminEditProfileController extends GetxController {
  AdminEditProfileController(this._auth, this._profile, this._photos);

  final AuthService _auth;
  final ProfileService _profile;
  final PhotoService _photos;

  final formKey = GlobalKey<FormState>();
  final businessNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController(); // read-only
  final addressController = TextEditingController();

  /// '' → the default store photo (zaraStore.png) is shown.
  final photoBase64 = ''.obs;

  /// True only while the write is being STARTED (never while waiting for
  /// the server).
  final isSaving = false.obs;

  /// Set once Update closed the screen (a double tap must not write twice).
  bool _closed = false;

  @override
  void onInit() {
    super.onInit();
    prefill();
  }

  /// Fills every field from the current user doc (first snapshot).
  Future<void> prefill() async {
    final uid = _auth.currentUid;
    if (uid == null) return;
    try {
      final user = await _profile.watchUser(uid).first;
      if (user != null) fillFrom(user);
    } catch (_) {
      // Fields stay empty; the admin can still type.
    }
  }

  @visibleForTesting
  void fillFrom(UserModel user) {
    businessNameController.text = user.businessName;
    emailController.text = user.email;
    phoneController.text = user.phone;
    addressController.text = user.address;
    photoBase64.value = user.photoBase64;
  }

  void goBack() => Get.back();

  /// Camera badge → gallery (max 300 x 300, JPEG 70, max 500 KB encoded,
  /// like the user photo) → shown at once, saved on Update. Too large →
  /// red snackbar, nothing changes.
  Future<void> pickPhoto() async {
    final Uint8List? bytes;
    try {
      bytes = await _photos.pickFromGallery();
    } on PlatformException {
      AppSnackbars.error(AppStrings.photoPickFailed);
      return;
    }
    if (bytes == null) return; // cancelled
    final encoded = PhotoService.encode(bytes);
    if (encoded == null) {
      AppSnackbars.error(
        AppStrings.photoTooLargeMessage,
        title: AppStrings.photoTooLarge,
      );
      return;
    }
    photoBase64.value = encoded;
  }

  /// Validates locally → STARTS the update (businessName, email, address,
  /// photo; never the phone) → back → "Profile updated". A server
  /// rejection arrives later as a red snackbar (`fireAndReport`).
  void save() {
    if (_closed) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    final uid = _auth.currentUid;
    if (uid == null) {
      Get.offAllNamed(AppRoutes.signIn);
      return;
    }
    _closed = true;
    isSaving.value = true;
    final write = _profile.updateAdminProfile(
      uid,
      businessName: businessNameController.text.trim(),
      email: emailController.text.trim(),
      address: addressController.text.trim(),
      photoBase64: photoBase64.value,
    );
    isSaving.value = false;
    FirestoreWrites.fireAndReport(
      write,
      close: Get.back,
      successTitle: AppStrings.profileUpdated,
      successMessage: AppStrings.profileUpdatedMessage,
    );
  }

  @override
  void onClose() {
    businessNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
