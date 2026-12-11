import '../models/cart_item_model.dart';
import '../utils/app_assets.dart';
import '../utils/app_strings.dart';

/// TEMPORARY cart seed so the Cart screen matches Figma: 2 x "Noodle Ex",
/// Rs 500, quantity 3. Remove once the cart is only filled by the user.
class DemoCart {
  DemoCart._();

  static List<CartItem> items() => const [
    CartItem(
      id: 'noodle-ex-1',
      name: AppStrings.noodleEx,
      price: 500,
      image: AppAssets.noodles,
      quantity: 3,
    ),
    CartItem(
      id: 'noodle-ex-2',
      name: AppStrings.noodleEx,
      price: 500,
      image: AppAssets.noodles,
      quantity: 3,
    ),
  ];
}
