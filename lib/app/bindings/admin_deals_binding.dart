import 'package:get/get.dart';

import '../../controllers/admin_deals_controller.dart';
import '../../controllers/deal_form_controller.dart';
import '../../services/menu_service.dart';
import '../../services/photo_service.dart';

/// Admin Deals list.
class AdminDealsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<AdminDealsController>(
      () => AdminDealsController(Get.find<MenuService>()),
    );
  }
}

/// Create a Deal / Edit Deal (argument = the DealModel to edit, or none).
class DealFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<PhotoService>(() => PhotoService(), fenix: true);
    Get.lazyPut<DealFormController>(
      () =>
          DealFormController(Get.find<MenuService>(), Get.find<PhotoService>()),
    );
  }
}
