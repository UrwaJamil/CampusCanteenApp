import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/deal_form_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/form_button_bar.dart';
import '../../widgets/menu_photo_box.dart';
import '../../widgets/menu_text_field.dart';
import '../../widgets/select_field.dart';

/// Figma "Create a Deal" (edit mode: "Edit Deal" + Update + Delete Deal).
/// Same frame as Add New Menu: top bar (assumed top 56), subtitle, then
/// fields (sides 22): Title, Upload Photo (92 high), Select Items, Set
/// Price, Discount. "Create" / "Update" in the fixed bottom bar (top 714,
/// sides 16, 46 high).
class CreateDealView extends GetView<DealFormController> {
  const CreateDealView({super.key});

  @override
  Widget build(BuildContext context) {
    final edit = controller.isEdit;
    return Scaffold(
      bottomNavigationBar: FormButtonBar(
        buttonKey: const ValueKey('deal-save-button'),
        deleteKey: const ValueKey('deal-delete-button'),
        text: edit ? AppStrings.update : AppStrings.create,
        onPressed: controller.save,
        deleteText: edit ? AppStrings.deleteDeal : null,
        onDelete: controller.deleteDeal,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.menuFormTopBarTop),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.menuFormBackLeft,
              ),
              child: BackTitleBar(
                title: edit ? AppStrings.editDealTitle : AppStrings.createADeal,
                buttonSize: AppSizes.adminMenuButtonSize,
                onBack: controller.goBack,
              ),
            ),
            const Expanded(child: _Form()),
          ],
        ),
      ),
    );
  }
}

class _Form extends GetView<DealFormController> {
  const _Form();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.menuFormPaddingH,
        AppSizes.menuFormBarToSubtitle,
        AppSizes.menuFormPaddingH,
        AppSizes.menuFieldsBottom,
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.menuFormSubtitleMaxWidth,
                ),
                child: const Text(
                  AppStrings.menuSubtitle,
                  style: AppTextStyles.menuSubtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.dealFormSubtitleToFields),
            MenuTextField(
              key: const ValueKey('deal-title-field'),
              label: AppStrings.titleLabel,
              hint: AppStrings.dealTitleHint,
              controller: controller.titleController,
              validator: Validators.required(AppStrings.titleLabel),
            ),
            const SizedBox(height: AppSizes.menuFieldGroupGap),
            Obx(
              () => MenuPhotoBox(
                key: const ValueKey('deal-photo-box'),
                height: AppSizes.dealPhotoHeight,
                imageBase64: controller.imageBase64.value,
                imageAsset: controller.imageAsset,
                onTap: controller.pickPhoto,
              ),
            ),
            const SizedBox(height: AppSizes.menuFieldGroupGap),
            Obx(() {
              final text = controller.selectedText;
              return SelectField(
                key: const ValueKey('deal-items-field'),
                label: AppStrings.selectItems,
                hint: AppStrings.selectOne,
                value: text.isEmpty ? null : text,
                errorText: controller.itemsError.value,
                onTap: controller.openItemPicker,
              );
            }),
            const SizedBox(height: AppSizes.menuFieldGroupGap),
            MenuTextField(
              key: const ValueKey('deal-price-field'),
              label: AppStrings.setPrice,
              hint: AppStrings.priceHint,
              controller: controller.priceController,
              validator: Validators.menuPrice,
              digitsOnly: true,
            ),
            const SizedBox(height: AppSizes.menuFieldGroupGap),
            MenuTextField(
              key: const ValueKey('deal-discount-field'),
              label: AppStrings.discountLabel,
              hint: AppStrings.priceHint,
              controller: controller.discountController,
              validator: controller.validateDiscount,
              digitsOnly: true,
              last: true,
            ),
          ],
        ),
      ),
    );
  }
}
