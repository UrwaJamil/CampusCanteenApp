import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/routes/role_router.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/seed_service.dart';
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

  /// Admin sign-up only. Sent once to Firestore (checked by the rules),
  /// never logged, never stored anywhere else; cleared after each attempt.
  final adminCodeController = TextEditingController();

  // UI state
  final isLoading = false.obs;
  final obscureSignInPassword = true.obs;
  final obscureSignUpPassword = true.obs;
  final obscureAdminCode = true.obs;

  /// Sign Up account type ("User" | "Admin" toggle). Default: user.
  final isAdminSignUp = false.obs;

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
    adminCodeController,
  ];

  void toggleSignInPassword() => obscureSignInPassword.toggle();
  void toggleSignUpPassword() => obscureSignUpPassword.toggle();
  void toggleAdminCode() => obscureAdminCode.toggle();

  /// Toggle index: 0 = User, 1 = Admin.
  void selectAccountType(int index) => isAdminSignUp.value = index == 1;

  /// Signs in, reads `users/{uid}.role`, then opens the admin shell or the
  /// user home. If the role can't be read, signs out again and shows the
  /// error (so an admin never lands in the user app by accident).
  Future<void> signIn() async {
    if (isLoading.value) return;
    if (!(signInFormKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      final uid = await _authService.signIn(
        signInPhoneController.text.trim(),
        signInPasswordController.text,
      );
      final String role;
      try {
        role = await _authService.loadRole(uid);
      } catch (_) {
        await _authService.signOut();
        rethrow;
      }
      isLoading.value = false;
      _clear(_signInFields);
      SeedService.runAfterSignIn(uid);
      Get.offAllNamed(RoleRouter.homeFor(role));
    } on AuthFailure catch (e) {
      isLoading.value = false;
      _showError(e.message);
    } catch (_) {
      isLoading.value = false;
      _showError(AppStrings.genericError);
    }
  }

  /// User: the full form, role 'user'. Admin: name, phone, password and
  /// the admin access code (no address), role 'admin' if the rules accept
  /// the code. Then routes by the role that was written.
  Future<void> signUp() async {
    if (isLoading.value) return;
    if (!(signUpFormKey.currentState?.validate() ?? false)) return;

    final admin = isAdminSignUp.value;
    isLoading.value = true;
    try {
      final user = UserModel(
        fullName: fullNameController.text.trim(),
        phone: signUpPhoneController.text.trim(),
        addressLine: admin ? '' : addressLineController.text.trim(),
        city: admin ? '' : cityController.text.trim(),
        state: admin ? '' : stateController.text.trim(),
        zipCode: admin ? '' : zipCodeController.text.trim(),
        country: admin ? '' : countryController.text.trim(),
      );
      final saved = await _authService.signUp(
        user,
        signUpPasswordController.text,
        adminCode: admin ? adminCodeController.text.trim() : null,
      );
      isLoading.value = false;
      _clear(_signUpFields);
      _clear(_signInFields);
      isAdminSignUp.value = false;
      final uid = _authService.currentUid;
      if (uid != null) SeedService.runAfterSignIn(uid);
      Get.offAllNamed(RoleRouter.homeFor(saved.role));
    } on AuthFailure catch (e) {
      isLoading.value = false;
      adminCodeController.clear();
      _showError(e.message);
    } catch (_) {
      isLoading.value = false;
      adminCodeController.clear();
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
