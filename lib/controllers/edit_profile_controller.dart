import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/photo_service.dart';
import '../services/profile_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/app_strings.dart';
import '../widgets/action_sheet.dart';

/// Edit Profile: fields prefilled from users/{uid}; the phone number is the
/// login ID and is never edited. Profile photo is saved immediately (base64
/// in the user doc); the text fields are saved with [saveProfile].
///
/// Note: the spec's `update()` is named [saveProfile] because GetxController
/// already has an `update()` method (GetBuilder refresh).
class EditProfileController extends GetxController {
  EditProfileController(this._auth, this._profile, this._photos);

  final AuthService _auth;
  final ProfileService _profile;
  final PhotoService _photos;

  final formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController(); // read-only
  final addressLineController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final countryController = TextEditingController();

  final isSaving = false.obs;
  final isPhotoSaving = false.obs;
  final photoBase64 = ''.obs;

  bool get hasPhoto => photoBase64.value.isNotEmpty;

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
      // Fields stay empty; the user can still type.
    }
  }

  @visibleForTesting
  void fillFrom(UserModel user) {
    fullNameController.text = user.fullName;
    emailController.text = user.email;
    phoneController.text = user.phone;
    addressLineController.text = user.addressLine;
    cityController.text = user.city;
    stateController.text = user.state;
    zipCodeController.text = user.zipCode;
    countryController.text = user.country;
    photoBase64.value = user.photoBase64;
  }

  void goBack() => Get.back();

  // ───────── Photo ─────────

  /// Bottom sheet: "Choose from gallery" (+ "Remove photo" if one exists).
  void pickPhoto() {
    if (isPhotoSaving.value) return;
    Get.bottomSheet(
      ActionSheet(
        actions: [
          SheetAction(
            icon: AppIcons.gallery,
            label: AppStrings.chooseFromGallery,
            onTap: choosePhotoFromGallery,
          ),
          if (hasPhoto)
            SheetAction(
              icon: AppIcons.removePhoto,
              label: AppStrings.removePhoto,
              onTap: removePhoto,
              destructive: true,
            ),
        ],
      ),
    );
  }

  /// Gallery (max 300 x 300, quality 70) → base64 → users/{uid}.photoBase64.
  /// Over 500 KB encoded → snackbar, nothing saved.
  Future<void> choosePhotoFromGallery() async {
    final Uint8List? bytes;
    try {
      bytes = await _photos.pickFromGallery();
    } on PlatformException {
      _error(AppStrings.photoPickFailed);
      return;
    }
    if (bytes == null) return; // cancelled
    final encoded = PhotoService.encode(bytes);
    if (encoded == null) {
      Get.snackbar(
        AppStrings.photoTooLarge,
        AppStrings.photoTooLargeMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
      return;
    }
    await _savePhoto(encoded);
  }

  Future<void> removePhoto() => _savePhoto('');

  Future<void> _savePhoto(String value) async {
    final uid = _auth.currentUid;
    if (uid == null) return;
    isPhotoSaving.value = true;
    try {
      await _profile.updatePhoto(uid, value);
      photoBase64.value = value;
    } on AuthFailure catch (e) {
      _error(e.message);
    } finally {
      isPhotoSaving.value = false;
    }
  }

  // ───────── Fields ─────────

  /// Validates (full name required, email format if not empty), updates
  /// users/{uid} (never the phone), goes back and confirms.
  Future<void> saveProfile() async {
    if (isSaving.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    final uid = _auth.currentUid;
    if (uid == null) {
      Get.offAllNamed(AppRoutes.signIn);
      return;
    }
    isSaving.value = true;
    try {
      await _profile.updateProfile(
        uid,
        fullName: fullNameController.text.trim(),
        email: emailController.text.trim(),
        addressLine: addressLineController.text.trim(),
        city: cityController.text.trim(),
        state: stateController.text.trim(),
        zipCode: zipCodeController.text.trim(),
        country: countryController.text.trim(),
      );
    } on AuthFailure catch (e) {
      _error(e.message);
      return;
    } finally {
      isSaving.value = false;
    }
    Get.back();
    Get.snackbar(
      AppStrings.profileUpdated,
      AppStrings.profileUpdatedMessage,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _error(String message) => Get.snackbar(
    AppStrings.errorTitle,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: AppColors.error,
    colorText: AppColors.white,
  );

  @override
  void onClose() {
    for (final c in [
      fullNameController,
      emailController,
      phoneController,
      addressLineController,
      cityController,
      stateController,
      zipCodeController,
      countryController,
    ]) {
      c.dispose();
    }
    super.onClose();
  }
}
