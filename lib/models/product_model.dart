/// A menu item shown on product cards.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.category = '',
  });

  final String id;
  final String name;

  /// Price in PKR (whole rupees), shown as "Rs 500".
  final int price;

  /// Asset path (AppAssets) for now; a URL once products come from Firestore.
  final String image;

  /// Category name it belongs to (e.g. "Pizza"); opens Category Products.
  final String category;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'price': price,
    'image': image,
    'category': category,
  };

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? id}) =>
      ProductModel(
        id: id ?? map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        price: (map['price'] as num?)?.toInt() ?? 0,
        image: map['image'] as String? ?? '',
        category: map['category'] as String? ?? '',
      );
}
