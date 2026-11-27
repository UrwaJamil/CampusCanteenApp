import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/address_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/address_card.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/bottom_button_bar.dart';

/// Figma title "Address". Back 53 · first card 118 (25 from the sides, 20
/// apart) · "Add New Address" 720. Live list from Firestore.
class AddressView extends GetView<AddressController> {
  const AddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.stTopBarTop),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.stBackLeft,
              ),
              child: BackTitleBar(
                title: AppStrings.address,
                onBack: controller.goBack,
                buttonSize: AppSizes.orderBackButtonSize,
              ),
            ),
            Expanded(
              child: Obx(() {
                if (!controller.isLoaded.value) return const SizedBox.shrink();
                final list = controller.addresses;
                if (list.isEmpty) {
                  return const Center(
                    child: Text(
                      AppStrings.noSavedAddresses,
                      style: AppTextStyles.emptyState,
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.adrPaddingH,
                    AppSizes.adrTopBarToList,
                    AppSizes.adrPaddingH,
                    AppSizes.adrListBottomPadding,
                  ),
                  itemCount: list.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSizes.adrCardGap),
                  itemBuilder: (_, i) => AddressCard(
                    key: ValueKey(list[i].id),
                    address: list[i],
                    onEdit: () => controller.edit(list[i]),
                    onDelete: () => controller.delete(list[i]),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomButtonBar(
        text: AppStrings.addNewAddress,
        onPressed: controller.addNew,
      ),
    );
  }
}
