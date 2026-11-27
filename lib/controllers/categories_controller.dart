import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/category_products_route.dart';
import '../models/category_model.dart';
import '../services/catalog_service.dart';

/// Categories grid with live, case-insensitive search.
class CategoriesController extends GetxController {
  CategoriesController(this._catalogService);

  final CatalogService _catalogService;

  final searchController = TextEditingController();
  final query = ''.obs;

  late final List<CategoryModel> items = _catalogService.allCategories();

  /// Items whose name contains [query] (case-insensitive). Read inside Obx.
  List<CategoryModel> get filtered {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  void onSearchChanged(String value) => query.value = value;

  void openCategory(CategoryModel category) =>
      CategoryProductsRoute.open(category.name);

  void goBack() => Get.back();

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
