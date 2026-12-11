import '../models/order_model.dart';
import '../models/review_model.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';

enum AdminNotificationKind { newOrder, cancelledOrder, review }

/// One row of the admin Notifications list (built, never stored).
class AdminNotification {
  const AdminNotification({
    required this.kind,
    required this.name,
    required this.action,
    required this.at,
    this.avatarBase64,
    this.imageAsset,
    this.order,
    this.review,
  });

  final AdminNotificationKind kind;

  /// Customer / reviewer name (bold part).
  final String name;

  /// "placed a new order" / "cancelled an order" / "left a 5 star review".
  final String action;
  final DateTime at;

  /// Round avatar (reviewer photo); null → grey placeholder.
  final String? avatarBase64;

  /// Square image (first item of an order); null → grey placeholder.
  final String? imageAsset;

  /// Tap target: the order (admin Order Summary) or the review (Reviews).
  final OrderModel? order;
  final ReviewModel? review;

  /// Max rows kept.
  static const int limit = 50;

  static String _nameOr(String name) =>
      name.trim().isEmpty ? AppStrings.customerFallback : name.trim();

  /// New orders ("placed a new order", at createdAt), cancelled orders
  /// ("cancelled an order", at statusUpdatedAt) and reviews ("left a N star
  /// review", at createdAt); newest first, at most [limit]. A pending
  /// server time counts as [now].
  static List<AdminNotification> build(
    Iterable<OrderModel> orders,
    Iterable<ReviewModel> reviews,
    DateTime now,
  ) {
    String? imageOf(OrderModel o) {
      if (o.items.isEmpty) return null;
      final image = o.items.first.image;
      return image.isEmpty ? null : image;
    }

    final list = <AdminNotification>[
      for (final o in orders)
        if (o.status == OrderStatus.newOrder)
          AdminNotification(
            kind: AdminNotificationKind.newOrder,
            name: _nameOr(o.customerName),
            action: AppStrings.placedNewOrder,
            at: o.createdAt ?? now,
            imageAsset: imageOf(o),
            order: o,
          )
        else if (o.status == OrderStatus.cancelled)
          AdminNotification(
            kind: AdminNotificationKind.cancelledOrder,
            name: _nameOr(o.customerName),
            action: AppStrings.cancelledAnOrder,
            at: o.statusUpdatedAt ?? o.createdAt ?? now,
            imageAsset: imageOf(o),
            order: o,
          ),
      for (final r in reviews)
        AdminNotification(
          kind: AdminNotificationKind.review,
          name: _nameOr(r.userName),
          action: AppStrings.leftReview(Formatters.ratingShort(r.rating)),
          at: r.createdAt ?? now,
          avatarBase64: r.userPhotoBase64,
          review: r,
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return list.take(limit).toList();
  }
}
