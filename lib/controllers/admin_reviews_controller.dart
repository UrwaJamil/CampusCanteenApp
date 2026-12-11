import 'dart:async';

import 'package:get/get.dart';

import '../models/review_model.dart';
import '../services/review_service.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_writes.dart';
import '../widgets/action_sheet.dart';
import '../widgets/app_dialogs.dart';

/// Figma "Review Screen" (drawer "Feedbacks"): every Firestore review,
/// newest first. "..." → Delete review.
class AdminReviewsController extends GetxController {
  AdminReviewsController(this._reviews);

  final ReviewService _reviews;

  /// What the list shows (read inside Obx).
  final reviews = <ReviewModel>[].obs;
  StreamSubscription<List<ReviewModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _reviews.watchReviews().listen(
      reviews.assignAll,
      onError: (Object _) {},
    );
  }

  /// "..." → bottom sheet with "Delete review" (red).
  void openMenu(ReviewModel review) => Get.bottomSheet<void>(
    ActionSheet(
      actions: [
        SheetAction(
          label: AppStrings.deleteReview,
          destructive: true,
          onTap: () => deleteReview(review),
        ),
      ],
    ),
  );

  /// Confirm → delete started, not awaited (`fireAndReport`) → "Review
  /// deleted".
  Future<void> deleteReview(ReviewModel review) async {
    final ok = await AppDialogs.confirm(
      title: AppStrings.deleteReviewTitle,
      message: AppStrings.deleteReviewMessage(review.title),
      confirmText: AppStrings.delete,
      destructive: true,
    );
    if (!ok) return;
    FirestoreWrites.fireAndReport(
      _reviews.deleteReview(review.id),
      successTitle: AppStrings.reviewDeleted,
      successMessage: review.title,
    );
  }

  void goBack() => Get.back();

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
