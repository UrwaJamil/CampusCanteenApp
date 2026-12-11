import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/category_products_route.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/menu_service.dart';

/// Categories grid (live from Firestore) with live, case-insensitive
/// search, plus the number of products per category.
class CategoriesController extends GetxController {
  CategoriesController(this._menuService);

  final MenuService _menuService;

  final searchController = TextEditingController();
  final query = ''.obs;

  /// Live `categories`, oldest first.
  final items = <CategoryModel>[].obs;

  /// categoryId → number of products with that categoryId.
  final itemCounts = <String, int>{}.obs;

  StreamSubscription<List<CategoryModel>>? _categoriesSub;
  StreamSubscription<List<ProductModel>>? _productsSub;

  @override
  void onInit() {
    super.onInit();
    _categoriesSub = _menuService.watchCategories().listen(
      items.assignAll,
      onError: (Object _) {},
    );
    _productsSub = _menuService.watchProducts().listen(
      (list) => itemCounts.assignAll(countByCategory(list)),
      onError: (Object _) {},
    );
  }

  /// categoryId → product count (all products, available or not).
  static Map<String, int> countByCategory(Iterable<ProductModel> products) {
    final counts = <String, int>{};
    for (final p in products) {
      counts[p.categoryId] = (counts[p.categoryId] ?? 0) + 1;
    }
    return counts;
  }

  int itemCount(String categoryId) => itemCounts[categoryId] ?? 0;

  /// Items whose name contains [query] (case-insensitive). Read inside Obx.
  List<CategoryModel> get filtered {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  void onSearchChanged(String value) => query.value = value;

  void openCategory(CategoryModel category) =>
      CategoryProductsRoute.open(category.id, category.name);

  void goBack() => Get.back();

  @override
  void onClose() {
    _categoriesSub?.cancel();
    _productsSub?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
