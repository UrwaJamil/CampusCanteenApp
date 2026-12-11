import 'package:flutter_test/flutter_test.dart';

import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/models/product_model.dart';
import 'package:smart_canteen/data/demo_cart.dart';

const _pizza = ProductModel(
  id: 'p1',
  name: 'Pizza',
  price: 500,
  imageAsset: 'x',
);
const _burger = ProductModel(
  id: 'b1',
  name: 'Burger',
  price: 450,
  imageAsset: 'y',
);

void main() {
  group('CartController', () {
    test('starts empty without a seed', () {
      final cart = CartController();
      expect(cart.isEmpty, isTrue);
      expect(cart.totalItems, 0);
      expect(cart.totalPrice, 0);
    });

    test('temporary seed: 2 x Noodle Ex, Rs 500, qty 3', () {
      final cart = CartController(initialItems: DemoCart.items());
      expect(cart.items.length, 2);
      expect(cart.items.map((i) => i.id).toSet().length, 2);
      expect(cart.totalItems, 6);
      expect(cart.totalPrice, 3000);
    });

    test('addItem adds and merges the same product', () {
      final cart = CartController();
      cart.addItem(_pizza, 2);
      cart.addItem(_burger);
      cart.addItem(_pizza, 3);
      expect(cart.items.length, 2);
      expect(cart.items.firstWhere((i) => i.id == 'p1').quantity, 5);
      expect(cart.totalItems, 6);
      expect(cart.totalPrice, 5 * 500 + 450);
    });

    test('addItem ignores a quantity below 1', () {
      final cart = CartController();
      cart.addItem(_pizza, 0);
      expect(cart.isEmpty, isTrue);
    });

    test('increment / decrement (minimum 1)', () {
      final cart = CartController()..addItem(_pizza);
      cart.increment('p1');
      cart.increment('p1');
      expect(cart.items.single.quantity, 3);
      cart.decrement('p1');
      cart.decrement('p1');
      cart.decrement('p1');
      expect(cart.items.single.quantity, 1);
      expect(cart.totalPrice, 500);
      // Unknown ids are ignored.
      cart.increment('nope');
      cart.decrement('nope');
      expect(cart.items.single.quantity, 1);
    });

    test('remove deletes the line and updates totals', () {
      final cart = CartController()
        ..addItem(_pizza, 2)
        ..addItem(_burger);
      cart.remove('p1');
      expect(cart.items.single.id, 'b1');
      expect(cart.totalItems, 1);
      expect(cart.totalPrice, 450);
      cart.remove('b1');
      expect(cart.isEmpty, isTrue);
    });
  });
}
