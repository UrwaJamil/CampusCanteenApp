import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/routes/category_products_route.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/menu_service.dart';
import '../utils/app_icons.dart';
import '../utils/app_snackbars.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_writes.dart';
import '../utils/validators.dart';
import '../widgets/action_sheet.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/category_name_dialog.dart';
import 'categories_controller.dart';

/// Admin Categories tab: live categories + product counts, live search,
/// add / rename (CategoryNameDialog) and delete (only when empty).
class AdminCategoriesController extends GetxController {
  AdminCategoriesController(this._menu);

  final MenuService _menu;

  final searchController = TextEditingController();
  final query = ''.obs;

  /// Live `categories`, oldest first.
  final items = <CategoryModel>[].obs;

  /// categoryId → number of products (available or not).
  final itemCounts = <String, int>{}.obs;

  StreamSubscription<List<CategoryModel>>? _categoriesSub;
  StreamSubscription<List<ProductModel>>? _productsSub;

  /// Last loaded products (rename updates their categoryName copy).
  List<ProductModel> _products = const [];

  @override
  void onInit() {
    super.onInit();
    _categoriesSub = _menu.watchCategories().listen(
      items.assignAll,
      onError: (Object _) {},
    );
    _productsSub = _menu.watchProducts().listen((list) {
      _products = list;
      itemCounts.assignAll(CategoriesController.countByCategory(list));
    }, onError: (Object _) {});
  }

  int itemCount(String categoryId) => itemCounts[categoryId] ?? 0;

  /// Categories whose name contains [query] (case-insensitive). Read in Obx.
  List<CategoryModel> get filtered {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  void onSearchChanged(String value) => query.value = value;

  /// Empty / duplicate check against the live names ([currentName] = the
  /// name being renamed, which may be kept).
  String? validateName(String? value, {String? currentName}) =>
      Validators.categoryName(
        value,
        items.map((c) => c.name),
        currentName: currentName,
      );

  void openCategory(CategoryModel category) => Get.toNamed(
    AppRoutes.adminCategoryProducts,
    arguments: CategoryProductsRoute.argumentsFor(category.id, category.name),
  );

  /// "+" → "Adding New Category": validation runs on the loaded list
  /// first; Save STARTS createCategory (not awaited), closes the dialog,
  /// then "Category added" (errors still reach the user via the snackbar).
  Future<void> showAddDialog() => Get.dialog<bool>(
    CategoryNameDialog(
      title: AppStrings.addingNewCategory,
      validator: validateName,
      onSave: (name, close) => FirestoreWrites.fireAndReport(
        _menu.createCategory(name),
        close: close,
        successTitle: AppStrings.categoryAdded,
        successMessage: name,
      ),
    ),
  );

  /// Long-press → Rename / Delete.
  void showActions(CategoryModel category) => Get.bottomSheet(
    ActionSheet(
      actions: [
        SheetAction(
          icon: AppIcons.rename,
          label: AppStrings.rename,
          onTap: () => showRenameDialog(category),
        ),
        SheetAction(
          icon: AppIcons.removePhoto,
          label: AppStrings.delete,
          destructive: true,
          onTap: () => deleteCategory(category),
        ),
      ],
    ),
  );

  /// Same dialog, prefilled; renames the category and its products' copy
  /// (product ids from the loaded list). An unchanged name just closes.
  Future<void> showRenameDialog(CategoryModel category) => Get.dialog<bool>(
    CategoryNameDialog(
      title: AppStrings.renameCategory,
      initialName: category.name,
      validator: (v) => validateName(v, currentName: category.name),
      onSave: (name, close) {
        if (name == category.name) return close();
        FirestoreWrites.fireAndReport(
          _menu.renameCategory(category.id, name, productIdsOf(category.id)),
          close: close,
          successTitle: AppStrings.categoryRenamed,
          successMessage: name,
        );
      },
    ),
  );

  /// Only an empty category can be deleted (else "Remove its items first");
  /// asks first, then starts the delete without waiting for the server.
  Future<void> deleteCategory(CategoryModel category) async {
    final count = itemCount(category.id);
    if (count > 0) {
      AppSnackbars.error(
        AppStrings.categoryHasItems(category.name, count),
        title: AppStrings.removeItemsFirst,
      );
      return;
    }
    final ok = await AppDialogs.confirm(
      title: AppStrings.deleteCategoryTitle,
      message: AppStrings.deleteCategoryMessage(category.name),
      confirmText: AppStrings.delete,
      destructive: true,
    );
    if (!ok) return;
    FirestoreWrites.fireAndReport(
      _menu.deleteCategory(category.id),
      successTitle: AppStrings.categoryDeleted,
      successMessage: category.name,
    );
  }

  /// Ids of the loaded products in [categoryId].
  List<String> productIdsOf(String categoryId) => [
    for (final p in _products)
      if (p.categoryId == categoryId) p.id,
  ];

  @override
  void onClose() {
    _categoriesSub?.cancel();
    _productsSub?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
