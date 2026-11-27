import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../models/payment_models.dart';
import '../utils/app_assets.dart';
import '../utils/app_constants.dart';
import '../utils/app_strings.dart';

/// TEMPORARY Figma sample orders for the Profile tabs, shown ONLY in a tab
/// that has no real Firestore orders (real orders always replace them).
/// Switch off with [AppConstants.showSampleOrders] = false.
///
/// Every sample: "Order ID #1947034", 05-12-2019, Expected Delivery 20
/// Mins, Items 3, Total Rs 1,500 = 3 x "Peri Peri Pizza Small" (Rs 500,
/// bigpizza.png), so Re-Order adds real cart items.
class SampleOrders {
  SampleOrders._();

  static const int count = 4;
  static const int orderId = 1947034;
  static final DateTime date = DateTime(2019, 12, 5);

  /// Same id as the Pizza category's first product, so a sample Re-Order
  /// merges with it in the cart.
  static const String productId = 'peri-peri-pizza-small-0';
  static const int price = 500;
  static const int quantity = 3;

  /// Tests can force the samples on / off; null = [AppConstants] flag.
  @visibleForTesting
  static bool? enabledOverride;

  static bool get enabled => enabledOverride ?? AppConstants.showSampleOrders;

  /// Separate instances (cards are keyed by object; all share one id).
  static List<OrderModel> _orders() => List.generate(
    count,
    (_) => OrderModel(
      orderId: orderId,
      items: const [
        OrderItem(
          name: AppStrings.periPeriPizzaSmall,
          price: price,
          quantity: quantity,
          image: AppAssets.bigPizza,
          productId: productId,
        ),
      ],
      itemsCount: quantity,
      subtotal: price * quantity,
      deliveryCharges: 0,
      total: price * quantity, // Rs 1,500 as in Figma
      address: '',
      instructions: '',
      paymentMethod: PaymentMethod.card.name,
      createdAt: date,
    ),
  );

  static final List<OrderModel> ongoing = List.unmodifiable(_orders());
  static final List<OrderModel> history = List.unmodifiable(_orders());

  static bool isSample(OrderModel order) =>
      ongoing.contains(order) || history.contains(order);
}
