import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/payment_controller.dart';
import '../../services/catalog_service.dart';
import 'auth_binding.dart';

/// App-wide `initialBinding`: AuthBinding (AuthService + AuthController)
/// plus the permanent CartController and PaymentController, registered
/// once so the cart, the saved card and the selected method survive
/// navigation.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    AuthBinding().dependencies();
    if (!Get.isRegistered<CartController>()) {
      Get.put(
        // TEMPORARY seed (2 x "Noodle Ex") so Cart matches Figma.
        CartController(initialItems: CatalogService.demoCartItems()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<PaymentController>()) {
      Get.put(PaymentController(), permanent: true);
    }
  }
}
