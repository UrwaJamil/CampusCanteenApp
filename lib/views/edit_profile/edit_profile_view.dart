import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/edit_profile_controller.dart';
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

/// Figma "Edit Profile". Figma tops: back 46 (x 26, 40) · avatar 118 (95,
/// centred, camera badge) · fields 255 / 337 / 418 (phone, read-only) /
/// 499 · City | State 554 · Zip Code | Country 609 · Update 714 (no grey
/// panel). Padding 39; fields stretch. Labels like Add Card (12px box, 8
/// inset, 6 above the field). No bottom nav; scrolls with the keyboard.
class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            bottom: AppSizes.epScrollBottomPadding,
          ),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSizes.epTopBarTop),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.epBackLeft,
                  ),
                  child: BackTitleBar(
                    title: AppStrings.editProfile,
                    onBack: controller.goBack,
                    buttonSize: AppSizes.orderBackButtonSize,
                  ),
                ),
                const SizedBox(height: AppSizes.epTopBarToAvatar),
                const Center(child: _EditableAvatar()),
                const SizedBox(height: AppSizes.epAvatarToFirstLabel),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.epPaddingH,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProfileField(
                        label: AppStrings.fullNameLabel,
                        hint: AppStrings.fullNameHint,
                        controller: controller.fullNameController,
                        validator: Validators.required(
                          AppStrings.fullNameLabel,
                        ),
                        keyboardType: TextInputType.name,
                      ),
                      const SizedBox(height: AppSizes.epNameToEmailLabel),
                      _ProfileField(
                        label: AppStrings.emailLabel,
                        hint: AppStrings.emailHint,
                        controller: controller.emailController,
                        validator: Validators.optionalEmail,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: AppSizes.epEmailToPhoneLabel),
                      _ProfileField(
                        label: AppStrings.phoneLabel,
                        controller: controller.phoneController,
                        readOnly: true,
                      ),
                      // Helper sits in the 15px gap above the next label.
                      const SizedBox(
                        height: AppSizes.epPhoneToAddressLabel,
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: AppSizes.acLabelInset,
                            top: AppSizes.epHelperTop,
                          ),
                          child: Text(
                            AppStrings.phoneCantChange,
                            style: AppTextStyles.helperText,
                            maxLines: 1,
                          ),
                        ),
                      ),
                      _ProfileField(
                        label: AppStrings.addressLabel,
                        hint: AppStrings.addressHint,
                        controller: controller.addressLineController,
                        keyboardType: TextInputType.streetAddress,
                      ),
                      const SizedBox(height: AppSizes.epAddressToCityRow),
                      _HalfRow(
                        left: CustomTextField(
                          hint: AppStrings.cityHint,
                          controller: controller.cityController,
                          textInputAction: TextInputAction.next,
                        ),
                        right: CustomTextField(
                          hint: AppStrings.stateHint,
                          controller: controller.stateController,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(height: AppSizes.epCityToZipRow),
                      _HalfRow(
                        left: CustomTextField(
                          hint: AppStrings.zipCodeHint,
                          controller: controller.zipCodeController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                        ),
                        right: CustomTextField(
                          hint: AppStrings.countryHint,
                          controller: controller.countryController,
                          textInputAction: TextInputAction.done,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // Update at Figma top 714 (98 above the screen bottom), white bar.
      bottomNavigationBar: SizedBox(
        height: AppSizes.epButtonBarHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.epPaddingH),
          child: Align(
            alignment: Alignment.topCenter,
            child: Obx(
              () => CustomButton(
                text: AppStrings.update,
                onPressed: controller.saveProfile,
                isLoading: controller.isSaving.value,
                textStyle: AppTextStyles.updateButton,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 95px avatar with the teal ring, a 22px white camera badge at the
/// bottom-right and a spinner veil while the photo saves. Tap → pickPhoto.
class _EditableAvatar extends GetView<EditProfileController> {
  const _EditableAvatar();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.changePhoto,
      child: GestureDetector(
        onTap: controller.pickPhoto,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: AppSizes.epAvatarSize,
          height: AppSizes.epAvatarSize,
          child: Obx(
            () => Stack(
              clipBehavior: Clip.none,
              children: [
                UserAvatar(
                  photoBase64: controller.photoBase64.value,
                  size: AppSizes.epAvatarSize,
                  ring: true,
                ),
                if (controller.isPhotoSaving.value)
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.avatarSavingOverlay,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: SizedBox(
                          width: AppSizes.epSpinnerSize,
                          height: AppSizes.epSpinnerSize,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.buttonLoaderStroke,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: AppSizes.epBadgeSize,
                    height: AppSizes.epBadgeSize,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      AppIcons.camera,
                      size: AppSizes.epBadgeIconSize,
                      color: AppColors.primary,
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

/// CustomTextField with the shared label spacing (12px box, inset 8, gap
/// 6, Poppins 12 #9AA0A6).
class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.readOnly = false,
  });

  final String label;
  final String? hint;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: label,
      hint: hint,
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      readOnly: readOnly,
      labelStyle: AppTextStyles.cardFieldLabel,
      labelHeight: AppSizes.acLabelHeight,
      labelInset: AppSizes.acLabelInset,
      labelGap: AppSizes.acLabelGap,
    );
  }
}

/// Two half-width fields (no labels), 18 apart.
class _HalfRow extends StatelessWidget {
  const _HalfRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: AppSizes.epHalfGap),
        Expanded(child: right),
      ],
    );
  }
}
