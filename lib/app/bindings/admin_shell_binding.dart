import 'package:get/get.dart';

import '../../controllers/admin_categories_controller.dart';
import '../../controllers/admin_dashboard_controller.dart';
import '../../controllers/admin_orders_controller.dart';
import '../../controllers/admin_profile_controller.dart';
import '../../controllers/admin_shell_controller.dart';
import '../../services/auth_service.dart';
import '../../services/launcher_service.dart';
import '../../services/menu_service.dart';
import '../../services/notification_seen_service.dart';
import '../../services/order_service.dart';
import '../../services/profile_service.dart';
import '../../services/review_service.dart';
import '../../services/seed_service.dart';

/// Admin shell + its Dashboard, Categories, Orders and Profile tabs.
class AdminShellBinding extends Bindings {
  @override
  void dependencies() {
    // lazyPut never replaces an existing registration (tests pre-register fakes).
    Get.lazyPut<MenuService>(() => MenuService(), fenix: true);
    Get.lazyPut<OrderService>(() => OrderService(), fenix: true);
    Get.lazyPut<ProfileService>(() => ProfileService(), fenix: true);
    Get.lazyPut<SeedService>(() => SeedService(), fenix: true);
    Get.lazyPut<ReviewService>(() => ReviewService(), fenix: true);
    Get.lazyPut<LauncherService>(() => LauncherService(), fenix: true);
    Get.lazyPut<NotificationSeenService>(
      () => NotificationSeenService(),
      fenix: true,
    );
    Get.lazyPut<AdminShellController>(
      () => AdminShellController(
        Get.find<AuthService>(),
        Get.find<ProfileService>(),
      ),
    );
    Get.lazyPut<AdminDashboardController>(
      () => AdminDashboardController(
        Get.find<OrderService>(),
        Get.find<MenuService>(),
        Get.find<NotificationSeenService>(),
        Get.find<SeedService>(),
        Get.find<AuthService>(),
      ),
    );
    Get.lazyPut<AdminOrdersController>(
      () => AdminOrdersController(Get.find<OrderService>()),
    );
    Get.lazyPut<AdminCategoriesController>(
      () => AdminCategoriesController(Get.find<MenuService>()),
    );
    Get.lazyPut<AdminProfileController>(
      () => AdminProfileController(
        Get.find<AuthService>(),
        Get.find<ProfileService>(),
        Get.find<ReviewService>(),
        Get.find<LauncherService>(),
      ),
    );
  }
}
