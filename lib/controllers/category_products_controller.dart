import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/category_products_route.dart';
import '../models/product_model.dart';
import '../services/catalog_service.dart';
import '../utils/app_strings.dart';
import 'cart_controller.dart';

/// Products of one category, live search and the add-to-cart bottom sheet.
/// Route argument (see [CategoryProductsRoute]): the category name, or
/// `{'category', 'selectedProductId'}` to open with the sheet preselected.
class CategoryProductsController extends GetxController {
  CategoryProductsController(this._catalogService, this._cart);

  final CatalogService _catalogService;
  final CartController _cart;

  late final _args = CategoryProductsRoute.parse(Get.arguments);

  /// Category name (e.g. "Pizza"); empty if missing.
  late final String categoryName = _args.category;

  /// Product to preselect (Home popular "+"), or null.
  late final String? preselectedProductId = _args.selectedProductId;

  late final List<ProductModel> items = _catalogService.productsFor(
    categoryName,
  );

  @override
  void onInit() {
    super.onInit();
    final id = preselectedProductId;
    if (id == null) return;
    for (final product in items) {
      if (product.id == id) {
        selectProduct(product); // sheet starts open on it
        break;
      }
    }
  }

  final searchController = TextEditingController();
  final query = ''.obs;

  /// Product whose + was tapped; non-null = sheet open.
  final selectedProduct = Rxn<ProductModel>();

  /// Sheet quantity, starts at 1, never below 1.
  final quantity = 1.obs;

  /// Keeps the sheet's price on screen while it slides down after closing.
  ProductModel? _lastSelected;

  /// Items whose name contains [query] (case-insensitive). Read inside Obx.
  List<ProductModel> get filtered {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  bool get isSheetOpen => selectedProduct.value != null;

  /// Unit price x quantity.
  int get total =>
      ((selectedProduct.value ?? _lastSelected)?.price ?? 0) * quantity.value;

  void onSearchChanged(String value) => query.value = value;

  void selectProduct(ProductModel product) {
    _lastSelected = product;
    quantity.value = 1;
    selectedProduct.value = product;
  }

  void increment() => quantity.value++;

  void decrement() {
    if (quantity.value > 1) quantity.value--;
  }

  void closeSheet() => selectedProduct.value = null;

  void addToCart() {
    final product = selectedProduct.value;
    if (product == null) return;
    _cart.addItem(product, quantity.value);
    Get.snackbar(
      AppStrings.addedToCart,
      AppStrings.addedToCartMessage(quantity.value, product.name),
      snackPosition: SnackPosition.BOTTOM,
    );
    closeSheet();
  }

  void goBack() => Get.back();

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
