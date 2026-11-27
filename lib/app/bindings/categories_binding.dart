import 'package:get/get.dart';

import '../../controllers/categories_controller.dart';
import '../../services/catalog_service.dart';

class CategoriesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CatalogService>(() => CatalogService(), fenix: true);
    Get.lazyPut<CategoriesController>(
      () => CategoriesController(Get.find<CatalogService>()),
    );
  }
}
