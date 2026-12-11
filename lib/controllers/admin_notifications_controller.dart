import 'dart:async';

import 'package:clock/clock.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/admin_notification.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../services/notification_seen_service.dart';
import '../services/order_service.dart';
import '../services/review_service.dart';

/// Figma "Notification" (Dashboard bell): rows built live from all orders
/// (new / cancelled) and reviews in Firestore. Opening the screen marks
/// everything seen
/// (the bell's red dot goes away).
class AdminNotificationsController extends GetxController {
  AdminNotificationsController(this._orders, this._reviews, this._seen);

  final OrderService _orders;
  final ReviewService _reviews;
  final NotificationSeenService _seen;

  final orders = <OrderModel>[].obs;
  final reviews = <ReviewModel>[].obs;
  StreamSubscription<List<OrderModel>>? _ordersSub;
  StreamSubscription<List<ReviewModel>>? _reviewsSub;

  /// "Messages (0)": there is no chat yet.
  final int messagesCount = 0;

  DateTime get now => clock.now();

  @override
  void onInit() {
    super.onInit();
    _ordersSub = _orders.watchAllOrders().listen(
      orders.assignAll,
      onError: (Object _) {},
    );
    _reviewsSub = _reviews.watchReviews().listen(
      reviews.assignAll,
      onError: (Object _) {},
    );
  }

  // After the first frame: markSeen changes an Rx the Dashboard bell reads,
  // which must not happen while this screen is building.
  @override
  void onReady() {
    super.onReady();
    _seen.markSeen(now);
  }

  /// What the list shows (read inside Obx).
  List<AdminNotification> get items =>
      AdminNotification.build(orders, reviews, now);

  /// Order → admin Order Summary; review → Reviews.
  void open(AdminNotification item) {
    final order = item.order;
    if (order != null) {
      Get.toNamed(AppRoutes.adminOrderSummary, arguments: order);
    } else if (item.kind == AdminNotificationKind.review) {
      Get.toNamed(AppRoutes.adminFeedbacks);
    }
  }

  void goBack() => Get.back();

  @override
  void onClose() {
    _ordersSub?.cancel();
    _reviewsSub?.cancel();
    super.onClose();
  }
}
