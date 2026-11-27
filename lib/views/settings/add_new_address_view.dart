import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/add_new_address_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/bottom_button_bar.dart';
import '../../widgets/custom_text_field.dart';

/// Figma title "Add New Address" ("Edit Address" in edit mode). Figma
/// tops: back 53 · Type label 139 / field 156 · Address 219 / 236 ·
/// City | State 291 · Zip Code | Country 345 · Save 720. Padding 38;
/// fields stretch; scrolls with the keyboard.
class AddNewAddressView extends GetView<AddNewAddressController> {
  const AddNewAddressView({super.key});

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
                    title: controller.title,
                    onBack: controller.goBack,
                    buttonSize: AppSizes.orderBackButtonSize,
                  ),
                ),
                const SizedBox(height: AppSizes.anTopBarToFirstLabel),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.anPaddingH,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _LabelledField(
                        label: AppStrings.typeLabel,
                        hint: AppStrings.typeHint,
                        controller: controller.typeController,
                        validator: Validators.required(AppStrings.typeLabel),
                      ),
                      const SizedBox(height: AppSizes.anTypeToAddressLabel),
                      _LabelledField(
                        label: AppStrings.addressLabel,
                        hint: AppStrings.addressHint,
                        controller: controller.addressLineController,
                        validator: Validators.required(AppStrings.addressLabel),
                        keyboardType: TextInputType.streetAddress,
                      ),
                      const SizedBox(height: AppSizes.anAddressToCityRow),
                      _HalfRow(
                        left: CustomTextField(
                          hint: AppStrings.cityHint,
                          controller: controller.cityController,
                          validator: Validators.required(AppStrings.cityLabel),
                          textInputAction: TextInputAction.next,
                        ),
                        right: CustomTextField(
                          hint: AppStrings.stateHint,
                          controller: controller.stateController,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(height: AppSizes.anCityToZipRow),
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
      bottomNavigationBar: Obx(
        () => BottomButtonBar(
          text: AppStrings.save,
          onPressed: controller.save,
          isLoading: controller.isSaving.value,
        ),
      ),
    );
  }
}

/// CustomTextField with the Add New Address label (Poppins 10 #9AA0A6,
/// 12 box, inset 8, 5 above the field).
class _LabelledField extends StatelessWidget {
  const _LabelledField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: label,
      hint: hint,
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      labelStyle: AppTextStyles.addressFieldLabel,
      labelHeight: AppSizes.anLabelHeight,
      labelInset: AppSizes.anLabelInset,
      labelGap: AppSizes.anLabelGap,
    );
  }
}

/// Two half-width fields (no labels), 19 apart.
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
        const SizedBox(width: AppSizes.anHalfGap),
        Expanded(child: right),
      ],
    );
  }
}
