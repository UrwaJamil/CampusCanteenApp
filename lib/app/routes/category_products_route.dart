import 'package:get/get.dart';

import 'app_routes.dart';

/// The ONE place that opens Category Products and reads its argument.
///
/// Argument: `{'categoryId': id, 'category': name}` plus an optional
/// `'selectedProductId'` (Home popular "+": the add-to-cart sheet opens
/// already on that product). A plain `String` (category name, no id) is
/// still accepted; products are then matched by category name.
class CategoryProductsRoute {
  CategoryProductsRoute._();

  static const String categoryIdKey = 'categoryId';
  static const String categoryKey = 'category';
  static const String selectedProductIdKey = 'selectedProductId';

  /// Opens Category Products for the category [categoryId] / [category]
  /// (name, the screen title); with [selectedProductId] the sheet opens
  /// preselected.
  static Future<dynamic>? open(
    String categoryId,
    String category, {
    String? selectedProductId,
  }) => Get.toNamed(
    AppRoutes.categoryProducts,
    arguments: argumentsFor(
      categoryId,
      category,
      selectedProductId: selectedProductId,
    ),
  );

  static Map<String, String> argumentsFor(
    String categoryId,
    String category, {
    String? selectedProductId,
  }) => {
    categoryIdKey: categoryId,
    categoryKey: category,
    selectedProductIdKey: ?selectedProductId,
  };

  /// Reads either form; anything else → ('', '', null).
  static ({String categoryId, String category, String? selectedProductId})
  parse(Object? args) {
    if (args is String) {
      return (categoryId: '', category: args, selectedProductId: null);
    }
    if (args is Map) {
      String str(Object? v) => v is String ? v : '';
      final id = args[selectedProductIdKey];
      return (
        categoryId: str(args[categoryIdKey]),
        category: str(args[categoryKey]),
        selectedProductId: id is String ? id : null,
      );
    }
    return (categoryId: '', category: '', selectedProductId: null);
  }
}
