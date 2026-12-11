import 'package:get/get.dart';

import '../../controllers/categories_controller.dart';
import '../../services/menu_service.dart';

class CategoriesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<CategoriesController>(
      () => CategoriesController(Get.find<MenuService>()),
    );
  }
}
