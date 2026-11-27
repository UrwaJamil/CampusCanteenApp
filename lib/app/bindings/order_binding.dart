import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/payment_controller.dart';
import '../../services/auth_service.dart';
import '../../services/location_service.dart';
import '../../services/order_service.dart';
import '../../services/profile_service.dart';

/// Shared by Order Summary, Add Delivery Address and Payment Methods. The
/// controller is created when Order Summary opens; the later screens find
/// the same instance (lazyPut never replaces an existing registration).
/// CartController and PaymentController are the permanent ones from
/// AppBinding.
class OrderBinding extends Bindings {
  @override
  void dependencies() {
    // lazyPut never replaces an existing registration (tests pre-register
    // a fake OrderService).
    Get.lazyPut<OrderService>(() => OrderService(), fenix: true);
    Get.lazyPut<LocationService>(() => LocationService(), fenix: true);
    // Payment Methods (settings mode) saves the default method.
    Get.lazyPut<ProfileService>(() => ProfileService(), fenix: true);
    Get.lazyPut<OrderController>(
      () => OrderController(
        Get.find<CartController>(),
        Get.find<AuthService>(),
        Get.find<PaymentController>(),
        Get.find<OrderService>(),
        location: Get.find<LocationService>(),
      ),
    );
  }
}
