import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import 'cart_item_model.dart';

/// One line of a saved order: `users/{uid}/orders/{orderId}.items[]`.
class OrderItem {
  const OrderItem({
    required this.name,
    required this.price,
    required this.quantity,
    required this.image,
    this.productId = '',
  });

  final String name;

  /// Unit price in PKR at the time of the order.
  final int price;
  final int quantity;

  /// Asset path (later a URL).
  final String image;

  /// Cart item / product id, so Re-Order merges with the same product.
  /// Extra field beyond the spec ({name, price, quantity, image}).
  final String productId;

  int get lineTotal => price * quantity;

  factory OrderItem.fromCartItem(CartItem item) => OrderItem(
    name: item.name,
    price: item.price,
    quantity: item.quantity,
    image: item.image,
    productId: item.id,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'price': price,
    'quantity': quantity,
    'image': image,
    'productId': productId,
  };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    name: map['name'] as String? ?? '',
    price: (map['price'] as num?)?.toInt() ?? 0,
    quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    image: map['image'] as String? ?? '',
    productId: map['productId'] as String? ?? '',
  );
}

/// A placed order: Firestore `users/{uid}/orders/{orderId}` (doc id = the
/// 7-digit order id as a string).
///
/// SECURITY: [paymentMethod] is the PaymentMethod enum NAME only
/// ("card", "paypal", ...). No card data is ever part of an order.
class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.items,
    required this.itemsCount,
    required this.subtotal,
    required this.deliveryCharges,
    required this.total,
    required this.address,
    required this.instructions,
    required this.paymentMethod,
    this.createdAt,
    this.expectedDeliveryMins = defaultExpectedDeliveryMins,
    this.deliveryLat,
    this.deliveryLng,
    this.courierLat,
    this.courierLng,
  });

  static const int defaultExpectedDeliveryMins = 20;

  /// Where the customer was when paying (null if location was refused).
  final double? deliveryLat;
  final double? deliveryLng;

  /// Live courier position. Written by a FUTURE rider app (never by this
  /// app); null until then, so Track Order simulates the courier.
  final double? courierLat;
  final double? courierLng;

  LatLng? get deliveryLocation => (deliveryLat == null || deliveryLng == null)
      ? null
      : LatLng(deliveryLat!, deliveryLng!);

  LatLng? get courierLocation => (courierLat == null || courierLng == null)
      ? null
      : LatLng(courierLat!, courierLng!);

  final int orderId;
  final List<OrderItem> items;

  /// Sum of quantities.
  final int itemsCount;

  /// Sum of price x quantity.
  final int subtotal;
  final int deliveryCharges;

  /// subtotal + deliveryCharges.
  final int total;
  final String address;
  final String instructions;

  /// PaymentMethod enum name.
  final String paymentMethod;

  /// Server time. Null only while the write is pending (treated as "now").
  final DateTime? createdAt;
  final int expectedDeliveryMins;

  /// createdAt + expectedDeliveryMins (null while createdAt is pending).
  DateTime? get expectedAt =>
      createdAt?.add(Duration(minutes: expectedDeliveryMins));

  /// Ongoing while `now < createdAt + expectedDeliveryMins`; a pending
  /// (null) createdAt means it was just placed, so it is ongoing too.
  bool isOngoing(DateTime now) {
    final due = expectedAt;
    return due == null || now.isBefore(due);
  }

  /// Splits [orders] (any order) into ongoing / history, keeping their
  /// relative order (the stream is already newest first).
  static ({List<OrderModel> ongoing, List<OrderModel> history}) split(
    Iterable<OrderModel> orders,
    DateTime now,
  ) {
    final ongoing = <OrderModel>[];
    final history = <OrderModel>[];
    for (final order in orders) {
      (order.isOngoing(now) ? ongoing : history).add(order);
    }
    return (ongoing: ongoing, history: history);
  }

  /// Builds the order to save from the current cart lines.
  factory OrderModel.fromCart({
    required int orderId,
    required List<CartItem> cartItems,
    required int deliveryCharges,
    required String address,
    required String instructions,
    required String paymentMethod,
    int expectedDeliveryMins = defaultExpectedDeliveryMins,
  }) {
    final items = cartItems.map(OrderItem.fromCartItem).toList();
    final subtotal = items.fold(0, (acc, i) => acc + i.lineTotal);
    return OrderModel(
      orderId: orderId,
      items: items,
      itemsCount: items.fold(0, (acc, i) => acc + i.quantity),
      subtotal: subtotal,
      deliveryCharges: deliveryCharges,
      total: subtotal + deliveryCharges,
      address: address,
      instructions: instructions,
      paymentMethod: paymentMethod,
      expectedDeliveryMins: expectedDeliveryMins,
    );
  }

  /// Firestore map. `createdAt` = server timestamp unless already known.
  Map<String, dynamic> toMap() => {
    'orderId': orderId,
    'items': items.map((i) => i.toMap()).toList(),
    'itemsCount': itemsCount,
    'subtotal': subtotal,
    'deliveryCharges': deliveryCharges,
    'total': total,
    'address': address,
    'instructions': instructions,
    'paymentMethod': paymentMethod,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
    'expectedDeliveryMins': expectedDeliveryMins,
    // Null when location was refused. courierLat / courierLng are NOT
    // written here (the rider app owns them).
    'deliveryLat': deliveryLat,
    'deliveryLng': deliveryLng,
  };

  factory OrderModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final created = map['createdAt'];
    final rawItems = map['items'];
    return OrderModel(
      orderId: (map['orderId'] as num?)?.toInt() ?? int.tryParse(id ?? '') ?? 0,
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map((m) => OrderItem.fromMap(Map<String, dynamic>.from(m)))
                .toList()
          : const [],
      itemsCount: (map['itemsCount'] as num?)?.toInt() ?? 0,
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      deliveryCharges: (map['deliveryCharges'] as num?)?.toInt() ?? 0,
      total: (map['total'] as num?)?.toInt() ?? 0,
      address: map['address'] as String? ?? '',
      instructions: map['instructions'] as String? ?? '',
      paymentMethod: map['paymentMethod'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
      expectedDeliveryMins:
          (map['expectedDeliveryMins'] as num?)?.toInt() ??
          defaultExpectedDeliveryMins,
      deliveryLat: (map['deliveryLat'] as num?)?.toDouble(),
      deliveryLng: (map['deliveryLng'] as num?)?.toDouble(),
      courierLat: (map['courierLat'] as num?)?.toDouble(),
      courierLng: (map['courierLng'] as num?)?.toDouble(),
    );
  }

  /// A copy with a known [createdAt] (fakes / tests).
  OrderModel withCreatedAt(DateTime value) => copyWith(createdAt: value);

  /// A copy with the delivery location set (Pay & Confirm).
  OrderModel withDelivery(LatLng? location) => OrderModel(
    orderId: orderId,
    items: items,
    itemsCount: itemsCount,
    subtotal: subtotal,
    deliveryCharges: deliveryCharges,
    total: total,
    address: address,
    instructions: instructions,
    paymentMethod: paymentMethod,
    createdAt: createdAt,
    expectedDeliveryMins: expectedDeliveryMins,
    deliveryLat: location?.latitude,
    deliveryLng: location?.longitude,
    courierLat: courierLat,
    courierLng: courierLng,
  );

  OrderModel copyWith({
    DateTime? createdAt,
    double? courierLat,
    double? courierLng,
  }) => OrderModel(
    orderId: orderId,
    items: items,
    itemsCount: itemsCount,
    subtotal: subtotal,
    deliveryCharges: deliveryCharges,
    total: total,
    address: address,
    instructions: instructions,
    paymentMethod: paymentMethod,
    createdAt: createdAt ?? this.createdAt,
    expectedDeliveryMins: expectedDeliveryMins,
    deliveryLat: deliveryLat,
    deliveryLng: deliveryLng,
    courierLat: courierLat ?? this.courierLat,
    courierLng: courierLng ?? this.courierLng,
  );
}
