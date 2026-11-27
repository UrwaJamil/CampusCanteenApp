import 'dart:async';

import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/address_model.dart';
import '../services/address_service.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/app_dialogs.dart';

/// Address list: live users/{uid}/addresses (oldest first); on the first
/// ever open, creates "HOME" from the sign-up address.
class AddressController extends GetxController {
  AddressController(this._auth, this._addresses);

  final AuthService _auth;
  final AddressService _addresses;

  final addresses = <AddressModel>[].obs;

  /// False until the first snapshot (no empty-state flash).
  final isLoaded = false.obs;

  StreamSubscription<List<AddressModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    final uid = _auth.currentUid;
    if (uid == null) return;
    _seed(uid);
    _sub = _addresses.watchAddresses(uid).listen((list) {
      addresses.assignAll(list);
      isLoaded.value = true;
    }, onError: (Object _) => isLoaded.value = true);
  }

  Future<void> _seed(String uid) async {
    try {
      final user = await _auth.getUserData(uid);
      if (user != null) await _addresses.seedFromProfileIfNeeded(uid, user);
    } catch (_) {
      // No HOME address; the user can add one.
    }
  }

  void goBack() => Get.back();

  void addNew() => Get.toNamed(AppRoutes.addNewAddress);

  void edit(AddressModel address) =>
      Get.toNamed(AppRoutes.addNewAddress, arguments: address);

  Future<void> delete(AddressModel address) async {
    final ok = await AppDialogs.confirm(
      title: AppStrings.deleteAddressTitle,
      message: AppStrings.deleteAddressMessage,
      confirmText: AppStrings.delete,
      destructive: true,
    );
    if (!ok) return;
    final uid = _auth.currentUid;
    if (uid == null) return;
    try {
      await _addresses.deleteAddress(uid, address.id);
      Get.snackbar(
        AppStrings.addressDeleted,
        address.type,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on AuthFailure catch (e) {
      Get.snackbar(
        AppStrings.errorTitle,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
