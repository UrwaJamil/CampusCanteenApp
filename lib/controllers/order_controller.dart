import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/payment_models.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/order_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import 'cart_controller.dart';
import 'payment_controller.dart';

/// Order flow: Order Summary → Add Delivery Address → Payment Methods →
/// Pay & Confirm. One instance is shared by these screens (created when
/// Order Summary opens, kept while it is on the stack).
class OrderController extends GetxController {
  OrderController(
    this._cart,
    this._auth,
    this._payment,
    this._orders, {
    Random? random,
    this._location,
  }) : orderId =
           AppConstants.orderIdMin +
           (random ?? Random()).nextInt(AppConstants.orderIdRange);

  final CartController _cart;
  final AuthService _auth;
  final PaymentController _payment;
  final OrderService _orders;

  /// Optional: without it orders are saved without a delivery location.
  final LocationService? _location;

  /// Random 7-digit id, generated once per summary.
  final int orderId;

  /// "#1947034".
  String get orderIdText => AppStrings.orderIdValue(orderId);

  // ───────── Summary ─────────

  /// Live cart lines (read inside Obx).
  List<CartItem> get items => _cart.items;

  int get deliveryCharges => AppConstants.deliveryCharges;

  int get itemsTotal => _cart.totalPrice;

  /// Sum of line totals + delivery charges.
  int get total => itemsTotal + deliveryCharges;

  /// "Rs 1,500" (see [Formatters.rupees]).
  static String formatRs(int amount) => Formatters.rupees(amount);

  void goBack() => Get.back();

  void continueToAddress() => Get.toNamed(AppRoutes.addDeliveryAddress);

  // ───────── Delivery address ─────────

  final addressController = TextEditingController();
  final instructionsController = TextEditingController();

  /// Red error under the address box (null = none).
  final addressError = RxnString();

  /// Once the user types in the instructions box, stop overwriting it.
  bool _instructionsEdited = false;
  bool get instructionsEdited => _instructionsEdited;

  /// "addressLine, city, state, zipCode, country" from [user], empty parts
  /// skipped.
  static String formatAddress(UserModel user) => [
    user.addressLine,
    user.city,
    user.state,
    user.zipCode,
    user.country,
  ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(', ');

  /// Default instructions for [address]; empty when there is no address.
  static String instructionsFor(String address) {
    final a = address.trim();
    return a.isEmpty ? '' : AppStrings.deliveryInstructionsFor(a);
  }

  @override
  void onInit() {
    super.onInit();
    addressController.addListener(_onAddressChanged);
    loadAddress();
  }

  /// Prefills the address from the signed-in user's Firestore profile
  /// (only if the user hasn't typed one yet) and preselects the user's
  /// default payment method (Settings → Payment Method).
  Future<void> loadAddress() async {
    final uid = _auth.currentUid;
    if (uid == null) return;
    try {
      final user = await _auth.getUserData(uid);
      if (user == null) return;
      _customerName = user.fullName;
      _customerPhone = user.phone;
      _payment.preselectDefault(user.defaultPaymentMethod);
      if (addressController.text.trim().isNotEmpty) return;
      addressController.text = formatAddress(user);
    } catch (_) {
      // No prefill; the user types the address / picks a method.
    }
  }

  void _onAddressChanged() {
    if (addressError.value != null &&
        addressController.text.trim().isNotEmpty) {
      addressError.value = null;
    }
    if (_instructionsEdited) return;
    final text = instructionsFor(addressController.text);
    if (instructionsController.text != text) {
      instructionsController.text = text;
    }
  }

  /// Wired to the instructions box's onChanged (user typing only;
  /// programmatic updates don't call it).
  void onInstructionsChanged(String _) => _instructionsEdited = true;

  /// Add Delivery Address "Continue": red error if the address is empty,
  /// otherwise open Payment Methods. Returns whether the address is valid.
  bool continueToPayment() {
    if (addressController.text.trim().isEmpty) {
      addressError.value = AppStrings.addressRequired;
      return false;
    }
    Get.toNamed(AppRoutes.paymentMethods);
    return true;
  }

  // ───────── Payment ─────────

  /// Saved with the order for the admin Order Summary (from the profile).
  String _customerName = '';
  String _customerPhone = '';

  /// True while the order is being saved (Pay & Confirm shows a spinner).
  final isPlacing = false.obs;

  /// The order exactly as it is saved: current cart lines, totals, address,
  /// instructions and the payment method NAME (never card data).
  OrderModel buildOrder(PaymentMethod method) => OrderModel.fromCart(
    orderId: orderId,
    cartItems: _cart.items,
    deliveryCharges: deliveryCharges,
    address: addressController.text.trim(),
    instructions: instructionsController.text.trim(),
    paymentMethod: method.name,
    customerName: _customerName,
    customerPhone: _customerPhone,
  );

  /// Payment Methods "Pay & Confirm": needs a selected method; then SAVES
  /// the order to users/{uid}/orders/{orderId} (before clearing the cart),
  /// and shows Payment Successful (no way back into the flow). If saving
  /// fails, a red snackbar is shown and the cart is kept so the user can
  /// retry (same order id, so a retry overwrites instead of duplicating).
  Future<void> payAndConfirm() async {
    final method = _payment.selected.value;
    if (method == null) {
      Get.snackbar(
        AppStrings.selectPaymentMethod,
        AppStrings.selectPaymentMethodMessage,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (isPlacing.value) return;
    final uid = _auth.currentUid;
    if (uid == null) {
      Get.offAllNamed(AppRoutes.signIn);
      return;
    }
    isPlacing.value = true;
    try {
      // Delivery location for Track Order: asks permission once; null if
      // refused / unavailable (Track Order then uses the live location).
      final location = (await _location?.currentLocation())?.position;
      await _orders.saveOrder(uid, buildOrder(method).withDelivery(location));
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
      isPlacing.value = false;
    }
    placeOrder();
    _payment.resetSelection();
    Get.offAllNamed(AppRoutes.paymentSuccessful);
  }

  /// After the order is saved: empties the cart. No real payment is
  /// processed (demo).
  void placeOrder() => _cart.clear();

  @override
  void onClose() {
    addressController.removeListener(_onAddressChanged);
    addressController.dispose();
    instructionsController.dispose();
    super.onClose();
  }
}
