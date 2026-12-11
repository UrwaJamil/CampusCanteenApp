import 'package:get/get.dart';

import '../../controllers/admin_order_summary_controller.dart';
import '../../services/order_service.dart';

/// Admin Order Summary (route argument = the OrderModel).
class AdminOrderSummaryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderService>(() => OrderService(), fenix: true);
    Get.lazyPut<AdminOrderSummaryController>(
      () => AdminOrderSummaryController(Get.find<OrderService>()),
    );
  }
}
