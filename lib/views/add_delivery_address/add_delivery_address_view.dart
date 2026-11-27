import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/order_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/bottom_action_panel.dart';
import '../../widgets/box_text_field.dart';

/// Figma frame "Add Delivery Address". Figma tops: back button 60 (x 24,
/// 40 x 40, title left-aligned 11 after it) · address label 149 (x 46) ·
/// address box 171 (x 39, 80 high) · instructions label 273 · instructions
/// box 294 (150 high). Fixed bottom panel 119 high, Continue at Figma top
/// 713. The fields scroll with the keyboard open; the keyboard covers the
/// panel. No bottom nav.
class AddDeliveryAddressView extends GetView<OrderController> {
  const AddDeliveryAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            bottom: AppSizes.adScrollBottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.adTopBarTop),
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSizes.adBackLeft,
                  right: AppSizes.screenPaddingH,
                ),
                child: BackTitleBar(
                  title: AppStrings.addDeliveryAddress,
                  onBack: controller.goBack,
                  buttonSize: AppSizes.orderBackButtonSize,
                  centerTitle: false,
                  titleStyle: AppTextStyles.appBarTitleLeft,
                ),
              ),
              const SizedBox(height: AppSizes.adTopBarToLabel),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPaddingH,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _BoxLabel(AppStrings.addDeliveryAddress),
                    const SizedBox(height: AppSizes.adAddressLabelToBox),
                    Obx(
                      () => BoxTextField(
                        controller: controller.addressController,
                        height: AppSizes.adAddressBoxHeight,
                        hasError: controller.addressError.value != null,
                      ),
                    ),
                    // The error sits inside the Figma gap, so nothing moves.
                    SizedBox(
                      height: AppSizes.adAddressBoxToLabel,
                      child: Obx(() {
                        final error = controller.addressError.value;
                        if (error == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(
                            left: AppSizes.adLabelInset,
                            top: AppSizes.adErrorTop,
                          ),
                          child: Text(
                            error,
                            style: AppTextStyles.fieldError,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }),
                    ),
                    const _BoxLabel(AppStrings.deliveryInstructions),
                    const SizedBox(height: AppSizes.adInstructionsLabelToBox),
                    BoxTextField(
                      controller: controller.instructionsController,
                      height: AppSizes.adInstructionsBoxHeight,
                      textAlign: TextAlign.justify,
                      onChanged: controller.onInstructionsChanged,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Figma: this screen's panel is 119 high (button at 713).
      bottomNavigationBar: BottomActionPanel(
        text: AppStrings.continueText,
        onPressed: controller.continueToPayment,
        height: AppSizes.adPanelHeight,
        buttonTop: AppSizes.adPanelButtonTop,
      ),
    );
  }
}

/// Box label (Poppins 400 12 #9AA0A6), 7 inside the box's left edge.
class _BoxLabel extends StatelessWidget {
  const _BoxLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSizes.adLabelInset),
      child: Text(
        text,
        style: AppTextStyles.deliveryLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
