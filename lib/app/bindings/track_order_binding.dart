import 'package:get/get.dart';

import '../../controllers/track_order_controller.dart';
import '../../services/auth_service.dart';
import '../../services/launcher_service.dart';
import '../../services/location_service.dart';
import '../../services/order_service.dart';
import '../../services/route_service.dart';

/// Track Order: map route, location, live order doc, phone call.
/// lazyPut never replaces an existing registration (tests pre-register
/// fakes of every service).
class TrackOrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderService>(() => OrderService(), fenix: true);
    Get.lazyPut<RouteService>(() => RouteService(), fenix: true);
    Get.lazyPut<LocationService>(() => LocationService(), fenix: true);
    Get.lazyPut<LauncherService>(() => LauncherService(), fenix: true);
    Get.lazyPut<TrackOrderController>(
      () => TrackOrderController(
        Get.find<AuthService>(),
        Get.find<OrderService>(),
        Get.find<RouteService>(),
        Get.find<LocationService>(),
        Get.find<LauncherService>(),
      ),
    );
  }
}
