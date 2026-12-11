import 'product_model.dart';

/// One line in the cart. Immutable: change the quantity with [copyWith]
/// (CartController replaces the list entry so RxList notifies the UI).
class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.quantity = 1,
    this.imageBase64,
  });

  /// Same as the product id, so adding the same product again merges.
  final String id;
  final String name;

  /// Unit price in PKR (whole rupees).
  final int price;

  /// Asset path (AppAssets) of the product image, '' if none. This is
  /// what an order line stores.
  final String image;

  /// Admin-uploaded product image (base64), shown in the cart only. Never
  /// copied into orders (keeps order docs small).
  final String? imageBase64;

  /// Always >= 1.
  final int quantity;

  int get lineTotal => price * quantity;

  factory CartItem.fromProduct(ProductModel product, {int quantity = 1}) =>
      CartItem(
        id: product.id,
        name: product.name,
        price: product.finalPrice,
        image: product.imageAsset ?? '',
        imageBase64: product.imageBase64,
        quantity: quantity,
      );

  CartItem copyWith({int? quantity}) => CartItem(
    id: id,
    name: name,
    price: price,
    image: image,
    imageBase64: imageBase64,
    quantity: quantity ?? this.quantity,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'price': price,
    'image': image,
    'quantity': quantity,
  };

  factory CartItem.fromMap(Map<String, dynamic> map, {String? id}) => CartItem(
    id: id ?? map['id'] as String? ?? '',
    name: map['name'] as String? ?? '',
    price: (map['price'] as num?)?.toInt() ?? 0,
    image: map['image'] as String? ?? '',
    quantity: (map['quantity'] as num?)?.toInt() ?? 1,
  );
}
