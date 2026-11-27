import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/app_dialogs.dart';

/// Password Manager ("New Password"): reauthenticate with the current
/// password, then set the new one.
class PasswordManagerController extends GetxController {
  PasswordManagerController(this._auth);

  final AuthService _auth;

  final formKey = GlobalKey<FormState>();
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();
  final isSaving = false.obs;

  void goBack() => Get.back();

  /// Validates (all required, new ≥ 6 and ≠ current, confirm = new), then
  /// AuthService.changePassword. Success: snackbar + back.
  Future<void> updatePassword() async {
    if (isSaving.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    isSaving.value = true;
    try {
      await _auth.changePassword(currentController.text, newController.text);
    } on AuthFailure catch (e) {
      Get.snackbar(
        AppStrings.errorTitle,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
      return;
    } finally {
      isSaving.value = false;
    }
    Get.back();
    Get.snackbar(
      AppStrings.passwordUpdated,
      AppStrings.passwordUpdatedMessage,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// The login email is a hidden pseudo email, so no reset mail can be
  /// sent: the canteen admin resets passwords.
  Future<void> forgotPassword() => AppDialogs.info(
    title: AppStrings.forgotPasswordTitle,
    message: AppStrings.contactAdminMessage,
  );

  @override
  void onClose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
