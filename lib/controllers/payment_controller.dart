import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/payment_models.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../utils/validators.dart';
import 'cart_controller.dart';

/// App-wide payment state (registered once in AppBinding, permanent, like
/// CartController): selected method, the saved card, and the Add Card form.
///
/// DEMO ONLY: no real payment processing.
/// SECURITY: the full card number and CVV exist only inside the Add Card
/// text fields while the user types. [saveCard] keeps holder name, last 4
/// digits and expiry, then wipes the form; leaving Add Card in any other way
/// also wipes it ([clearCardForm], called from the view's PopScope).
/// Nothing card-related is logged or sent to Firestore.
class PaymentController extends GetxController {
  final selected = Rxn<PaymentMethod>();
  final savedCard = Rxn<SavedCard>();

  // ───────── Add Card form ─────────
  /// A new key every time the form is cleared, so a re-opened Add Card
  /// screen never reuses the old Form state.
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final holderController = TextEditingController();
  final numberController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();

  // ───────── Payment Methods ─────────

  bool isSelected(PaymentMethod method) => selected.value == method;

  void select(PaymentMethod method) => selected.value = method;

  /// Card row: select the saved card, or add one if there is none yet.
  void onCardRowTap() {
    if (savedCard.value == null) {
      openAddCard();
    } else {
      select(PaymentMethod.card);
    }
  }

  void openAddCard() {
    clearCardForm();
    Get.toNamed(AppRoutes.addCard);
  }

  /// After a successful payment the next order starts with no selection
  /// (the default method is preselected again at the next checkout).
  void resetSelection() => selected.value = null;

  // ───────── Default method (Settings → Payment Method) ─────────

  /// The user's default method; mirrors users/{uid}.defaultPaymentMethod.
  final defaultMethod = Rxn<PaymentMethod>();
  final isSavingDefault = false.obs;

  /// Enum NAME → method ('' / unknown → null).
  static PaymentMethod? parseMethod(String name) {
    for (final m in PaymentMethod.values) {
      if (m.name == name) return m;
    }
    return null;
  }

  /// Display name of [method] ("Paypal", "Card", ...).
  static String labelFor(PaymentMethod method) => switch (method) {
    PaymentMethod.card => AppStrings.cardMethod,
    PaymentMethod.paypal => AppStrings.paypal,
    PaymentMethod.applePay => AppStrings.applePay,
    PaymentMethod.googlePay => AppStrings.googlePay,
  };

  /// Checkout: preselect the default (this session's choice, else
  /// [storedName] from the user doc) if nothing is selected yet. The card
  /// can only be preselected while a card is saved in this session.
  void preselectDefault(String storedName) {
    defaultMethod.value ??= parseMethod(storedName);
    final method = defaultMethod.value;
    if (method == null || selected.value != null) return;
    if (method == PaymentMethod.card && savedCard.value == null) return;
    select(method);
  }

  /// Settings mode "Proceed to Payment": saves the selected method as the
  /// default (users/{uid}.defaultPaymentMethod = enum name only), then
  /// opens Order Summary if the cart has items, otherwise confirms and
  /// goes back. Services are looked up here because this controller is
  /// permanent and created before them (AppBinding).
  Future<void> saveDefaultAndProceed() async {
    final method = selected.value;
    if (method == null) {
      Get.snackbar(
        AppStrings.selectPaymentMethod,
        AppStrings.selectPaymentMethodMessage,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (isSavingDefault.value) return;
    final uid = Get.find<AuthService>().currentUid;
    if (uid == null) return;
    isSavingDefault.value = true;
    try {
      await Get.find<ProfileService>().updateDefaultPaymentMethod(
        uid,
        method.name,
      );
    } on AuthFailure catch (e) {
      Get.snackbar(
        AppStrings.errorTitle,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
      return;
    } finally {
      isSavingDefault.value = false;
    }
    defaultMethod.value = method;
    if (Get.find<CartController>().items.isNotEmpty) {
      Get.toNamed(AppRoutes.orderSummary);
      return;
    }
    Get.back();
    Get.snackbar(
      AppStrings.defaultPaymentSaved,
      AppStrings.defaultPaymentSavedMessage(labelFor(method)),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // ───────── Add Card ─────────

  /// Validates every field (shows errors), saves and closes on success.
  void onAddNewCard() {
    formKey.currentState?.validate();
    if (saveCard()) Get.back();
  }

  /// Validates the form values; if valid, keeps only holder name, last 4
  /// and expiry, selects the card and wipes the form. Returns success.
  bool saveCard() {
    final holder = holderController.text.trim();
    final digits = numberController.text.replaceAll(' ', '');
    final expiry = expiryController.text.trim();
    final valid = [
      Validators.cardHolder(holder),
      Validators.cardNumber(digits),
      Validators.expiry(expiry),
      Validators.cvv(cvvController.text),
    ].every((error) => error == null);
    if (!valid) return false;

    savedCard.value = SavedCard(
      holderName: holder,
      last4: digits.substring(digits.length - 4),
      expiry: expiry,
    );
    selected.value = PaymentMethod.card;
    clearCardForm();
    return true;
  }

  /// Wipes every Add Card field (number and CVV included) and resets the
  /// form key.
  void clearCardForm() {
    holderController.clear();
    numberController.clear();
    expiryController.clear();
    cvvController.clear();
    formKey = GlobalKey<FormState>();
  }

  /// Payment Methods back button / Add Card close button.
  void goBack() => Get.back();

  // ───────── Payment Successful ─────────

  void backToHome() => Get.offAllNamed(AppRoutes.home);

  @override
  void onClose() {
    holderController.dispose();
    numberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.onClose();
  }
}
