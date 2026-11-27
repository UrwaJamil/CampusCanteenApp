import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../services/auth_service.dart';

/// Registers AuthService and AuthController. Used as the app's
/// `initialBinding`, so both are available on every route. `fenix: true`
/// recreates them after GetX disposes them, e.g. after login removes
/// the Sign In route.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthService>(() => AuthService(), fenix: true);
    Get.lazyPut<AuthController>(
      () => AuthController(Get.find<AuthService>()),
      fenix: true,
    );
  }
}
