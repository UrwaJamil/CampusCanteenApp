import 'package:cloud_firestore/cloud_firestore.dart';

/// A customer review: Firestore `reviews/{id}`. Rules (published): created
/// by signed-in users, read + deleted by admins. There is NO user screen to
/// write reviews yet; the admin Reviews screen and Notifications read them.
class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.title,
    required this.rating,
    required this.text,
    this.userPhotoBase64,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String userName;

  /// Reviewer photo (base64), copied at write time; null = grey avatar.
  final String? userPhotoBase64;
  final String title;

  /// 1-5 stars, halves allowed (4.5); clamped on read and write. Old docs
  /// store an int.
  final double rating;
  final String text;
  final DateTime? createdAt;

  static const int maxRating = 5;

  /// Average rating of [reviews] (0 when there are none): admin Profile.
  static double average(Iterable<ReviewModel> reviews) {
    if (reviews.isEmpty) return 0;
    final sum = reviews.fold<double>(0, (acc, r) => acc + r.rating);
    return sum / reviews.length;
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'userName': userName,
    if (userPhotoBase64 != null) 'userPhotoBase64': userPhotoBase64,
    'title': title,
    'rating': rating.clamp(1, maxRating).toDouble(),
    'text': text,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory ReviewModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final created = map['createdAt'];
    final photo = map['userPhotoBase64'];
    return ReviewModel(
      id: id ?? map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      userPhotoBase64: photo is String && photo.isNotEmpty ? photo : null,
      title: map['title'] as String? ?? '',
      // Old docs store an int, newer ones a double (4.5): both read.
      rating: ((map['rating'] as num?)?.toDouble() ?? maxRating.toDouble())
          .clamp(1, maxRating)
          .toDouble(),
      text: map['text'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
