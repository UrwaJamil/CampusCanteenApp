import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/app_dialogs.dart';

/// Settings (Figma "profile (1/3)"): Payment Method, Change Password,
/// Address, Delete Account, Log Out.
class SettingsController extends GetxController {
  SettingsController(this._auth, this._profile);

  final AuthService _auth;
  final ProfileService _profile;

  /// True while the account is being deleted (rows ignore taps).
  final isBusy = false.obs;

  void goBack() => Get.back();

  void openPaymentMethods() => Get.toNamed(
    AppRoutes.paymentMethods,
    arguments: const {paymentFromSettingsArg: true},
  );

  /// Route argument key for PaymentMethodsView's settings mode.
  static const String paymentFromSettingsArg = 'fromSettings';

  void openPasswordManager() => Get.toNamed(AppRoutes.passwordManager);

  void openAddress() => Get.toNamed(AppRoutes.address);

  // ───────── Log Out ─────────

  Future<void> logOut() async {
    final ok = await AppDialogs.confirm(
      title: AppStrings.logOutTitle,
      message: AppStrings.logOutMessage,
      confirmText: AppStrings.logOut,
      destructive: true,
    );
    if (!ok) return;
    await _auth.signOut();
    Get.offAllNamed(AppRoutes.signIn);
  }

  // ───────── Delete Account ─────────

  /// Confirm → (password first if the last sign-in is old) → delete orders,
  /// addresses and the user doc → delete the Auth user (on
  /// requires-recent-login: ask the password, reauthenticate, retry) →
  /// Sign In + snackbar.
  ///
  /// Asking BEFORE deleting data avoids the worst case of the spec order
  /// (data gone, Auth account still there).
  Future<void> deleteAccount() async {
    if (isBusy.value) return;
    final ok = await AppDialogs.confirm(
      title: AppStrings.deleteAccountTitle,
      message: AppStrings.deleteAccountMessage,
      confirmText: AppStrings.delete,
      destructive: true,
    );
    if (!ok) return;
    final uid = _auth.currentUid;
    if (uid == null) {
      Get.offAllNamed(AppRoutes.signIn);
      return;
    }

    if (_auth.needsRecentLogin && !await _reauthenticate()) return;

    isBusy.value = true;
    try {
      await _profile.deleteAllUserData(uid);
    } on AuthFailure catch (e) {
      isBusy.value = false;
      _error(e.message);
      return;
    }

    try {
      await _deleteAuthUser();
    } on AuthFailure catch (e) {
      // Data is gone but the Auth user remains: sign out, explain.
      isBusy.value = false;
      await _auth.signOut();
      Get.offAllNamed(AppRoutes.signIn);
      _error(e.message);
      return;
    }
    isBusy.value = false;
    Get.offAllNamed(AppRoutes.signIn);
    Get.snackbar(
      AppStrings.accountDeleted,
      AppStrings.accountDeletedMessage,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Deletes the Auth user; on [RecentLoginRequired] asks for the password
  /// once and retries. Throws [AuthFailure] if it still can't.
  Future<void> _deleteAuthUser() async {
    try {
      await _auth.deleteCurrentUser();
    } on RecentLoginRequired {
      if (!await _reauthenticate()) {
        throw const AuthFailure(AppStrings.accountNotDeleted);
      }
      try {
        await _auth.deleteCurrentUser();
      } on RecentLoginRequired {
        throw const AuthFailure(AppStrings.accountNotDeleted);
      }
    }
  }

  /// Password dialog → reauthenticate. False if cancelled or wrong (a red
  /// snackbar explains).
  Future<bool> _reauthenticate() async {
    final password = await AppDialogs.password(
      title: AppStrings.confirmPasswordTitle,
      message: AppStrings.confirmPasswordMessage,
    );
    if (password == null) return false;
    try {
      await _auth.reauthenticate(password);
      return true;
    } on AuthFailure catch (e) {
      _error(e.message);
      return false;
    }
  }

  void _error(String message) => Get.snackbar(
    AppStrings.errorTitle,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: AppColors.error,
    colorText: AppColors.white,
  );
}
