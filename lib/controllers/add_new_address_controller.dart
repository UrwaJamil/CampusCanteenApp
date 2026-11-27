import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../models/address_model.dart';
import '../services/address_service.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';

/// Add New Address / Edit Address (argument = the AddressModel to edit).
class AddNewAddressController extends GetxController {
  AddNewAddressController(this._auth, this._addresses);

  final AuthService _auth;
  final AddressService _addresses;

  /// The address being edited (route argument), or null when adding.
  final AddressModel? editing = Get.arguments is AddressModel
      ? Get.arguments as AddressModel
      : null;

  bool get isEdit => editing != null;

  String get title =>
      isEdit ? AppStrings.editAddress : AppStrings.addNewAddress;

  final formKey = GlobalKey<FormState>();
  final typeController = TextEditingController();
  final addressLineController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final countryController = TextEditingController();
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    final a = editing;
    if (a == null) return;
    typeController.text = a.type;
    addressLineController.text = a.addressLine;
    cityController.text = a.city;
    stateController.text = a.state;
    zipCodeController.text = a.zipCode;
    countryController.text = a.country;
  }

  /// The address as typed (type uppercased on save).
  AddressModel get formAddress => AddressModel(
    id: editing?.id ?? '',
    type: AddressModel.normalizeType(typeController.text),
    addressLine: addressLineController.text.trim(),
    city: cityController.text.trim(),
    state: stateController.text.trim(),
    zipCode: zipCodeController.text.trim(),
    country: countryController.text.trim(),
  );

  void goBack() => Get.back();

  /// Validates (Type, Address, City required), adds or updates the doc,
  /// goes back, confirms.
  Future<void> save() async {
    if (isSaving.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    final uid = _auth.currentUid;
    if (uid == null) return;
    isSaving.value = true;
    try {
      if (isEdit) {
        await _addresses.updateAddress(uid, formAddress);
      } else {
        await _addresses.addAddress(uid, formAddress);
      }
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
      AppStrings.addressSaved,
      AppStrings.addressSavedMessage,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    for (final c in [
      typeController,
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
