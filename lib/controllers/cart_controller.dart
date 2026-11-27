import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../utils/app_strings.dart';

/// App-wide cart. Registered once by AppBinding with
/// `Get.put(..., permanent: true)` so it survives navigation.
class CartController extends GetxController {
  CartController({List<CartItem> initialItems = const []})
    : items = List<CartItem>.of(initialItems).obs;

  final RxList<CartItem> items;

  bool get isEmpty => items.isEmpty;

  /// Sum of all quantities.
  int get totalItems => items.fold(0, (sum, i) => sum + i.quantity);

  /// Sum of price x quantity.
  int get totalPrice => items.fold(0, (sum, i) => sum + i.lineTotal);

  int _indexOf(String id) => items.indexWhere((i) => i.id == id);

  /// Adds [quantity] of [product]; the same product merges into one line.
  void addItem(ProductModel product, [int quantity = 1]) {
    if (quantity < 1) return;
    final index = _indexOf(product.id);
    if (index == -1) {
      items.add(CartItem.fromProduct(product, quantity: quantity));
    } else {
      final item = items[index];
      items[index] = item.copyWith(quantity: item.quantity + quantity);
    }
  }

  void increment(String id) {
    final index = _indexOf(id);
    if (index == -1) return;
    final item = items[index];
    items[index] = item.copyWith(quantity: item.quantity + 1);
  }

  /// Never goes below 1 (use [remove] to delete a line).
  void decrement(String id) {
    final index = _indexOf(id);
    if (index == -1) return;
    final item = items[index];
    if (item.quantity <= 1) return;
    items[index] = item.copyWith(quantity: item.quantity - 1);
  }

  void remove(String id) => items.removeWhere((i) => i.id == id);

  /// Empties the cart (after an order is placed).
  void clear() => items.clear();

  /// Cart "Proceed to Order": opens Order Summary, or explains why not.
  void proceedToOrder() {
    if (isEmpty) {
      Get.snackbar(
        AppStrings.cart,
        AppStrings.cartEmpty,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.toNamed(AppRoutes.orderSummary);
  }
}
