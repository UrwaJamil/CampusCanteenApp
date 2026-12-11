import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/review_model.dart';
import '../utils/firestore_errors.dart';
import 'auth_service.dart';
import 'write_sync_log.dart';

/// Firestore `reviews` (admin side): live list + delete. Rules (published):
/// read + delete by admins, create by signed-in users.
class ReviewService {
  static const String reviewsCollection = 'reviews';

  // Getters (not fields) so creating the service never touches Firebase.
  CollectionReference<Map<String, dynamic>> get _reviews =>
      FirebaseFirestore.instance.collection(reviewsCollection);

  /// Every review, newest first (sorted in Dart: no index needed).
  Stream<List<ReviewModel>> watchReviews() => _reviews.snapshots().map(
    (s) => newestFirst([
      for (final d in s.docs) ReviewModel.fromMap(d.data(), id: d.id),
    ]),
  );

  /// Pending createdAt (just written) counts as newest.
  static List<ReviewModel> newestFirst(List<ReviewModel> reviews) {
    final far = DateTime(9999);
    return reviews
      ..sort((a, b) => (b.createdAt ?? far).compareTo(a.createdAt ?? far));
  }

  /// Admin delete: starts at once; the Future completes on the SERVER
  /// acknowledgement, so the UI must not await it (`fireAndReport`).
  Future<void> deleteReview(String id) {
    final ref = _reviews.doc(id);
    debugLogWriteSync(ref, 'delete review');
    return ref.delete().catchError(
      (Object e) => throw AuthFailure(
        FirestoreErrors.writeMessage((e as FirebaseException).code),
      ),
      test: (e) => e is FirebaseException,
    );
  }
}
