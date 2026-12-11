import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// When the admin last opened Notifications (stored on this device with
/// shared_preferences). The Dashboard bell shows a red dot while a new
/// order is newer than this (or it was never opened).
class NotificationSeenService extends GetxService {
  static const String key = 'lastSeenNotificationsAt';

  /// Null = never opened on this device. Read inside Obx.
  final lastSeen = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ms = prefs.getInt(key);
      if (ms != null) {
        lastSeen.value = DateTime.fromMillisecondsSinceEpoch(ms);
      }
    } catch (_) {
      // No storage: the dot simply shows until the next visit.
    }
  }

  /// Sets [at] at once (the dot hides immediately) and persists it.
  Future<void> markSeen(DateTime at) async {
    lastSeen.value = at;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(key, at.millisecondsSinceEpoch);
    } catch (_) {}
  }
}
