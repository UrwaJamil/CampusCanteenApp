import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/auth_footer_text.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Figma frame "Sign Up" (375 x 812). Absolute Figma tops:
/// title 60 · Full Name 139/162 · Phone 224/247 · Address 309/332 ·
/// City|State 388 · Zip|Country 444 · Password 507/530 · button 634 ·
/// footer 733.
class SignUpView extends GetView<AuthController> {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    const next = TextInputAction.next;

    return Form(
      key: controller.signUpFormKey,
      child: AuthScaffold(
        footer: AuthFooterText(
          text: AppStrings.alreadyHaveAccount,
          linkText: AppStrings.signInLink,
          onLinkTap: controller.goToSignIn,
        ),
        children: [
          const SizedBox(height: AppSizes.authTitleTop),
          const Text(
            AppStrings.signUp,
            style: AppTextStyles.screenTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.signUpTitleToFirstLabel),
          CustomTextField(
            label: AppStrings.fullNameLabel,
            hint: AppStrings.fullNameHint,
            controller: controller.fullNameController,
            validator: Validators.required(AppStrings.fullNameLabel),
            keyboardType: TextInputType.name,
            textInputAction: next,
          ),
          const SizedBox(height: AppSizes.signUpFieldToLabel),
          CustomTextField(
            label: AppStrings.phoneLabel,
            hint: AppStrings.phoneHint,
            controller: controller.signUpPhoneController,
            validator: Validators.phone,
            keyboardType: TextInputType.phone,
            textInputAction: next,
          ),
          const SizedBox(height: AppSizes.signUpFieldToLabel),
          CustomTextField(
            label: AppStrings.addressLabel,
            hint: AppStrings.addressHint,
            controller: controller.addressLineController,
            validator: Validators.required(AppStrings.addressLabel),
            keyboardType: TextInputType.streetAddress,
            textInputAction: next,
          ),
          const SizedBox(height: AppSizes.signUpFieldToRow),
          _HalfFieldRow(
            left: CustomTextField(
              hint: AppStrings.cityHint,
              controller: controller.cityController,
              validator: Validators.required(AppStrings.cityHint),
              textInputAction: next,
            ),
            right: CustomTextField(
              hint: AppStrings.stateHint,
              controller: controller.stateController,
              validator: Validators.required(AppStrings.stateHint),
              textInputAction: next,
            ),
          ),
          const SizedBox(height: AppSizes.signUpRowToRow),
          _HalfFieldRow(
            left: CustomTextField(
              hint: AppStrings.zipCodeHint,
              controller: controller.zipCodeController,
              validator: Validators.required(AppStrings.zipCodeHint),
              keyboardType: TextInputType.number,
              textInputAction: next,
            ),
            right: CustomTextField(
              hint: AppStrings.countryHint,
              controller: controller.countryController,
              validator: Validators.required(AppStrings.countryHint),
              textInputAction: next,
            ),
          ),
          const SizedBox(height: AppSizes.signUpRowToPasswordLabel),
          Obx(
            () => CustomTextField(
              label: AppStrings.passwordLabel,
              hint: AppStrings.passwordHint,
              controller: controller.signUpPasswordController,
              validator: Validators.password,
              isPassword: true,
              obscureText: controller.obscureSignUpPassword.value,
              onToggleObscure: controller.toggleSignUpPassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => controller.signUp(),
            ),
          ),
          const SizedBox(height: AppSizes.signUpPasswordToButton),
          Obx(
            () => CustomButton(
              text: AppStrings.signUp,
              isLoading: controller.isLoading.value,
              onPressed: controller.signUp,
            ),
          ),
        ],
      ),
    );
  }
}

/// Two half-width fields side by side with the Figma 16px gap.
class _HalfFieldRow extends StatelessWidget {
  const _HalfFieldRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: AppSizes.halfFieldGap),
        Expanded(child: right),
      ],
    );
  }
}
