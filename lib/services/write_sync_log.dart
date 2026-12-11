import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Debug builds only: reports whether a write on [ref] reached the server.
///
/// Firestore applies a write to its local cache at once (listeners see it
/// with `hasPendingWrites: true`); the server acknowledgement comes later,
/// or never while offline. This listens to [ref] with metadata changes and
/// prints "synced to server" once `hasPendingWrites` is false, or "still
/// pending" after [timeout] (it keeps listening until synced, then stops).
/// Never blocks anything; release builds do nothing.
void debugLogWriteSync(
  DocumentReference<Object?> ref,
  String label, {
  Duration timeout = const Duration(seconds: 15),
}) {
  if (!kDebugMode) return;
  StreamSubscription<DocumentSnapshot<Object?>>? sub;
  final timer = Timer(timeout, () {
    debugPrint(
      '[Firestore] $label (${ref.path}): still pending after '
      '${timeout.inSeconds} s',
    );
  });
  sub = ref
      .snapshots(includeMetadataChanges: true)
      .listen(
        (snap) {
          if (snap.metadata.hasPendingWrites) return;
          debugPrint('[Firestore] $label (${ref.path}): synced to server');
          timer.cancel();
          sub?.cancel();
        },
        onError: (Object e) {
          debugPrint('[Firestore] $label (${ref.path}): sync check failed: $e');
          timer.cancel();
          sub?.cancel();
        },
      );
}
