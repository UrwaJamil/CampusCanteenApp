import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/password_manager_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/bottom_button_bar.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/link_text.dart';

/// Password Manager, Figma title "New Password". Figma tops: back 53 ·
/// Current Password field 143 · "Forgot Password?" 204 · New Password 250
/// · Confirm New Password 335 · Update Password 720. Fields 44 high,
/// radius 6, #E0E0E0 border, viewpassword.png eye (18, 14 from the right).
class PasswordManagerView extends GetView<PasswordManagerController> {
  const PasswordManagerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            bottom: AppSizes.anScrollBottomPadding,
          ),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSizes.stTopBarTop),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.stBackLeft,
                  ),
                  child: BackTitleBar(
                    title: AppStrings.newPasswordTitle,
                    onBack: controller.goBack,
                    buttonSize: AppSizes.orderBackButtonSize,
                  ),
                ),
                const SizedBox(height: AppSizes.pwTopBarToFirstLabel),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pwPaddingH,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PasswordField(
                        label: AppStrings.currentPassword,
                        controller: controller.currentController,
                        validator: Validators.currentPassword,
                      ),
                      const SizedBox(height: AppSizes.pwFieldToForgot),
                      Align(
                        alignment: Alignment.centerRight,
                        child: LinkText(
                          text: AppStrings.forgotPassword,
                          onTap: controller.forgotPassword,
                          style: AppTextStyles.forgotSmall,
                        ),
                      ),
                      const SizedBox(height: AppSizes.pwForgotToNewLabel),
                      _PasswordField(
                        label: AppStrings.newPassword,
                        controller: controller.newController,
                        validator: (v) => Validators.newPassword(
                          v,
                          controller.currentController.text,
                        ),
                      ),
                      const SizedBox(height: AppSizes.pwNewToConfirmLabel),
                      _PasswordField(
                        label: AppStrings.confirmNewPassword,
                        controller: controller.confirmController,
                        validator: (v) => Validators.confirmPassword(
                          v,
                          controller.newController.text,
                        ),
                        action: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => BottomButtonBar(
          text: AppStrings.updatePassword,
          onPressed: controller.updatePassword,
          paddingH: AppSizes.pwPaddingH,
          isLoading: controller.isSaving.value,
        ),
      ),
    );
  }
}

/// CustomTextField as a Password Manager field: label Poppins 12 #090909
/// (12 box, 2 inset, 3 above), 44 high, radius 6, #E0E0E0 border, PNG eye.
class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.controller,
    required this.validator,
    this.action = TextInputAction.next,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: label,
      hint: AppStrings.passwordHint,
      controller: controller,
      validator: validator,
      isPassword: true,
      textInputAction: action,
      labelStyle: AppTextStyles.passwordLabel,
      labelHeight: AppSizes.pwLabelHeight,
      labelInset: AppSizes.pwLabelInset,
      labelGap: AppSizes.pwLabelGap,
      fieldHeight: AppSizes.pwFieldHeight,
      fieldRadius: AppSizes.pwFieldRadius,
      borderColor: AppColors.passwordFieldBorder,
      eyeAsset: AppAssets.iconViewPassword,
      eyeSize: AppSizes.pwEyeSize,
    );
  }
}
