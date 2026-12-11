import 'dart:async';

import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/deal_model.dart';
import '../services/menu_service.dart';
import '../utils/firestore_writes.dart';

/// Admin Deals list: every Firestore deal (the seeded "Special Student
/// Deal" included).
class AdminDealsController extends GetxController {
  AdminDealsController(this._menu);

  final MenuService _menu;

  /// What the list shows (read inside Obx).
  final deals = <DealModel>[].obs;
  StreamSubscription<List<DealModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _menu.watchDeals().listen(deals.assignAll, onError: (Object _) {});
  }

  /// Active switch: `updateDeal` started, not awaited (the switch follows
  /// the stream at once; only errors show a snackbar).
  void toggleActive(DealModel deal, bool active) {
    final changed = deal.copyWith(isActive: active);
    FirestoreWrites.fireAndReport(_menu.updateDeal(changed));
  }

  void openCreate() => Get.toNamed(AppRoutes.adminDealForm);

  void openEdit(DealModel deal) =>
      Get.toNamed(AppRoutes.adminDealForm, arguments: deal);

  void goBack() => Get.back();

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
