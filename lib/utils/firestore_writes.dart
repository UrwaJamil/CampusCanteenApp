import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import 'firestore_errors.dart';
import 'app_snackbars.dart';
import 'app_strings.dart';

/// The ONE pattern for admin writes (menu, deals, order status): never block
/// the UI on the Firestore server acknowledgement.
///
/// A write Future from Firestore completes only when the SERVER confirms it
/// (never while offline), although the change is already in the local cache
/// and on screen. So the UI must not await it.
class FirestoreWrites {
  FirestoreWrites._();

  /// Starts reporting [write] (already started, NOT awaited by the caller):
  ///
  /// 1. attaches the error handler at once (a server rejection still
  ///    reaches the user: debugPrint + red snackbar with the real message,
  ///    e.g. permission-denied → "You don't have permission");
  /// 2. calls [close] (pop the dialog / screen), if given;
  /// 3. THEN shows the [successTitle] snackbar (after closing, so
  ///    `Get.back()` in [close] can't dismiss it), if given.
  ///
  /// The returned Future completes when the server acknowledges (or the
  /// write fails; it never throws). Callers don't await it (tests may).
  static Future<void> fireAndReport(
    Future<void> write, {
    String? successTitle,
    String successMessage = '',
    VoidCallback? close,
  }) {
    final reported = write.catchError((Object e, StackTrace st) {
      debugPrint('[Firestore] write failed: $e');
      AppSnackbars.error(messageFor(e));
    });
    close?.call();
    if (successTitle != null) AppSnackbars.info(successTitle, successMessage);
    return reported;
  }

  /// User-facing text for a failed write.
  static String messageFor(Object error) {
    if (error is AuthFailure) return error.message;
    if (error is FirebaseException) {
      return FirestoreErrors.writeMessage(error.code);
    }
    return AppStrings.genericError;
  }
}
