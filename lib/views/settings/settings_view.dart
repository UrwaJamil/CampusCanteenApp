import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/settings_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_icons.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/settings_row.dart';

/// Figma "profile (1/3)" = Settings (gear on Profile). Back 40 at x 23,
/// Figma top 53; rows 62 high from Figma top 104 (first row centre 135),
/// 25 from the sides. No bottom nav.
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key, this.admin = false});

  /// Admin drawer "Setting": only Change Password, Delete Account and Log
  /// Out (no Payment Method / Address).
  final bool admin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.stTopBarTop),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.stBackLeft,
                ),
                child: BackTitleBar(
                  title: AppStrings.settings,
                  onBack: controller.goBack,
                  buttonSize: AppSizes.orderBackButtonSize,
                ),
              ),
              const SizedBox(height: AppSizes.stTopBarToRows),
              Obx(
                () => AbsorbPointer(
                  absorbing: controller.isBusy.value,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.stRowPaddingH,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!admin)
                          SettingsRow(
                            icon: AppAssets.iconPaymentFile,
                            label: AppStrings.paymentMethod,
                            chevron: true,
                            onTap: controller.openPaymentMethods,
                          ),
                        SettingsRow(
                          icon: AppAssets.iconLock,
                          label: AppStrings.changePassword,
                          chevron: true,
                          onTap: controller.openPasswordManager,
                        ),
                        if (!admin)
                          SettingsRow(
                            icon: AppAssets.iconLocation,
                            label: AppStrings.address,
                            onTap: controller.openAddress,
                          ),
                        SettingsRow(
                          icon: AppAssets.iconDeleteAccount,
                          label: AppStrings.deleteAccount,
                          onTap: controller.deleteAccount,
                        ),
                        SettingsRow(
                          materialIcon: AppIcons.logout,
                          label: AppStrings.logOut,
                          divider: false,
                          onTap: controller.logOut,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Obx(
                () => controller.isBusy.value
                    ? const Padding(
                        padding: EdgeInsets.only(top: AppSizes.sectionSpacing),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
