import 'package:cloud_firestore/cloud_firestore.dart';

/// A menu item: Firestore `products/{id}`.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.categoryId = '',
    this.categoryName = '',
    this.discount = 0,
    this.imageAsset,
    this.imageBase64,
    this.isAvailable = true,
    this.createdAt,
  });

  /// Document id.
  final String id;
  final String name;

  /// `categories/{id}` it belongs to.
  final String categoryId;

  /// Copy of the category name (shown / used to open Category Products
  /// without another read).
  final String categoryName;

  /// Price in PKR (whole rupees), shown as "Rs 500".
  final int price;

  /// Rupees off the price (default 0). Users pay [finalPrice].
  final int discount;

  /// Price after the discount, never below 0 (a discount >= price, which
  /// the admin form never saves, gives 0; a negative discount is ignored).
  int get finalPrice =>
      discount <= 0 ? price : (price - discount).clamp(0, price);

  /// True when the user pays less than [price] (card shows the old price).
  bool get hasDiscount => finalPrice < price;

  ProductModel copyWith({
    String? name,
    String? categoryId,
    String? categoryName,
    int? price,
    int? discount,
    String? imageBase64,
    bool? isAvailable,
  }) => ProductModel(
    id: id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    price: price ?? this.price,
    discount: discount ?? this.discount,
    imageAsset: imageAsset,
    imageBase64: imageBase64 ?? this.imageBase64,
    isAvailable: isAvailable ?? this.isAvailable,
    createdAt: createdAt,
  );

  /// Bundled image (AppAssets path) for the seeded products, else null.
  final String? imageAsset;

  /// Image uploaded by an admin (base64 JPEG), else null. Wins over
  /// [imageAsset].
  final String? imageBase64;

  /// Unavailable products are hidden from the user app.
  final bool isAvailable;

  /// Server time of creation (list order). Null while pending.
  final DateTime? createdAt;

  /// Firestore fields (the id is the doc id, not a field).
  Map<String, dynamic> toMap() => {
    'name': name,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'price': price,
    'discount': discount,
    'imageAsset': imageAsset,
    'imageBase64': imageBase64,
    'isAvailable': isAvailable,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final created = map['createdAt'];
    String? nonEmpty(Object? v) => v is String && v.isNotEmpty ? v : null;
    return ProductModel(
      id: id ?? map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      categoryName: map['categoryName'] as String? ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      discount: (map['discount'] as num?)?.toInt() ?? 0,
      imageAsset: nonEmpty(map['imageAsset']),
      imageBase64: nonEmpty(map['imageBase64']),
      isAvailable: map['isAvailable'] as bool? ?? true,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
