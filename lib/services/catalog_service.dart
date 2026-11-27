import '../models/cart_item_model.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../utils/app_assets.dart';
import '../utils/app_strings.dart';

/// Menu data. Mock (local assets) until categories/products move to
/// Firestore; controllers only talk to this service, so that switch
/// won't touch views or controllers.
class CatalogService {
  static const CategoryModel pizza = CategoryModel(
    id: 'pizza',
    name: AppStrings.pizza,
    image: AppAssets.pizza,
  );
  static const CategoryModel burger = CategoryModel(
    id: 'burger',
    name: AppStrings.burger,
    image: AppAssets.burger,
  );
  static const CategoryModel shawarma = CategoryModel(
    id: 'shawarma',
    name: AppStrings.shawarma,
    image: AppAssets.shwarma,
  );
  static const CategoryModel rolls = CategoryModel(
    id: 'rolls',
    name: AppStrings.rolls,
    image: AppAssets.rolls,
  );

  /// Home horizontal list.
  List<CategoryModel> homeCategories() => const [
    pizza,
    burger,
    shawarma,
    rolls,
  ];

  /// Categories screen grid (Figma order, repeats included).
  List<CategoryModel> allCategories() => const [
    pizza,
    burger,
    shawarma,
    rolls,
    pizza,
    rolls,
    burger,
    pizza,
  ];

  /// Home "Most Popular" grid. Product cards use the large bigpizza.png;
  /// the small category items (Home list, Categories grid) keep pizza.png.
  /// Category "Pizza" and the same ids as productsFor("Pizza"), so a Home
  /// card opens Category Products and can preselect itself there.
  List<ProductModel> popularProducts() => List.generate(
    4,
    (i) => ProductModel(
      id: 'peri-peri-pizza-small-$i',
      name: AppStrings.periPeriPizzaSmall,
      price: 500,
      image: AppAssets.bigPizza,
      category: AppStrings.pizza,
    ),
  );

  /// Mock menu per category name: (product name, price, image).
  static const Map<String, (String, int, String)> _menu = {
    AppStrings.pizza: (AppStrings.periPeriPizzaSmall, 500, AppAssets.bigPizza),
    AppStrings.burger: (AppStrings.zingerBurger, 450, AppAssets.burger),
    AppStrings.shawarma: (AppStrings.chickenShawarma, 350, AppAssets.shwarma),
    AppStrings.rolls: (AppStrings.chickenRoll, 300, AppAssets.rolls),
  };

  static const int _productsPerCategory = 4;

  /// Category Products grid: 4 products for [categoryName] (matched
  /// case-insensitively). Unknown category → empty list.
  List<ProductModel> productsFor(String categoryName) {
    final key = _menu.keys.firstWhere(
      (k) => k.toLowerCase() == categoryName.trim().toLowerCase(),
      orElse: () => '',
    );
    final entry = _menu[key];
    if (entry == null) return const [];
    final (name, price, image) = entry;
    final idPrefix = name.toLowerCase().replaceAll(' ', '-');
    return List.generate(
      _productsPerCategory,
      (i) => ProductModel(
        id: '$idPrefix-$i',
        name: name,
        price: price,
        image: image,
        category: key,
      ),
    );
  }

  /// TEMPORARY cart seed so the Cart screen matches Figma: 2 x "Noodle Ex",
  /// Rs 500, quantity 3. Remove once the cart is only filled by the user.
  static List<CartItem> demoCartItems() => const [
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
