import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import 'app_strings.dart';

/// Firestore errors: ones that need a developer action (index links) and
/// the user-facing text for failed writes.
class FirestoreErrors {
  FirestoreErrors._();

  static final RegExp _link = RegExp(
    r'https://console\.firebase\.google\.com\S+',
  );

  /// For a "The query requires an index" error (code failed-precondition),
  /// the console link that creates the index (open it ONCE), else null.
  static String? indexLink(Object error) {
    if (error is! FirebaseException) return null;
    final message = error.message ?? '';
    if (error.code != 'failed-precondition' || !message.contains('index')) {
      return null;
    }
    return _link.firstMatch(message)?.group(0) ?? message;
  }

  /// User-facing text for a failed WRITE [code]: permission-denied → "You
  /// don't have permission" (a rules rejection, e.g. the role was changed),
  /// otherwise the shared friendly mapping. Sign-up keeps its own mapping.
  static String writeMessage(String code) => code == 'permission-denied'
      ? AppStrings.permissionDenied
      : AuthService.messageFor(code);
}
