import 'package:cloud_firestore/cloud_firestore.dart';

/// A combo deal: Firestore `deals/{id}`. Managed by admins (Deals, Create a
/// Deal); active deals show on the user's Home ("Deals").
class DealModel {
  const DealModel({
    required this.id,
    required this.title,
    required this.productIds,
    required this.price,
    this.itemNames = const [],
    this.discount = 0,
    this.imageAsset,
    this.imageBase64,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String title;

  /// `products/{id}` included in the deal (at least 2).
  final List<String> productIds;

  /// Copy of the product names at save time (cards show them without
  /// reading the products), same order as [productIds].
  final List<String> itemNames;

  /// Deal price in PKR; users pay [finalPrice].
  final int price;

  /// Rupees off (default 0, always less than [price] from the form).
  final int discount;

  /// Bundled image (the seeded deal), else null.
  final String? imageAsset;

  /// Admin upload (base64 JPEG); wins over [imageAsset].
  final String? imageBase64;

  /// Inactive deals are hidden from users.
  final bool isActive;
  final DateTime? createdAt;

  /// Price after the discount, never below 0 (negative discount ignored).
  int get finalPrice =>
      discount <= 0 ? price : (price - discount).clamp(0, price);

  bool get hasDiscount => finalPrice < price;

  /// "Peri Peri Pizza Small, Zinger Burger".
  String get itemsText => itemNames.join(', ');

  Map<String, dynamic> toMap() => {
    'title': title,
    'productIds': productIds,
    'itemNames': itemNames,
    'price': price,
    'discount': discount,
    'imageAsset': imageAsset,
    'imageBase64': imageBase64,
    'isActive': isActive,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory DealModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final created = map['createdAt'];
    List<String> strings(Object? v) =>
        v is List ? v.whereType<String>().toList() : const [];
    String? nonEmpty(Object? v) => v is String && v.isNotEmpty ? v : null;
    return DealModel(
      id: id ?? map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      productIds: strings(map['productIds']),
      itemNames: strings(map['itemNames']),
      price: (map['price'] as num?)?.toInt() ?? 0,
      discount: (map['discount'] as num?)?.toInt() ?? 0,
      imageAsset: nonEmpty(map['imageAsset']),
      imageBase64: nonEmpty(map['imageBase64']),
      isActive: map['isActive'] as bool? ?? true,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  DealModel copyWith({
    String? title,
    List<String>? productIds,
    List<String>? itemNames,
    int? price,
    int? discount,
    String? imageBase64,
    bool? isActive,
  }) => DealModel(
    id: id,
    title: title ?? this.title,
    productIds: productIds ?? this.productIds,
    itemNames: itemNames ?? this.itemNames,
    price: price ?? this.price,
    discount: discount ?? this.discount,
    imageAsset: imageAsset,
    imageBase64: imageBase64 ?? this.imageBase64,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt,
  );
}
