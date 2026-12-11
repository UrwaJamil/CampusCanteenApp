import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_edit_profile_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_icons.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/user_avatar.dart';

/// Admin Edit Profile (Figma "Edit Profile" with Business Name, 375 x 812).
/// Figma tops: top bar 46 (assumed) · photo 126 (94, centred) · labels /
/// fields 261 / 274 · 350 / 363 · 439 / 452 (phone, read-only) · 528 / 541
/// (address, 82 high) · Update 656. Fields 39 from the sides, Update 37.
/// Everything scrolls with the keyboard (no bottom nav).
class AdminEditProfileView extends GetView<AdminEditProfileController> {
  const AdminEditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSizes.aepScrollBottom),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSizes.aepTopBarTop),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.adminPaddingH,
                  ),
                  child: BackTitleBar(
                    title: AppStrings.editProfile,
                    buttonSize: AppSizes.adminMenuButtonSize,
                    onBack: controller.goBack,
                  ),
                ),
                const SizedBox(height: AppSizes.aepTopBarToPhoto),
                const Center(child: _StorePhoto()),
                const SizedBox(height: AppSizes.aepPhotoToFirstLabel),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.aepPaddingH,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Field(
                        key: const ValueKey('aep-business-name'),
                        label: AppStrings.businessNameLabel,
                        hint: AppStrings.businessNameHint,
                        controller: controller.businessNameController,
                        validator: Validators.required(
                          AppStrings.businessNameLabel,
                        ),
                        keyboardType: TextInputType.name,
                      ),
                      const SizedBox(height: AppSizes.aepFieldToNextLabel),
                      _Field(
                        key: const ValueKey('aep-email'),
                        label: AppStrings.emailLabel,
                        hint: AppStrings.emailHint,
                        controller: controller.emailController,
                        validator: Validators.optionalEmail,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: AppSizes.aepFieldToNextLabel),
                      _Field(
                        key: const ValueKey('aep-phone'),
                        label: AppStrings.phoneLabel,
                        hint: AppStrings.adminPhoneHint,
                        controller: controller.phoneController,
                        readOnly: true,
                      ),
                      // Helper inside the 28px gap above the next label.
                      const SizedBox(
                        height: AppSizes.aepFieldToNextLabel,
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: AppSizes.aepLabelInset,
                            top: AppSizes.epHelperTop,
                          ),
                          child: Text(
                            AppStrings.phoneCantChange,
                            style: AppTextStyles.helperText,
                            maxLines: 1,
                          ),
                        ),
                      ),
                      _Field(
                        key: const ValueKey('aep-address'),
                        label: AppStrings.addressLabel,
                        controller: controller.addressController,
                        keyboardType: TextInputType.multiline,
                        fieldHeight: AppSizes.aepAddressHeight,
                        maxLines: AppSizes.aepAddressLines,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.aepAddressToButton),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.aepButtonPaddingH,
                  ),
                  child: Obx(
                    () => CustomButton(
                      key: const ValueKey('aep-update'),
                      text: AppStrings.update,
                      onPressed: controller.save,
                      isLoading: controller.isSaving.value,
                      height: AppSizes.aepButtonHeight,
                      radius: AppSizes.aepButtonRadius,
                      textStyle: AppTextStyles.aepButton,
                      backgroundColor: AppColors.businessBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 94px store photo (2px #F5B800 ring + 3 white; zaraStore.png until a
/// photo is chosen) with a 22px white camera badge (camera_alt 13
/// #3B4A8C) at the bottom-right. Tap → gallery.
class _StorePhoto extends GetView<AdminEditProfileController> {
  const _StorePhoto();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.editProfilePhoto,
      child: GestureDetector(
        key: const ValueKey('aep-photo'),
        onTap: controller.pickPhoto,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: AppSizes.aepPhotoSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Obx(
                () => UserAvatar(
                  photoBase64: controller.photoBase64.value,
                  size: AppSizes.aepPhotoSize,
                  ring: true,
                  ringColor: AppColors.accent,
                  ringWidth: AppSizes.storeRingWidth,
                  fallbackAsset: AppAssets.zaraStore,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  key: const ValueKey('aep-camera-badge'),
                  width: AppSizes.aepBadgeSize,
                  height: AppSizes.aepBadgeSize,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.camera,
                    size: AppSizes.aepBadgeIconSize,
                    color: AppColors.cameraBadgeIcon,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CustomTextField with the Figma label (Poppins 400 10 #9AA0A6, 13px box,
/// 8 inset, no gap), 48 high (address 82), r6, 1px #9AA0A6, Poppins 11.
class _Field extends StatelessWidget {
  const _Field({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.readOnly = false,
    this.fieldHeight = AppSizes.aepFieldHeight,
    this.maxLines = 1,
  });

  final String label;
  final String? hint;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool readOnly;
  final double fieldHeight;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: label,
      hint: hint,
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      readOnly: readOnly,
      labelStyle: AppTextStyles.aepLabel,
      labelHeight: AppSizes.aepLabelHeight,
      labelInset: AppSizes.aepLabelInset,
      labelGap: 0,
      fieldHeight: fieldHeight,
      fieldRadius: AppSizes.aepFieldRadius,
      hintStyle: AppTextStyles.aepHint,
      inputStyle: AppTextStyles.aepInput,
      maxLines: maxLines,
    );
  }
}
