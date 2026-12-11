import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/controllers/order_controller.dart';
import 'package:smart_canteen/controllers/payment_controller.dart';
import 'package:smart_canteen/models/cart_item_model.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/data/demo_cart.dart';
import 'package:smart_canteen/services/photo_service.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/formatters.dart';
import 'package:smart_canteen/utils/validators.dart';

import 'helpers/fakes.dart';

/// Demo-cart order (2 x Noodle Ex x3, Rs 500), optionally already dated.
OrderModel _order(int id, DateTime? createdAt, {int mins = 20}) {
  final order = OrderModel.fromCart(
    orderId: id,
    cartItems: DemoCart.items(),
    deliveryCharges: 100,
    address: 'A',
    instructions: 'I',
    paymentMethod: PaymentMethod.paypal.name,
    expectedDeliveryMins: mins,
  );
  return createdAt == null ? order : order.withCreatedAt(createdAt);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  group('Ongoing / History split', () {
    final created = DateTime(2026, 11, 26, 12);

    test('a new order is ongoing; status decides, not time', () {
      final order = _order(1, created);
      expect(order.status, OrderStatus.newOrder);
      expect(order.isOngoing, isTrue);
      // Long past the expected time it is still ongoing until an admin
      // changes the status.
      expect(_order(1, DateTime(2020)).isOngoing, isTrue);
      expect(order.copyWith(status: OrderStatus.processing).isOngoing, isTrue);
      expect(order.copyWith(status: OrderStatus.delivered).isOngoing, isFalse);
      expect(order.copyWith(status: OrderStatus.cancelled).isOngoing, isFalse);
    });

    test('status parse: missing (old orders) / unknown → delivered', () {
      expect(OrderStatus.parse(null), OrderStatus.delivered);
      expect(OrderStatus.parse('shipped'), OrderStatus.delivered);
      expect(OrderStatus.parse('processing'), OrderStatus.processing);
      final old = OrderModel.fromMap(const {'orderId': 7});
      expect(old.status, OrderStatus.delivered);
    });

    test('toMap writes status + statusUpdatedAt, round trip', () {
      final at = DateTime(2026, 11, 26, 12, 5);
      final order = _order(
        1,
        created,
      ).copyWith(status: OrderStatus.processing, statusUpdatedAt: at);
      final map = order.toMap();
      expect(map['status'], OrderStatus.processing);
      final back = OrderModel.fromMap(map, userId: 'u1');
      expect(back.status, OrderStatus.processing);
      expect(back.statusUpdatedAt, at);
      expect(back.userId, 'u1');
      // A just-placed order: status new + server timestamp.
      expect(_order(2, null).toMap()['status'], OrderStatus.newOrder);
      expect(_order(2, null).toMap()['statusUpdatedAt'], isA<FieldValue>());
    });

    test('split by status keeps newest-first order inside each list', () {
      final orders = [
        _order(5, created),
        _order(4, created).copyWith(status: OrderStatus.delivered),
        _order(3, created).copyWith(status: OrderStatus.processing),
        _order(2, created).copyWith(status: OrderStatus.cancelled),
        _order(1, null),
      ];
      final split = OrderModel.split(orders);
      expect(split.ongoing.map((o) => o.orderId), [5, 3, 1]);
      expect(split.history.map((o) => o.orderId), [4, 2]);
      expect(OrderModel.split(const []).ongoing, isEmpty);
    });
  });

  group('Order mapping', () {
    test('fromCart: items, itemsCount, subtotal, total, method name', () {
      final cart = [
        const CartItem(
          id: 'p1',
          name: 'Pizza',
          price: 500,
          image: 'img/p.png',
          quantity: 2,
        ),
        const CartItem(id: 'b1', name: 'Burger', price: 450, image: 'img/b'),
      ];
      final order = OrderModel.fromCart(
        orderId: 1947034,
        cartItems: cart,
        deliveryCharges: 100,
        address: 'House 1, Lahore',
        instructions: 'Ring twice',
        paymentMethod: PaymentMethod.googlePay.name,
      );
      expect(order.items, hasLength(2));
      expect(order.items.first.name, 'Pizza');
      expect(order.items.first.price, 500);
      expect(order.items.first.quantity, 2);
      expect(order.items.first.image, 'img/p.png');
      expect(order.items.first.productId, 'p1');
      expect(order.itemsCount, 3);
      expect(order.subtotal, 1450);
      expect(order.deliveryCharges, 100);
      expect(order.total, 1550);
      expect(order.paymentMethod, 'googlePay');
      expect(order.expectedDeliveryMins, 20);
      expect(order.createdAt, isNull);
    });

    test('toMap: server timestamp, enum name only, no card data', () {
      final map = _order(1947034, null).toMap();
      expect(map.keys.toSet(), {
        'orderId',
        'items',
        'itemsCount',
        'subtotal',
        'deliveryCharges',
        'total',
        'address',
        'instructions',
        'paymentMethod',
        'createdAt',
        'expectedDeliveryMins',
        // Track Order: where the customer was (null if refused). The app
        // never writes courierLat / courierLng (future rider app does).
        'deliveryLat',
        'deliveryLng',
        'status',
        'statusUpdatedAt',
        // Admin Order Summary customer line (task 24).
        'customerName',
        'customerPhone',
      });
      expect(map['deliveryLat'], isNull);
      expect(map.containsKey('courierLat'), isFalse);
      expect(map['orderId'], 1947034);
      expect(map['createdAt'], isA<FieldValue>());
      expect(map['paymentMethod'], 'paypal');
      expect(map['expectedDeliveryMins'], 20);
      final item = (map['items'] as List).first as Map<String, dynamic>;
      expect(item.keys.toSet(), {
        'name',
        'price',
        'quantity',
        'image',
        'productId',
      });
      final text = map.toString().toLowerCase();
      expect(text, isNot(contains('cvv')));
      expect(text, isNot(contains('card number')));
    });

    test('fromMap round trip (Timestamp → DateTime)', () {
      final created = DateTime(2026, 3, 5, 9, 30);
      final map = _order(1234567, created).toMap();
      final back = OrderModel.fromMap(map, id: '1234567');
      expect(back.orderId, 1234567);
      expect(back.createdAt, created);
      expect(back.items.length, 2);
      expect(back.itemsCount, 6);
      expect(back.subtotal, 3000);
      expect(back.total, 3100);
      expect(back.address, 'A');
      expect(back.instructions, 'I');
      expect(back.paymentMethod, 'paypal');
      // Missing fields fall back safely; id from the doc id.
      final sparse = OrderModel.fromMap(const {}, id: '7654321');
      expect(sparse.orderId, 7654321);
      expect(sparse.items, isEmpty);
      expect(sparse.expectedDeliveryMins, 20);
    });

    test('OrderController.buildOrder uses cart, address, instructions', () {
      final cart = Get.put(CartController(initialItems: DemoCart.items()));
      final order = OrderController(
        cart,
        FakeAuthService(),
        PaymentController(),
        FakeOrderService(),
      );
      order.addressController.text = '  House 1, Lahore ';
      order.instructionsController.text = 'Leave at the gate';
      final built = order.buildOrder(PaymentMethod.card);
      expect(built.orderId, order.orderId);
      expect(built.itemsCount, 6);
      expect(built.subtotal, 3000);
      expect(built.deliveryCharges, 100);
      expect(built.total, order.total);
      expect(built.address, 'House 1, Lahore');
      expect(built.instructions, 'Leave at the gate');
      expect(built.paymentMethod, 'card');
    });
  });

  group('Profile helpers', () {
    test('Formatters', () {
      expect(Formatters.date(DateTime(2026, 3, 5)), '05-03-2026');
      expect(Formatters.date(DateTime(2026, 12, 31)), '31-12-2026');
      expect(Formatters.rupees(3100), 'Rs 3,100');
    });

    test('optional email', () {
      expect(Validators.optionalEmail(''), isNull);
      expect(Validators.optionalEmail('  '), isNull);
      expect(Validators.optionalEmail('a@b.co'), isNull);
      expect(Validators.optionalEmail('steve@gmail.com'), isNull);
      expect(Validators.optionalEmail('steve'), AppStrings.invalidEmail);
      expect(Validators.optionalEmail('steve@gmail'), AppStrings.invalidEmail);
      expect(Validators.optionalEmail('a b@c.com'), AppStrings.invalidEmail);
    });

    test('photo: 500 KB base64 limit, decode', () {
      final small = Uint8List.fromList(List.filled(1000, 7));
      final encoded = PhotoService.encode(small)!;
      expect(PhotoService.decode(encoded), small);
      // 400 KB of bytes → ~546 KB base64 → rejected.
      expect(PhotoService.encode(Uint8List(400 * 1024)), isNull);
      // ~375 KB of bytes → exactly 500 KB base64 → accepted.
      expect(PhotoService.encode(Uint8List(384000)), isNotNull);
      expect(PhotoService.decode(''), isNull);
      expect(PhotoService.decode('%%%not base64'), isNull);
    });

    test('UserModel email + photoBase64 map round trip', () {
      const user = UserModel(
        uid: 'u',
        fullName: 'A',
        phone: '+92300',
        addressLine: '',
        city: '',
        state: '',
        zipCode: '',
        country: '',
        email: 'a@b.co',
        photoBase64: 'abc',
      );
      final back = UserModel.fromMap(user.toMap(), uid: 'u');
      expect(back.email, 'a@b.co');
      expect(back.photoBase64, 'abc');
      expect(back.hasPhoto, isTrue);
      // Old documents without the fields still load.
      final old = UserModel.fromMap(const {'fullName': 'B'});
      expect(old.email, '');
      expect(old.photoBase64, '');
      expect(old.hasPhoto, isFalse);
    });
  });
}
