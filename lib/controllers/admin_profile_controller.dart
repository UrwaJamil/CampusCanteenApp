import 'dart:async';

import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/launcher_service.dart';
import '../services/profile_service.dart';
import '../services/review_service.dart';
import '../utils/app_constants.dart';
import '../utils/app_snackbars.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import 'admin_shell_controller.dart';

/// Admin Profile tab (Figma "Supplier profile"): the admin's own
/// users/{uid} (businessName, email, phone, address, store photo) and
/// every review (newest first) with their average rating, all live.
class AdminProfileController extends GetxController {
  AdminProfileController(
    this._auth,
    this._profile,
    this._reviews,
    this._launcher,
  );

  final AuthService _auth;
  final ProfileService _profile;
  final ReviewService _reviews;
  final LauncherService _launcher;

  final user = Rxn<UserModel>();
  final reviews = <ReviewModel>[].obs;
  StreamSubscription<UserModel?>? _userSub;
  StreamSubscription<List<ReviewModel>>? _reviewsSub;

  @override
  void onInit() {
    super.onInit();
    _reviewsSub = _reviews.watchReviews().listen(
      reviews.assignAll,
      onError: (Object _) {},
    );
    final uid = _auth.currentUid;
    if (uid == null) return;
    _userSub = _profile
        .watchUser(uid)
        .listen((value) => user.value = value, onError: (Object _) {});
  }

  String get businessName => user.value?.businessName ?? '';
  String get email => user.value?.email ?? '';
  String get phone => user.value?.phone ?? '';
  String get address => user.value?.address ?? '';

  /// '' → the view shows the default store photo (zaraStore.png).
  String get photoBase64 => user.value?.photoBase64 ?? '';

  /// Average of every review's rating, one decimal ("4.5"; "0.0" with no
  /// reviews). Read inside Obx.
  String get ratingText => Formatters.rating(ReviewModel.average(reviews));

  /// Back button → Dashboard tab.
  void goBack() => Get.find<AdminShellController>().showDashboard();

  /// Pencil → admin Edit Profile.
  void openEditProfile() => Get.toNamed(AppRoutes.adminEditProfile);

  /// A review block → the full Reviews screen (drawer "Feedbacks").
  void openReviews() => Get.toNamed(AppRoutes.adminFeedbacks);

  /// Direction button → Google Maps directions to the canteen (external
  /// app); a failure shows a red snackbar.
  Future<void> openDirections() async {
    final ok = await _launcher.openDirections(AppConstants.canteenLocation);
    if (!ok) AppSnackbars.error(AppStrings.directionsFailed);
  }

  @override
  void onClose() {
    _userSub?.cancel();
    _reviewsSub?.cancel();
    super.onClose();
  }
}
