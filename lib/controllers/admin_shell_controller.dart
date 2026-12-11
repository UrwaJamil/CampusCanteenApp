import 'dart:async';

import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../utils/app_constants.dart';
import '../utils/app_strings.dart';
import '../widgets/app_dialogs.dart';

/// Admin shell: bottom-nav tab (Dashboard / Categories / Orders /
/// Profile), the side drawer (Deals, Riders, Feedbacks, Setting, Log Out)
/// and the signed-in admin's own user doc, followed LIVE (drawer header
/// photo updates right after Edit Profile).
class AdminShellController extends GetxController {
  AdminShellController(this._auth, this._profile);

  final AuthService _auth;
  final ProfileService _profile;

  static const int tabDashboard = 0;
  static const int tabCategories = 1;
  static const int tabOrders = 2;
  static const int tabProfile = 3;

  final tabIndex = tabDashboard.obs;

  /// users/{uid} of the admin (null until loaded or on error).
  final user = Rxn<UserModel>();
  StreamSubscription<UserModel?>? _userSub;

  @override
  void onInit() {
    super.onInit();
    final uid = _auth.currentUid;
    if (uid == null) return;
    _userSub = _profile
        .watchUser(uid)
        .listen((value) => user.value = value, onError: (Object _) {});
  }

  String get photoBase64 => user.value?.photoBase64 ?? '';

  /// Drawer title: the admin's businessName, else "Smart Canteen".
  String get businessName {
    final name = user.value?.businessName.trim() ?? '';
    return name.isEmpty ? AppConstants.canteenDisplayName : name;
  }

  void onNavTap(int index) => tabIndex.value = index;

  /// Back button of the tab screens → Dashboard tab.
  void showDashboard() => tabIndex.value = tabDashboard;

  /// Drawer item (the view closes the drawer first) → its screen. The
  /// drawer is opened / closed by the views with `Scaffold.of(context)`
  /// (no GlobalKey: a redirect can stack two shells).
  void openFromDrawer(String route) => Get.toNamed(route);

  /// Confirm → sign out → Sign In (drawer).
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

  @override
  void onClose() {
    _userSub?.cancel();
    super.onClose();
  }
}
