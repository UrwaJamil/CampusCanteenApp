import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/order_controller.dart';
import '../../controllers/payment_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../models/payment_models.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/bottom_action_panel.dart';
import '../../widgets/bottom_button_bar.dart';
import '../../widgets/link_text.dart';
import '../../widgets/payment_option_box.dart';

/// Figma "Payment methods". Figma tops: back button 58 (x 24, 40 x 40,
/// title left-aligned 10 after it) · "Credit & Debit Card" 127 · card row
/// 159 (50 high) · "More Payment Options" 235 · options group 268 (3 rows
/// of 47 + 1px dividers). Everything 24 from the sides. No bottom nav.
///
/// Two modes, from the route arguments:
/// - checkout (default): BottomActionPanel "Pay & Confirm" (button 714).
/// - settings (`{'fromSettings': true}`, from Settings → Payment Method):
///   every row shows yellowforward.png (16, 14 from the right) and a plain
///   "Proceed to Payment" button (left/right 25, 46 high, Figma top 733)
///   saves the default method.
class PaymentMethodsView extends GetView<PaymentController> {
  const PaymentMethodsView({super.key});

  /// Read from THIS route's settings (Get.arguments changes when Add Card
  /// is pushed on top).
  static bool isSettingsMode(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    return args is Map &&
        args[SettingsController.paymentFromSettingsArg] == true;
  }

  @override
  Widget build(BuildContext context) {
    final fromSettings = isSettingsMode(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.pmPaddingH,
            0,
            AppSizes.pmPaddingH,
            AppSizes.pmScrollBottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.pmTopBarTop),
              BackTitleBar(
                title: AppStrings.paymentMethods,
                onBack: controller.goBack,
                buttonSize: AppSizes.orderBackButtonSize,
                centerTitle: false,
                titleStyle: AppTextStyles.appBarTitleLeft,
                titleGap: AppSizes.pmTitleGap,
              ),
              const SizedBox(height: AppSizes.pmTopBarToCardHeading),
              const Text(
                AppStrings.creditDebitCard,
                style: AppTextStyles.paymentHeading,
              ),
              const SizedBox(height: AppSizes.pmCardHeadingToRow),
              _CardRow(chevron: fromSettings),
              const SizedBox(height: AppSizes.pmCardRowToMoreHeading),
              const Text(
                AppStrings.morePaymentOptions,
                style: AppTextStyles.paymentHeading,
              ),
              const SizedBox(height: AppSizes.pmMoreHeadingToGroup),
              _OptionsGroup(chevron: fromSettings),
            ],
          ),
        ),
      ),
      bottomNavigationBar: fromSettings
          ? Obx(
              () => BottomButtonBar(
                text: AppStrings.proceedToPayment,
                onPressed: controller.saveDefaultAndProceed,
                height: AppSizes.pmSettingsBarHeight,
                isLoading: controller.isSavingDefault.value,
              ),
            )
          : Obx(() {
              final order = Get.find<OrderController>();
              return BottomActionPanel(
                text: AppStrings.payAndConfirm,
                onPressed: order.payAndConfirm,
                isLoading: order.isPlacing.value,
              );
            }),
    );
  }
}

/// "Add Card" (no card yet → opens Add Card) or "Card **** 1234" +
/// "Change" (tap = select; selected = teal border + check).
class _CardRow extends GetView<PaymentController> {
  const _CardRow({required this.chevron});

  final bool chevron;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final card = controller.savedCard.value;
      final selected =
          card != null && controller.isSelected(PaymentMethod.card);
      return PaymentOptionBox(
        selected: selected,
        child: PaymentOptionRow(
          icon: AppAssets.iconCard,
          label: card == null
              ? AppStrings.addCard
              : AppStrings.savedCardLabel(card.last4),
          height: AppSizes.pmCardRowHeight,
          iconLeft: AppSizes.pmCardIconLeft,
          labelLeft: AppSizes.pmCardLabelLeft,
          selected: selected,
          selectedTextTeal: false,
          chevron: chevron,
          onTap: controller.onCardRowTap,
          trailing: card == null
              ? null
              : LinkText(
                  text: AppStrings.change,
                  onTap: controller.openAddCard,
                  style: AppTextStyles.changeLink,
                ),
        ),
      );
    });
  }
}

/// Paypal / Apple Pay / Google Pay in one box, 1px #EEEEEE dividers.
class _OptionsGroup extends GetView<PaymentController> {
  const _OptionsGroup({required this.chevron});

  final bool chevron;

  static const _options = [
    (PaymentMethod.paypal, AppAssets.iconPaypal, AppStrings.paypal),
    (PaymentMethod.applePay, AppAssets.iconApple, AppStrings.applePay),
    (PaymentMethod.googlePay, AppAssets.iconGoogle, AppStrings.googlePay),
  ];

  @override
  Widget build(BuildContext context) {
    return PaymentOptionBox(
      child: Obx(
        () => Column(
          children: [
            for (var i = 0; i < _options.length; i++) ...[
              if (i > 0)
                const ColoredBox(
                  color: AppColors.paymentDivider,
                  child: SizedBox(
                    height: AppSizes.pmDividerHeight,
                    width: double.infinity,
                  ),
                ),
              PaymentOptionRow(
                icon: _options[i].$2,
                label: _options[i].$3,
                height: AppSizes.pmGroupRowHeight,
                iconLeft: AppSizes.pmGroupIconLeft,
                labelLeft: AppSizes.pmGroupLabelLeft,
                selected: controller.isSelected(_options[i].$1),
                chevron: chevron,
                onTap: () => controller.select(_options[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
