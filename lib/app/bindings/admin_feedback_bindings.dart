import 'package:get/get.dart';

import '../../controllers/admin_notifications_controller.dart';
import '../../controllers/admin_reviews_controller.dart';
import '../../services/notification_seen_service.dart';
import '../../services/order_service.dart';
import '../../services/review_service.dart';

// lazyPut never replaces an existing registration (tests pre-register fakes).

/// Admin Notifications (Dashboard bell).
class AdminNotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderService>(() => OrderService(), fenix: true);
    Get.lazyPut<ReviewService>(() => ReviewService(), fenix: true);
    Get.lazyPut<NotificationSeenService>(
      () => NotificationSeenService(),
      fenix: true,
    );
    Get.lazyPut<AdminNotificationsController>(
      () => AdminNotificationsController(
        Get.find<OrderService>(),
        Get.find<ReviewService>(),
        Get.find<NotificationSeenService>(),
      ),
    );
  }
}

/// Admin Reviews (drawer "Feedbacks").
class AdminReviewsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReviewService>(() => ReviewService(), fenix: true);
    Get.lazyPut<AdminReviewsController>(
      () => AdminReviewsController(Get.find<ReviewService>()),
    );
  }
}
