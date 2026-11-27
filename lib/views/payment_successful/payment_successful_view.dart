import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/payment_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/bottom_action_panel.dart';

/// Figma "Payment Successfull". White, no app bar, no bottom nav.
/// Figma tops: illustration 234 (224 x 208, centred) · "Congratulations!"
/// 480 · subtitle 530. BottomActionPanel "Back To Home" (button top 714).
/// The system back button also goes Home (PopScope).
class PaymentSuccessfulView extends GetView<PaymentController> {
  const PaymentSuccessfulView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.backToHome();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.psPaddingH,
              0,
              AppSizes.psPaddingH,
              AppSizes.psScrollBottomPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSizes.psImageTopInSafeArea),
                Center(
                  child: Image.asset(
                    AppAssets.congratulations,
                    width: AppSizes.psImageWidth,
                    height: AppSizes.psImageHeight,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: AppSizes.psImageToTitle),
                const Text(
                  AppStrings.congratulations,
                  style: AppTextStyles.successTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.psTitleToSubtitle),
                const Text(
                  AppStrings.paymentSuccessMessage,
                  style: AppTextStyles.successSubtitle,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomActionPanel(
          text: AppStrings.backToHome,
          onPressed: controller.backToHome,
        ),
      ),
    );
  }
}
