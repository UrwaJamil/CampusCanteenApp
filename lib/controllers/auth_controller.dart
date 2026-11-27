import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';

/// Shared by SignInView and SignUpView.
class AuthController extends GetxController {
  AuthController(this._authService);

  final AuthService _authService;

  // Forms
  final signInFormKey = GlobalKey<FormState>();
  final signUpFormKey = GlobalKey<FormState>();

  // Sign In fields
  final signInPhoneController = TextEditingController();
  final signInPasswordController = TextEditingController();

  // Sign Up fields
  final fullNameController = TextEditingController();
  final signUpPhoneController = TextEditingController();
  final signUpPasswordController = TextEditingController();
  final addressLineController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final countryController = TextEditingController();

  // UI state
  final isLoading = false.obs;
  final obscureSignInPassword = true.obs;
  final obscureSignUpPassword = true.obs;

  List<TextEditingController> get _signInFields => [
    signInPhoneController,
    signInPasswordController,
  ];

  List<TextEditingController> get _signUpFields => [
    fullNameController,
    signUpPhoneController,
    signUpPasswordController,
    addressLineController,
    cityController,
    stateController,
    zipCodeController,
    countryController,
  ];

  void toggleSignInPassword() => obscureSignInPassword.toggle();
  void toggleSignUpPassword() => obscureSignUpPassword.toggle();

  Future<void> signIn() async {
    if (isLoading.value) return;
    if (!(signInFormKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await _authService.signIn(
        signInPhoneController.text.trim(),
        signInPasswordController.text,
      );
      isLoading.value = false;
      _clear(_signInFields);
      Get.offAllNamed(AppRoutes.home);
    } on AuthFailure catch (e) {
      isLoading.value = false;
      _showError(e.message);
    } catch (_) {
      isLoading.value = false;
      _showError(AppStrings.genericError);
    }
  }

  Future<void> signUp() async {
    if (isLoading.value) return;
    if (!(signUpFormKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      final user = UserModel(
        fullName: fullNameController.text.trim(),
        phone: signUpPhoneController.text.trim(),
        addressLine: addressLineController.text.trim(),
        city: cityController.text.trim(),
        state: stateController.text.trim(),
        zipCode: zipCodeController.text.trim(),
        country: countryController.text.trim(),
      );
      await _authService.signUp(user, signUpPasswordController.text);
      isLoading.value = false;
      _clear(_signUpFields);
      _clear(_signInFields);
      Get.offAllNamed(AppRoutes.home);
    } on AuthFailure catch (e) {
      isLoading.value = false;
      _showError(e.message);
    } catch (_) {
      isLoading.value = false;
      _showError(AppStrings.genericError);
    }
  }

  void goToSignUp() => Get.toNamed(AppRoutes.signUp);

  /// Sign Up is always pushed on top of Sign In, so going back returns there.
  void goToSignIn() => Get.back();

  void forgotPassword() => Get.snackbar(
    AppStrings.infoTitle,
    AppStrings.comingSoon,
    snackPosition: SnackPosition.BOTTOM,
  );

  void _clear(List<TextEditingController> fields) {
    for (final c in fields) {
      c.clear();
    }
  }

  void _showError(String message) => Get.snackbar(
    AppStrings.errorTitle,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: AppColors.error,
    colorText: AppColors.white,
  );

  @override
  void onClose() {
    for (final c in [..._signInFields, ..._signUpFields]) {
      c.dispose();
    }
    super.onClose();
  }
}
