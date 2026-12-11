import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/add_new_menu_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/form_button_bar.dart';
import '../../widgets/menu_photo_box.dart';
import '../../widgets/menu_text_field.dart';
import '../../widgets/select_field.dart';

/// Figma "Add New Menu" (and "Edit Menu" with Update + Delete Item).
///
/// Top bar (assumed top 56): back 40 at left 23, title centred (Poppins
/// 500 16). Subtitle 8 below (400 10 #9AA0A6, centred, max 180 wide).
/// Upload Photo box 24 below (sides 22, 160 high). Fields (sides 22, 14
/// between groups): Title, Category (picker), Set Price, Discount. The
/// "Add" / "Update" button sits in a fixed bottom bar (button top 714,
/// sides 16, 46 high); in edit mode "Delete Item" sits below it. The form
/// scrolls with the keyboard (which covers the bar).
class AddNewMenuView extends GetView<AddNewMenuController> {
  const AddNewMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final edit = controller.isEdit;
    return Scaffold(
      bottomNavigationBar: Obx(
        () => FormButtonBar(
          buttonKey: const ValueKey('menu-save-button'),
          deleteKey: const ValueKey('menu-delete-button'),
          text: edit ? AppStrings.update : AppStrings.add,
          onPressed: controller.save,
          isLoading: controller.isSaving.value,
          deleteText: edit ? AppStrings.deleteItem : null,
          onDelete: controller.deleteItem,
        ),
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
                title: edit ? AppStrings.editMenu : AppStrings.addNewMenu,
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

class _Form extends GetView<AddNewMenuController> {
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
            const SizedBox(height: AppSizes.menuFormSubtitleToPhoto),
            Obx(
              () => MenuPhotoBox(
                key: const ValueKey('menu-photo-box'),
                imageBase64: controller.imageBase64.value,
                imageAsset: controller.imageAsset,
                onTap: controller.pickPhoto,
              ),
            ),
            const SizedBox(height: AppSizes.menuPhotoToFields),
            MenuTextField(
              key: const ValueKey('menu-title-field'),
              label: AppStrings.titleLabel,
              hint: AppStrings.productNameHint,
              controller: controller.titleController,
              validator: Validators.required(AppStrings.titleLabel),
            ),
            const SizedBox(height: AppSizes.menuFieldGroupGap),
            Obx(
              () => SelectField(
                key: const ValueKey('menu-category-field'),
                label: AppStrings.categoryLabel,
                hint: AppStrings.selectOne,
                value: controller.selectedCategory?.name,
                errorText: controller.categoryError.value,
                onTap: controller.openCategoryPicker,
              ),
            ),
            const SizedBox(height: AppSizes.menuFieldGroupGap),
            MenuTextField(
              key: const ValueKey('menu-price-field'),
              label: AppStrings.setPrice,
              hint: AppStrings.priceHint,
              controller: controller.priceController,
              validator: Validators.menuPrice,
              digitsOnly: true,
            ),
            const SizedBox(height: AppSizes.menuFieldGroupGap),
            MenuTextField(
              key: const ValueKey('menu-discount-field'),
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
