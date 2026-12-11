import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../services/auth_service.dart';
import '../../services/menu_service.dart';
import '../../services/order_service.dart';
import '../../services/profile_service.dart';

/// HomeView and its tabs: HomeController + ProfileController (Profile tab;
/// CartView uses the permanent CartController).
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // lazyPut never replaces an existing registration (tests can pre-register fakes).
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<ProfileService>(() => ProfileService(), fenix: true);
    Get.lazyPut<OrderService>(() => OrderService(), fenix: true);
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<AuthService>(),
        Get.find<MenuService>(),
        Get.find<ProfileService>(),
        Get.find<CartController>(),
      ),
    );
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        Get.find<AuthService>(),
        Get.find<ProfileService>(),
        Get.find<OrderService>(),
        Get.find<CartController>(),
        onShowCartTab: () => Get.find<HomeController>().showCartTab(),
      ),
    );
  }
}
