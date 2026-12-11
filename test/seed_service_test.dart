import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/seed_service.dart';
import 'package:smart_canteen/utils/app_constants.dart';

/// SeedService against an in-memory Firestore (fake_cloud_firestore).
void main() {
  late FakeFirebaseFirestore db;
  late SeedService seed;
  final now = DateTime(2026, 12, 11, 12);

  setUp(() {
    db = FakeFirebaseFirestore();
    seed = SeedService(firestore: db);
  });

  Future<int> count(String collection) async =>
      (await db.collection(collection).get()).docs.length;
  Future<int> orderCount() async =>
      (await db.collectionGroup('orders').get()).docs.length;

  Future<void> expectSeededCounts() async {
    expect(await count('categories'), 7);
    expect(await count('products'), 22);
    expect(await count('deals'), 1);
    expect(await count('users'), 7); // + seed_user_bessie (v2)
    expect(await orderCount(), 17);
    expect(await count('reviews'), 9); // + 3 x Bessie Cooper (v2)
  }

  test(
    'meta/seed missing → needsSeed; seed writes everything + meta',
    () async {
      expect(await seed.storedVersion(), 0);
      expect(await seed.needsSeed(), isTrue);

      await seed.seed(now: now);

      await expectSeededCounts();
      final meta = (await db.doc('meta/seed').get()).data()!;
      expect(meta['version'], AppConstants.seedVersion);
      expect((meta['seededAt'] as Timestamp).toDate(), now);
      expect(await seed.needsSeed(), isFalse);
    },
  );

  test('idempotent: seeding again never duplicates anything', () async {
    await seed.seed(now: now);
    await seed.seed(now: now.add(const Duration(hours: 1)));
    await seed.seed(now: now.add(const Duration(hours: 2)));
    await expectSeededCounts();
    // seedIfNeeded does nothing once meta/seed is current.
    expect(await seed.seedIfNeeded(), isFalse);
    await expectSeededCounts();
  });

  test('seedIfNeeded runs when meta/seed is older than seedVersion', () async {
    await db.doc('meta/seed').set({'version': AppConstants.seedVersion - 1});
    expect(await seed.seedIfNeeded(), isTrue);
    await expectSeededCounts();
  });

  test('fixed ids: seed_ prefix (legacy menu ids kept)', () async {
    await seed.seed(now: now);
    final legacy = {
      for (final c in SeedData.legacyCategories) c.$1,
      for (final p in SeedData.legacyProductModels(now)) p.id,
    };
    for (final collection in ['categories', 'products', 'deals', 'reviews']) {
      for (final doc in (await db.collection(collection).get()).docs) {
        if (legacy.contains(doc.id)) continue;
        expect(doc.id, startsWith('seed_'), reason: '$collection/${doc.id}');
      }
    }
    for (final doc in (await db.collection('users').get()).docs) {
      expect(doc.id, startsWith('seed_user_'));
      expect(doc['role'], UserModel.roleUser);
      expect(doc['isSample'], isTrue);
      expect(doc.data().containsKey('adminCode'), isFalse);
    }
    for (final doc in (await db.collectionGroup('orders').get()).docs) {
      expect(doc.id, 'seed_order_${doc['orderId']}');
      expect(doc.reference.parent.parent!.id, startsWith('seed_user_'));
    }
  });

  test('orders, deal and reviews hold the Figma values', () async {
    await seed.seed(now: now);
    final order = OrderModel.fromMap(
      (await db
              .doc('users/${SeedData.steve.id}/orders/seed_order_1947042')
              .get())
          .data()!,
    );
    expect(order.items, hasLength(3));
    expect(order.items.first.name, 'Noodle Ex');
    expect(order.deliveryCharges, 1500);
    expect(order.status, OrderStatus.newOrder);
    expect(order.createdAt, now.subtract(const Duration(minutes: 10)));
    expect(order.expectedDeliveryMins, 20);

    final deal = (await db.doc('deals/${SeedData.dealId}').get()).data()!;
    expect(deal['title'], 'Special Student Deal');
    expect(deal['price'], 900);
    expect(deal['discount'], 100);
    expect(deal['imageAsset'], 'assets/images/bigpizza.png');
    expect(deal['isActive'], isTrue);

    final review = (await db.doc('reviews/seed_review_1').get()).data()!;
    expect(review['userName'], 'Salim Smith');
    expect(review['title'], 'Great Food and Service');
    expect(review['rating'], 5);
    expect(
      (review['createdAt'] as Timestamp).toDate(),
      DateTime(2020, 12, 20, 12),
    );
  });

  test('existing menu: legacy docs untouched, old pizza ids removed, new '
      'docs added', () async {
    // A database seeded by the old menu seed, with an admin edit.
    await db.doc('categories/pizza').set({'name': 'Pizza'});
    await db.doc('products/zinger-burger-0').set({
      'name': 'Zinger Burger',
      'price': 999, // admin edit
      'categoryId': 'burger',
    });
    for (final id in SeedData.legacyPizzaIds) {
      await db.doc('products/$id').set({'name': 'Peri Peri Pizza Small'});
    }

    await seed.seed(now: now);

    final burger = (await db.doc('products/zinger-burger-0').get()).data()!;
    expect(burger['price'], 999);
    for (final id in SeedData.legacyPizzaIds) {
      expect((await db.doc('products/$id').get()).exists, isFalse);
    }
    for (final id in SeedData.pizzaIds) {
      expect((await db.doc('products/$id').get()).exists, isTrue);
    }
    // Only the 2 new categories were added to the existing one.
    expect(await count('categories'), 3);
  });

  test('re-seed resets a changed seeded order and re-creates a deleted '
      'review', () async {
    await seed.seed(now: now);
    final ref = db.doc('users/${SeedData.albert.id}/orders/seed_order_1947034');
    await ref.update({'status': OrderStatus.cancelled});
    await db.doc('reviews/seed_review_6').delete();

    await seed.seed(now: now);

    expect((await ref.get())['status'], OrderStatus.newOrder);
    expect((await db.doc('reviews/seed_review_6').get()).exists, isTrue);
    await expectSeededCounts();
  });

  test(
    'a user signing up is untouched: seeded orders belong to seed users',
    () async {
      await db.doc('users/real-user').set({'fullName': 'New User'});
      await seed.seed(now: now);
      final own = await db.collection('users/real-user/orders').get();
      expect(own.docs, isEmpty);
      expect((await db.doc('users/real-user').get()).data(), {
        'fullName': 'New User',
      });
    },
  );

  group('seed v2: the seeding admin\'s profile', () {
    const uid = 'admin-1';

    test('only EMPTY fields are filled; phone and role never touched; '
        'idempotent', () async {
      await db.doc('users/$uid').set({
        'role': 'admin',
        'phone': '+923001234567',
        'businessName': 'My Own Shop', // filled: kept
        'email': '', // empty: filled
        // address missing: filled
      });

      await seed.seed(now: now, adminUid: uid);
      await seed.seed(now: now, adminUid: uid);

      final doc = (await db.doc('users/$uid').get()).data()!;
      expect(doc['businessName'], 'My Own Shop');
      expect(doc['email'], 'albertflores@mail.com');
      expect(doc['address'], SeedData.address);
      expect(doc['phone'], '+923001234567');
      expect(doc['role'], 'admin');
      expect(doc.containsKey('photoBase64'), isFalse); // asset fallback only
      expect(doc.containsKey('adminCode'), isFalse);
      expect(await count('users'), 7 + 1); // 7 sample customers + the admin
      expect(await count('reviews'), 9);
    });

    test('an admin who edited everything keeps it', () async {
      final mine = {
        'role': 'admin',
        'phone': '+923001234567',
        'businessName': 'A',
        'email': 'a@b.c',
        'address': 'Somewhere',
      };
      await db.doc('users/$uid').set(mine);
      await seed.seed(now: now, adminUid: uid);
      expect((await db.doc('users/$uid').get()).data(), mine);
    });

    test('a missing admin doc is not created', () async {
      await seed.seed(now: now, adminUid: uid);
      expect((await db.doc('users/$uid').get()).exists, isFalse);
    });

    test('v1 databases run the seed again (version 2), Bessie added', () async {
      await db.doc('meta/seed').set({'version': 1});
      expect(await seed.seedIfNeeded(adminUid: uid), isTrue);
      expect(await seed.storedVersion(), 2);
      final bessie = await db.doc('users/seed_user_bessie').get();
      expect(bessie['fullName'], 'Bessie Cooper');
      expect(bessie['role'], 'user');
      expect(bessie['isSample'], isTrue);
      final review = (await db.doc('reviews/seed_review_bessie_1').get())
          .data()!;
      expect(review['rating'], 4.5);
      expect(review['title'], 'Trendy Threads');
      expect(
        (review['createdAt'] as Timestamp).toDate(),
        DateTime(2024, 1, 24, 12),
      );
      expect(await seed.seedIfNeeded(adminUid: uid), isFalse);
    });
  });
}
