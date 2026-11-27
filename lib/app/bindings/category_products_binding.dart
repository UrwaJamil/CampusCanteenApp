import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/category_products_controller.dart';
import '../../services/catalog_service.dart';

/// CatalogService + CategoryProductsController. CartController is the
/// permanent one from AppBinding.
class CategoryProductsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CatalogService>(() => CatalogService(), fenix: true);
    Get.lazyPut<CategoryProductsController>(
      () => CategoryProductsController(
        Get.find<CatalogService>(),
        Get.find<CartController>(),
      ),
    );
  }
}
