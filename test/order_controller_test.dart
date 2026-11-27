import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/controllers/order_controller.dart';
import 'package:smart_canteen/controllers/payment_controller.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/catalog_service.dart';
import 'package:smart_canteen/utils/app_constants.dart';
import 'package:smart_canteen/utils/app_strings.dart';

import 'helpers/fakes.dart';

const _expectedAddress = 'Address Line 1, Lahore, Punjab, 54000, Pakistan';

/// Registers the controller (runs onInit → address prefill) and waits for
/// the fake Firestore read.
Future<OrderController> _order({CartController? cart}) async {
  final controller = Get.put(
    OrderController(
      cart ?? CartController(initialItems: CatalogService.demoCartItems()),
      FakeAuthService(),
      PaymentController(),
      FakeOrderService(),
      random: Random(7),
    ),
  );
  await controller.loadAddress();
  return controller;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  group('formatRs', () {
    test('thousands separators, no decimals', () {
      expect(OrderController.formatRs(0), 'Rs 0');
      expect(OrderController.formatRs(100), 'Rs 100');
      expect(OrderController.formatRs(999), 'Rs 999');
      expect(OrderController.formatRs(1500), 'Rs 1,500');
      expect(OrderController.formatRs(31000), 'Rs 31,000');
      expect(OrderController.formatRs(1234567), 'Rs 1,234,567');
      expect(OrderController.formatRs(-1500), 'Rs -1,500');
    });
  });

  group('OrderController', () {
    test('orderId is a fixed 7-digit number shown as #1234567', () async {
      final order = await _order();
      expect(order.orderId, inInclusiveRange(1000000, 9999999));
      expect(order.orderIdText, '#${order.orderId}');
      expect(order.orderIdText, matches(RegExp(r'^#\d{7}$')));
      expect(order.orderId, order.orderId); // stable
    });

    test('total = sum of line totals + delivery charges', () async {
      final cart = CartController(initialItems: CatalogService.demoCartItems());
      final order = await _order(cart: cart);
      expect(order.deliveryCharges, AppConstants.deliveryCharges);
      expect(order.itemsTotal, 3000); // 2 x (500 x 3)
      expect(order.total, 3000 + 100);

      cart.increment('noodle-ex-1');
      expect(order.total, 3500 + 100); // live with the cart
    });

    test('formatAddress skips empty parts', () {
      const user = UserModel(
        uid: 'u',
        fullName: 'A',
        phone: '+923001234567',
        addressLine: ' Street 5 ',
        city: 'Lahore',
        state: '',
        zipCode: '54000',
        country: ' ',
      );
      expect(OrderController.formatAddress(user), 'Street 5, Lahore, 54000');
    });

    test('prefills address and instructions from the user profile', () async {
      final order = await _order();
      expect(order.addressController.text, _expectedAddress);
      expect(
        order.instructionsController.text,
        'Please deliver the package to the following address: '
        '$_expectedAddress. Ensure that the recipient is available to '
        'receive the package and confirm delivery upon arrival.',
      );
      expect(
        order.instructionsController.text,
        AppStrings.deliveryInstructionsFor(_expectedAddress),
      );
    });

    test('instructions follow the address until the user edits them', () async {
      final order = await _order();
      order.addressController.text = 'House 1, Karachi';
      expect(
        order.instructionsController.text,
        OrderController.instructionsFor('House 1, Karachi'),
      );
      order.addressController.text = '';
      expect(order.instructionsController.text, isEmpty);

      // User types in the instructions box → no more syncing.
      order.instructionsController.text = 'Leave at the gate';
      order.onInstructionsChanged('Leave at the gate');
      expect(order.instructionsEdited, isTrue);
      order.addressController.text = 'House 2, Lahore';
      expect(order.instructionsController.text, 'Leave at the gate');
    });

    test('does not overwrite an address the user already typed', () async {
      final order = Get.put(
        OrderController(
          CartController(),
          FakeAuthService(),
          PaymentController(),
          FakeOrderService(),
        ),
      );
      order.addressController.text = 'Typed first';
      await order.loadAddress();
      expect(order.addressController.text, 'Typed first');
    });

    test(
      'continueToPayment with an empty address shows the error only',
      () async {
        final cart = CartController(
          initialItems: CatalogService.demoCartItems(),
        );
        final order = await _order(cart: cart);
        order.addressController.text = '   ';
        expect(order.continueToPayment(), isFalse);
        expect(order.addressError.value, AppStrings.addressRequired);
        expect(cart.items, hasLength(2)); // not cleared

        order.addressController.text = 'House 1';
        expect(order.addressError.value, isNull); // cleared while typing
      },
    );

    test('placeOrder only empties the cart', () async {
      final cart = CartController(initialItems: CatalogService.demoCartItems());
      final order = await _order(cart: cart);
      order.placeOrder();
      expect(cart.isEmpty, isTrue);
    });
  });
}
