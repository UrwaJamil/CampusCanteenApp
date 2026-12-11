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

/// `orders.status` values. Set to [newOrder] when the user places the
/// order; changed only by admins (with `statusUpdatedAt`).
class OrderStatus {
  OrderStatus._();

  static const String newOrder = 'new';
  static const String processing = 'processing';
  static const String delivered = 'delivered';
  static const String cancelled = 'cancelled';

  static const List<String> all = [newOrder, processing, delivered, cancelled];

  /// Profile "Ongoing" = new + processing; "History" = delivered +
  /// cancelled.
  static bool isOngoing(String status) =>
      status == newOrder || status == processing;

  /// Orders saved before statuses existed have no status: they are all in
  /// the past, so they read as [delivered]. Unknown values too.
  static String parse(Object? value) =>
      value is String && all.contains(value) ? value : delivered;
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
    this.status = OrderStatus.newOrder,
    this.statusUpdatedAt,
    this.userId = '',
    this.customerName = '',
    this.customerPhone = '',
    this.docId = '',
  });

  /// Customer's name / phone at Pay & Confirm (admin Order Summary).
  /// '' on orders saved before these fields existed (the admin screen then
  /// reads users/{userId}).
  final String customerName;
  final String customerPhone;

  /// Firestore doc id as read ('' = not read from Firestore). Not a stored
  /// field. Orders placed in the app use the order id; seeded ones
  /// `seed_order_<orderId>`. Always address the doc through [docKey].
  final String docId;

  /// The doc id of this order: [docId], or the order id when unknown.
  String get docKey => docId.isNotEmpty ? docId : '$orderId';

  /// `userId/docKey`: unique across all users (list keys).
  String get path => '$userId/$docKey';

  static const int defaultExpectedDeliveryMins = 20;

  /// [OrderStatus] value.
  final String status;

  /// Server time of the last status change (= createdAt for a new order).
  /// Null while pending.
  final DateTime? statusUpdatedAt;

  /// Owner uid, taken from the doc PATH (`users/{uid}/orders/...`) when
  /// read through the admin collectionGroup query. Not a stored field.
  final String userId;

  bool get isOngoing => OrderStatus.isOngoing(status);
  bool get isCancelled => status == OrderStatus.cancelled;
  bool get isDelivered => status == OrderStatus.delivered;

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

  /// Splits [orders] by status (ongoing = new + processing, history =
  /// delivered + cancelled), keeping their relative order (the stream is
  /// already newest first).
  static ({List<OrderModel> ongoing, List<OrderModel> history}) split(
    Iterable<OrderModel> orders,
  ) {
    final ongoing = <OrderModel>[];
    final history = <OrderModel>[];
    for (final order in orders) {
      (order.isOngoing ? ongoing : history).add(order);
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
    String customerName = '',
    String customerPhone = '',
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
      customerName: customerName,
      customerPhone: customerPhone,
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
    'status': status,
    'statusUpdatedAt': statusUpdatedAt != null
        ? Timestamp.fromDate(statusUpdatedAt!)
        : FieldValue.serverTimestamp(),
    'customerName': customerName,
    'customerPhone': customerPhone,
  };

  /// [userId]: owner uid from the doc path (admin collectionGroup reads).
  factory OrderModel.fromMap(
    Map<String, dynamic> map, {
    String? id,
    String userId = '',
  }) {
    final created = map['createdAt'];
    final statusAt = map['statusUpdatedAt'];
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
      status: OrderStatus.parse(map['status']),
      statusUpdatedAt: statusAt is Timestamp ? statusAt.toDate() : null,
      userId: userId,
      customerName: map['customerName'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      docId: id ?? '',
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
    status: status,
    statusUpdatedAt: statusUpdatedAt,
    userId: userId,
    customerName: customerName,
    customerPhone: customerPhone,
    docId: docId,
  );

  OrderModel copyWith({
    DateTime? createdAt,
    double? courierLat,
    double? courierLng,
    String? status,
    DateTime? statusUpdatedAt,
    String? userId,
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
    status: status ?? this.status,
    statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
    userId: userId ?? this.userId,
    customerName: customerName,
    customerPhone: customerPhone,
    docId: docId,
  );
}
