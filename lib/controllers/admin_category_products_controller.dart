import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/routes/category_products_route.dart';
import '../models/product_model.dart';
import '../services/menu_service.dart';
import 'add_new_menu_controller.dart';

/// Admin products of one category (Figma "Categories / Pizza" admin):
/// live list (available or not), live search, "+" → Add New Menu with the
/// category preselected, edit circle → Edit Menu. No sheet, no cart.
class AdminCategoryProductsController extends GetxController {
  AdminCategoryProductsController(this._menu);

  final MenuService _menu;

  late final _args = CategoryProductsRoute.parse(Get.arguments);
  late final String categoryId = _args.categoryId;
  late final String categoryName = _args.category;

  /// Live products of this category, oldest first (unavailable ones too:
  /// the admin manages them).
  final items = <ProductModel>[].obs;

  final searchController = TextEditingController();
  final query = ''.obs;

  StreamSubscription<List<ProductModel>>? _productsSub;

  @override
  void onInit() {
    super.onInit();
    _productsSub = _menu
        .watchProductsByCategory(categoryId)
        .listen(items.assignAll, onError: (Object _) {});
  }

  /// Items whose name contains [query] (case-insensitive). Read in Obx.
  List<ProductModel> get filtered {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  void onSearchChanged(String value) => query.value = value;

  void openAdd() => Get.toNamed(
    AppRoutes.adminMenuForm,
    arguments: AddNewMenuController.addArguments(categoryId),
  );

  void openEdit(ProductModel product) =>
      Get.toNamed(AppRoutes.adminMenuForm, arguments: product);

  void goBack() => Get.back();

  @override
  void onClose() {
    _productsSub?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
