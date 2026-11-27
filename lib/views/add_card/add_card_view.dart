import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controllers/payment_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/input_formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/bottom_action_panel.dart';
import '../../widgets/circle_close_button.dart';
import '../../widgets/custom_text_field.dart';

/// Figma "Add Card".
/// - Top bar: 42px #EEEEEE close circle at x 26 (Figma top 50), "Add Card"
///   20 after it, vertically centred.
/// - Form: symmetric 40 padding, so fields stretch to the padded width and
///   both margins are always equal. Every field is the shared
///   CustomTextField (48 high) with its label above it: 12px label box, 8
///   from the field edge, 6 above the field. First label 24 below the top
///   bar, then 16 from each field's bottom to the next label.
/// - Expire Date / CVV: Row of two Expanded (18 gap), each label + field.
/// - BottomActionPanel "Add New Card" (Figma button top 714).
///
/// SECURITY: leaving this screen in any way wipes the form (PopScope →
/// PaymentController.clearCardForm), so the card number / CVV never stay
/// in memory.
class AddCardView extends GetView<PaymentController> {
  const AddCardView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) controller.clearCardForm();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
              bottom: AppSizes.acScrollBottomPadding,
            ),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSizes.acTopBarTop),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppSizes.acCloseLeft,
                      right: AppSizes.acPaddingH,
                    ),
                    child: Row(
                      children: [
                        CircleCloseButton(onTap: controller.goBack),
                        const SizedBox(width: AppSizes.acCloseToTitle),
                        const Expanded(
                          child: Text(
                            AppStrings.addCard,
                            style: AppTextStyles.appBarTitleLeft,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.acTopBarToFirstLabel),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.acPaddingH,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _CardField(
                          label: AppStrings.cardHolderName,
                          hint: AppStrings.enterName,
                          controller: controller.holderController,
                          validator: Validators.cardHolder,
                          keyboardType: TextInputType.name,
                        ),
                        const SizedBox(height: AppSizes.acFieldToNextLabel),
                        _CardField(
                          label: AppStrings.cardNumber,
                          hint: AppStrings.cardNumberHint,
                          controller: controller.numberController,
                          validator: Validators.cardNumber,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [CardNumberInputFormatter()],
                        ),
                        const SizedBox(height: AppSizes.acFieldToNextLabel),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _CardField(
                                label: AppStrings.expireDate,
                                hint: AppStrings.expiryHint,
                                controller: controller.expiryController,
                                validator: Validators.expiry,
                                keyboardType: TextInputType.number,
                                inputFormatters: const [
                                  ExpiryDateInputFormatter(),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSizes.acHalfGap),
                            Expanded(
                              child: _CardField(
                                label: AppStrings.cvv,
                                hint: AppStrings.cvvHint,
                                controller: controller.cvvController,
                                validator: Validators.cvv,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                hideText: true,
                                inputFormatters: CvvInputFormatters.all,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomActionPanel(
          text: AppStrings.addNewCard,
          onPressed: controller.onAddNewCard,
        ),
      ),
    );
  }
}

/// CustomTextField with the Add Card label spacing (12px label box, inset
/// 8, gap 6, `cardFieldLabel`), so all four fields stay identical.
class _CardField extends StatelessWidget {
  const _CardField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    required this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.hideText = false,
    this.inputFormatters,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool hideText;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: label,
      hint: hint,
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      hideText: hideText,
      inputFormatters: inputFormatters,
      labelStyle: AppTextStyles.cardFieldLabel,
      labelHeight: AppSizes.acLabelHeight,
      labelInset: AppSizes.acLabelInset,
      labelGap: AppSizes.acLabelGap,
    );
  }
}
