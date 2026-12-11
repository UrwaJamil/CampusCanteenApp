import 'package:get/get.dart';

import '../../controllers/admin_category_products_controller.dart';
import '../../services/menu_service.dart';

/// Admin products of one category.
class AdminCategoryProductsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<AdminCategoryProductsController>(
      () => AdminCategoryProductsController(Get.find<MenuService>()),
    );
  }
}
