import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/category_products_controller.dart';
import '../../services/menu_service.dart';

/// MenuService + CategoryProductsController. CartController is the
/// permanent one from AppBinding.
class CategoryProductsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<CategoryProductsController>(
      () => CategoryProductsController(
        Get.find<MenuService>(),
        Get.find<CartController>(),
      ),
    );
  }
}
