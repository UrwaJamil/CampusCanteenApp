import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/auth_footer_text.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/link_text.dart';

/// Figma frame "Sign In" (375 x 812). Absolute Figma tops:
/// title 60 · logo 139 · Phone label 304 / field 327 · Password label 380 /
/// field 403 · Forgot Password 459 · button 507 · footer 733.
class SignInView extends GetView<AuthController> {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.signInFormKey,
      child: AuthScaffold(
        footer: AuthFooterText(
          text: AppStrings.dontHaveAccount,
          linkText: AppStrings.signUpLink,
          onLinkTap: controller.goToSignUp,
        ),
        children: [
          const SizedBox(height: AppSizes.authTitleTop),
          const Text(
            AppStrings.signIn,
            style: AppTextStyles.screenTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.signInTitleToLogo),
          Center(
            child: Image.asset(
              AppAssets.logo,
              width: AppSizes.signInLogoWidth,
              height: AppSizes.signInLogoHeight,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: AppSizes.signInLogoToPhone),
          CustomTextField(
            label: AppStrings.phoneLabel,
            hint: AppStrings.phoneHint,
            controller: controller.signInPhoneController,
            validator: Validators.phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSizes.signInFieldToLabel),
          Obx(
            () => CustomTextField(
              label: AppStrings.passwordLabel,
              hint: AppStrings.passwordHint,
              controller: controller.signInPasswordController,
              validator: Validators.password,
              isPassword: true,
              obscureText: controller.obscureSignInPassword.value,
              onToggleObscure: controller.toggleSignInPassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => controller.signIn(),
            ),
          ),
          const SizedBox(height: AppSizes.signInFieldToForgot),
          Align(
            alignment: Alignment.centerRight,
            child: LinkText(
              text: AppStrings.forgotPassword,
              onTap: controller.forgotPassword,
            ),
          ),
          const SizedBox(height: AppSizes.signInForgotToButton),
          Obx(
            () => CustomButton(
              text: AppStrings.signIn,
              isLoading: controller.isLoading.value,
              onPressed: controller.signIn,
            ),
          ),
        ],
      ),
    );
  }
}
