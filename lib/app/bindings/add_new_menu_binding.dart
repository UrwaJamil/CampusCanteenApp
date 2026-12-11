import 'package:get/get.dart';

import '../../controllers/add_new_menu_controller.dart';
import '../../services/menu_service.dart';
import '../../services/photo_service.dart';

/// Add New Menu / Edit Menu.
class AddNewMenuBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<PhotoService>(() => PhotoService(), fenix: true);
    Get.lazyPut<AddNewMenuController>(
      () => AddNewMenuController(
        Get.find<MenuService>(),
        Get.find<PhotoService>(),
      ),
    );
  }
}
