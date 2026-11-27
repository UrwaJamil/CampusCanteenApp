import 'package:get/get.dart';

import 'app_routes.dart';

/// The ONE place that opens Category Products and reads its argument.
///
/// Argument forms (both accepted):
/// - a plain `String` category name ("Pizza"): Categories card, Home
///   category item, Home popular card;
/// - `{'category': 'Pizza', 'selectedProductId': id}`: Home popular "+"
///   (the add-to-cart sheet opens already on that product).
class CategoryProductsRoute {
  CategoryProductsRoute._();

  static const String categoryKey = 'category';
  static const String selectedProductIdKey = 'selectedProductId';

  /// Opens Category Products for [category]; with [selectedProductId] the
  /// sheet opens preselected.
  static Future<dynamic>? open(String category, {String? selectedProductId}) =>
      Get.toNamed(
        AppRoutes.categoryProducts,
        arguments: argumentsFor(category, selectedProductId: selectedProductId),
      );

  /// Plain String without a product (same as before), map with one.
  static Object argumentsFor(String category, {String? selectedProductId}) =>
      selectedProductId == null
      ? category
      : {categoryKey: category, selectedProductIdKey: selectedProductId};

  /// Reads either form; anything else → ('', null).
  static ({String category, String? selectedProductId}) parse(Object? args) {
    if (args is String) return (category: args, selectedProductId: null);
    if (args is Map) {
      final category = args[categoryKey];
      final id = args[selectedProductIdKey];
      return (
        category: category is String ? category : '',
        selectedProductId: id is String ? id : null,
      );
    }
    return (category: '', selectedProductId: null);
  }
}
