import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/admin_dashboard_controller.dart';
import 'package:smart_canteen/controllers/admin_order_actions.dart';
import 'package:smart_canteen/controllers/admin_order_summary_controller.dart';
import 'package:smart_canteen/controllers/admin_orders_controller.dart';
import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/data/demo_cart.dart';
import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/deal_model.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/formatters.dart';
import 'package:smart_canteen/views/admin_deals/deals_list_view.dart';
import 'package:smart_canteen/views/admin_order_summary/admin_order_summary_view.dart';
import 'package:smart_canteen/views/admin_shell/admin_shell_view.dart';
import 'package:smart_canteen/views/create_deal/create_deal_view.dart';
import 'package:smart_canteen/widgets/admin_order_card.dart';
import 'package:smart_canteen/widgets/admin_order_list_card.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/custom_bottom_nav_bar.dart';
import 'package:smart_canteen/widgets/deal_card.dart';
import 'package:smart_canteen/widgets/home_deal_card.dart';
import 'package:smart_canteen/widgets/order_summary_row.dart';
import 'package:smart_canteen/widgets/stat_card.dart';
import 'package:smart_canteen/widgets/status_badge.dart';

import 'helpers/fakes.dart';

const _uid = 'user-a';

OrderModel _order(int id, DateTime createdAt, String status) =>
    OrderModel.fromCart(
      orderId: id,
      cartItems: DemoCart.items(),
      deliveryCharges: 100,
      address: 'Hostel 4',
      instructions: 'Ring twice',
      paymentMethod: PaymentMethod.paypal.name,
    ).copyWith(
      createdAt: createdAt,
      statusUpdatedAt: createdAt,
      status: status,
    );

Future<void> _admin() async {
  final auth = registerFakeAuth();
  auth.profile = auth.profile.copyWith(role: UserModel.roleAdmin);
  await auth.loadRole(FakeAuthService.user.uid);
}

Future<void> _pump(WidgetTester tester, String route) async {
  await tester.pumpWidget(SmartCanteenApp(initialRoute: route));
  await tester.pumpAndSettle();
}

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Future<void> _openOrdersTab(WidgetTester tester) async {
  await _pump(tester, AppRoutes.adminShell);
  await tester.tap(
    find.descendant(
      of: find.byType(CustomBottomNavBar),
      matching: find.text(AppStrings.orders),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps [text] inside the open confirm dialog.
Future<void> _confirm(WidgetTester tester, String text) async {
  await tester.tap(
    find.descendant(of: find.byType(Dialog), matching: find.text(text)),
  );
  await tester.pumpAndSettle();
}

int _stat(WidgetTester tester, String key) =>
    tester.widget<StatCard>(find.byKey(ValueKey(key))).value;

void main() {
  tearDown(Get.reset);

  group('Status transitions', () {
    test(
      'new → processing / cancelled, processing → delivered / cancelled',
      () {
        const s = OrderStatus.all;
        final allowed = {
          for (final from in s)
            for (final to in s)
              if (AdminOrderActions.canChange(from, to)) '$from>$to',
        };
        expect(allowed, {
          '${OrderStatus.newOrder}>${OrderStatus.processing}',
          '${OrderStatus.newOrder}>${OrderStatus.cancelled}',
          '${OrderStatus.processing}>${OrderStatus.delivered}',
          // Running Orders sheet "Cancel".
          '${OrderStatus.processing}>${OrderStatus.cancelled}',
        });
      },
    );
  });

  group('Period filters', () {
    final now = DateTime(2026, 6, 15, 12);
    final orders = [
      _order(1, now.subtract(const Duration(hours: 1)), OrderStatus.newOrder),
      _order(2, DateTime(2026, 6, 14, 23), OrderStatus.newOrder), // yesterday
      _order(3, now.subtract(const Duration(days: 6)), OrderStatus.delivered),
      _order(4, now.subtract(const Duration(days: 8)), OrderStatus.delivered),
      _order(5, now.subtract(const Duration(days: 29)), OrderStatus.cancelled),
      _order(6, now.subtract(const Duration(days: 31)), OrderStatus.delivered),
      OrderModel.fromCart(
        orderId: 7, // just placed: createdAt still pending → counts as now
        cartItems: DemoCart.items(),
        deliveryCharges: 100,
        address: '',
        instructions: '',
        paymentMethod: PaymentMethod.paypal.name,
      ),
    ];

    List<int> ids(OrderPeriod p) => AdminOrdersController.filterByPeriod(
      orders,
      p,
      now,
    ).map((o) => o.orderId).toList();

    test('Day = today only', () => expect(ids(OrderPeriod.day), [1, 7]));
    test(
      'Week = last 7 days',
      () => expect(ids(OrderPeriod.week), [1, 2, 3, 7]),
    );
    test(
      'Month = last 30 days',
      () => expect(ids(OrderPeriod.month), [1, 2, 3, 4, 5, 7]),
    );
  });

  group('Deal pricing', () {
    DealModel deal(int price, int discount) => DealModel(
      id: 'd',
      title: 'T',
      productIds: const ['a', 'b'],
      itemNames: const ['A', 'B'],
      price: price,
      discount: discount,
    );

    test('finalPrice = price − discount', () {
      expect(deal(900, 100).finalPrice, 800);
      expect(deal(900, 100).hasDiscount, isTrue);
      expect(deal(900, 0).finalPrice, 900);
      expect(deal(900, 0).hasDiscount, isFalse);
    });

    test('negative discount ignored, never below 0', () {
      expect(deal(900, -50).finalPrice, 900);
      expect(deal(900, 2000).finalPrice, 0);
    });

    test('itemsText and map round trip', () {
      final d = deal(900, 100);
      expect(d.itemsText, 'A, B');
      final back = DealModel.fromMap(d.toMap()..remove('createdAt'), id: 'd');
      expect(back.productIds, d.productIds);
      expect(back.itemNames, d.itemNames);
      expect(back.finalPrice, 800);
      expect(back.isActive, isTrue);
    });

    test('seeded deal: Rs 900 − 100 = Rs 800, active, pizza + burger', () {
      final d = SeedData.deal(DateTime(2026));
      expect(d.id, 'seed_deal_student');
      expect(d.title, AppStrings.specialStudentDeal);
      expect(d.productIds, ['seed_pizza_1', 'zinger-burger-0']);
      expect(d.itemNames, [
        AppStrings.periPeriPizzaSmall,
        AppStrings.zingerBurger,
      ]);
      expect(d.finalPrice, 800);
      expect(d.imageAsset, AppAssets.bigPizza);
      expect(d.isActive, isTrue);
    });
  });

  group('Seeded data (Firestore)', () {
    test('17 orders, ids 1947034…1947050, doc ids seed_order_*', () {
      final now = DateTime(2026, 12, 11, 12);
      final orders = SeedData.orders(now);
      expect(orders, hasLength(17));
      expect(
        orders.map((o) => o.order.orderId),
        List.generate(17, (i) => 1947034 + i),
      );
      for (final (:userId, :order) in orders) {
        expect(userId, startsWith('seed_user_'));
        expect(order.docKey, 'seed_order_${order.orderId}');
        expect(order.address, SeedData.address);
        expect(order.instructions, SeedData.instructions);
        expect(order.paymentMethod, 'card');
        expect(order.expectedDeliveryMins, 20);
        // Recent: within the last 6 days, never in the future.
        expect(order.createdAt!.isAfter(now), isFalse);
        expect(now.difference(order.createdAt!).inDays, lessThanOrEqualTo(6));
        expect(order.statusUpdatedAt!.isBefore(order.createdAt!), isFalse);
        expect(order.total, order.subtotal + order.deliveryCharges);
      }
      int count(String s) => orders.where((o) => o.order.status == s).length;
      expect(count(OrderStatus.newOrder), 5);
      expect(count(OrderStatus.processing), 7);
      expect(count(OrderStatus.delivered), 4);
      expect(count(OrderStatus.cancelled), 1);

      // Albert Flores (Figma "User profile"): 4 ongoing + 4 history, each
      // 3 x Noodle Ex = Items 3, Rs 1,500.
      final albert = orders
          .where((o) => o.userId == SeedData.albert.id)
          .take(8)
          .map((o) => o.order)
          .toList();
      expect(albert.where((o) => o.isOngoing), hasLength(4));
      expect(albert.where((o) => o.isDelivered), hasLength(4));
      for (final o in albert) {
        expect(o.items.single.name, AppStrings.noodleEx);
        expect(o.itemsCount, 3);
        expect(o.total, 1500);
      }

      // Admin Order Summary example (Steve Harvey).
      final summary = orders[8].order;
      expect(summary.customerName, 'Steve Harvey');
      expect(summary.items, hasLength(3));
      expect(summary.items.map((i) => i.lineTotal), [1500, 1500, 1500]);
      expect(summary.deliveryCharges, 1500);
      expect(summary.status, OrderStatus.newOrder);

      // Running Orders: the 5 Breakfast items, one per order.
      final running = orders.sublist(9, 14).map((o) => o.order).toList();
      expect(running.map((o) => o.status).toSet(), {OrderStatus.processing});
      expect(running.map((o) => o.items.single.name), [
        for (final b in SeedData.breakfastItems) b.$2,
      ]);
      expect(running.map((o) => o.customerName), [
        'Tanbir Ahmed',
        'Salim Smith',
        'Pabel Vuiya',
        'Steve Harvey',
        'Albert Flores',
      ]);

      // Order requests within 20 minutes; Royal Bengol cancelled 20 min ago.
      for (final o in orders.sublist(14, 16)) {
        expect(o.order.status, OrderStatus.newOrder);
        expect(
          now.difference(o.order.createdAt!).inMinutes,
          lessThanOrEqualTo(20),
        );
      }
      expect(orders.sublist(14, 16).map((o) => o.order.customerName), [
        'Tanbir Ahmed',
        'Pabel Vuiya',
      ]);
      final royal = orders.last.order;
      expect(royal.customerName, 'Royal Bengol');
      expect(royal.status, OrderStatus.cancelled);
      expect(now.difference(royal.statusUpdatedAt!).inMinutes, 20);
    });

    test('sample customers: role user, isSample, no adminCode', () {
      final now = DateTime(2026);
      expect(SeedData.customers.map((c) => c.name), [
        'Albert Flores',
        'Steve Harvey',
        'Tanbir Ahmed',
        'Salim Smith',
        'Royal Bengol',
        'Pabel Vuiya',
        'Bessie Cooper', // seed v2
      ]);
      for (final c in SeedData.customers) {
        final doc = SeedData.customerDoc(c, now);
        expect(c.id, startsWith('seed_user_'));
        expect(doc['role'], UserModel.roleUser);
        expect(doc['isSample'], isTrue);
        expect(doc.containsKey('adminCode'), isFalse);
        final user = UserModel.fromMap(doc, uid: c.id);
        expect(
          [user.addressLine, user.city, user.state, user.zipCode].join(', '),
          SeedData.address,
        );
      }
      expect(SeedData.albert.email, 'albertflores@mail.com');
      expect(SeedData.albert.phone, '+000 000 0000 00');
      expect([
        for (final c in SeedData.customers.skip(1)) c.phone,
      ], List.generate(6, (i) => '+92300000000${i + 1}'));
      expect(SeedData.bessie.id, 'seed_user_bessie');
    });

    testWidgets('Dashboard: real counts and new orders from the seed', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      expect(_stat(tester, 'stat-total'), 17);
      expect(_stat(tester, 'stat-completed'), 4);
      final dashboard = Get.find<AdminDashboardController>();
      expect(dashboard.runningCount, 7);
      expect(dashboard.requestCount, 5);
      expect(dashboard.newOrders, hasLength(5));
      // Newest first: Albert Flores' order of 5 minutes ago.
      expect(dashboard.newOrders.first.orderId, 1947034);
    });

    testWidgets('Dashboard Cancel on a seeded order writes Firestore', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      await tester.tap(
        find.descendant(
          of: find.byType(AdminOrderCard).first,
          matching: find.text(AppStrings.cancel),
        ),
      );
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.cancelOrder);
      expect(fakes.orders.statusUpdates.single, (
        SeedData.albert.id,
        1947034,
        OrderStatus.cancelled,
      ));
      expect(Get.find<AdminDashboardController>().newOrders, hasLength(4));
      expect(find.text(AppStrings.orderCancelled), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('empty Firestore: empty states', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openOrdersTab(tester);
      expect(find.byType(AdminOrderListCard), findsNothing);
      expect(find.text(AppStrings.noOrdersInPeriod), findsOneWidget);
    });
  });

  group('Admin Orders tab', () {
    testWidgets('Figma positions; the 17 seeded orders (all within the '
        'week / month)', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _openOrdersTab(tester);

      final toggle = tester.getRect(
        find.byKey(const ValueKey('orders-period-toggle')),
      );
      expect(toggle.top, 133); // useScreen adds the 44 status bar
      expect(toggle.left, 16);
      expect(toggle.right, 375 - 16);
      expect(toggle.height, 40);
      expect(find.text(AppStrings.week), findsOneWidget);

      final cards = find.byType(AdminOrderListCard);
      expect(cards, findsWidgets);
      final first = tester.getRect(cards.at(0));
      final second = tester.getRect(cards.at(1));
      expect(first.left, 16);
      expect(first.right, 375 - 16);
      expect(second.top - first.bottom, 10);
      expect(
        find.descendant(
          of: cards.first,
          matching: find.text(Formatters.rupees(1500)),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<StatusBadge>(
          find.descendant(of: cards.first, matching: find.byType(StatusBadge)),
        ),
        isA<StatusBadge>().having((b) => b.status, 'status', 'new'),
      );
      final badge = tester.getSize(
        find.descendant(of: cards.first, matching: find.byType(StatusBadge)),
      );
      expect(badge, const Size(80, 24));

      int listed() => tester
          .widget<ListView>(find.byType(ListView).last)
          .semanticChildCount!;
      expect(listed(), 17); // Week
      await tester.tap(find.text(AppStrings.month));
      await tester.pumpAndSettle();
      expect(listed(), 17);
      // Day: at least the orders of the last 5 minutes.
      await tester.tap(find.text(AppStrings.day));
      await tester.pumpAndSettle();
      expect(listed(), inInclusiveRange(1, 16));
    });

    testWidgets('real orders filtered by Day / Week / Month', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      final now = clock.now();
      fakes.orders
        ..seed(_uid, _order(1, now.subtract(const Duration(minutes: 5)), 'new'))
        ..seed(_uid, _order(2, now.subtract(const Duration(days: 3)), 'new'))
        ..seed(_uid, _order(3, now.subtract(const Duration(days: 20)), 'new'))
        ..seed(_uid, _order(4, now.subtract(const Duration(days: 40)), 'new'));
      await _openOrdersTab(tester);
      int count() => find.byType(AdminOrderListCard).evaluate().length;
      expect(count(), 2); // Week (default)
      await tester.tap(find.text(AppStrings.day));
      await tester.pumpAndSettle();
      expect(count(), 1);
      await tester.tap(find.text(AppStrings.month));
      await tester.pumpAndSettle();
      expect(count(), 3);
    });
  });

  group('Admin Order Summary', () {
    testWidgets('real order: Figma layout only (no status buttons, no '
        'badge, no customer line, no bottom bar)', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.orders.seed(_uid, _order(1000001, clock.now(), 'new'));
      await _openOrdersTab(tester);
      await tester.tap(find.text(AppStrings.viewDetails));
      await tester.pumpAndSettle();
      final view = find.byType(AdminOrderSummaryView);
      expect(view, findsOneWidget);
      Finder inView(Finder f) => find.descendant(of: view, matching: f);

      // Same frame as the user Order Summary: back 52 / x 25, id 115 /
      // x 27, first row 142 (sides 18).
      expect(
        tester.getTopLeft(inView(find.byType(BackSquareButton))),
        const Offset(25, 52),
      );
      final id = inView(find.textContaining(AppStrings.orderIdLabel));
      expect(tester.getTopLeft(id), const Offset(27, 115));
      final rows = inView(find.byType(OrderSummaryRow));
      final first = tester.getRect(rows.first);
      expect(first.top, 142);
      expect(first.left, 18);
      expect(first.right, 375 - 18);
      expect(find.text(AppStrings.deliveryCharges), findsOneWidget);
      expect(find.text(AppStrings.addDeliveryAddress), findsOneWidget);
      expect(find.text('Hostel 4'), findsOneWidget);
      expect(find.text(AppStrings.deliveryInstructions), findsOneWidget);
      expect(find.text('Ring twice'), findsOneWidget);
      final total = tester.getRect(find.byKey(const ValueKey('aos-total')));
      expect(total.right, 375 - 18);
      expect(find.text('Rs 3,100'), findsOneWidget); // demo cart + 100

      // Nothing else.
      expect(
        tester
            .widget<Scaffold>(inView(find.byType(Scaffold)).first)
            .bottomNavigationBar,
        isNull,
      );
      expect(inView(find.byType(StatusBadge)), findsNothing);
      expect(inView(find.byType(ElevatedButton)), findsNothing);
      expect(find.text(AppStrings.accept), findsNothing);
      expect(find.text(AppStrings.markAsDelivered), findsNothing);
      expect(find.text(FakeAuthService.user.fullName), findsNothing);
    });

    testWidgets('status methods are kept on the controller (unwired)', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.orders.seed(_uid, _order(1000001, clock.now(), 'new'));
      await _openOrdersTab(tester);
      await tester.tap(find.text(AppStrings.viewDetails));
      await tester.pumpAndSettle();
      final c = Get.find<AdminOrderSummaryController>();

      unawaited(c.accept());
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.accept);
      expect(fakes.orders.statusUpdates.single, (
        _uid,
        1000001,
        OrderStatus.processing,
      ));
      await _flushSnackbar(tester);
      expect(c.status, OrderStatus.processing); // followed live

      unawaited(c.markDelivered());
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.markAsDelivered);
      expect(fakes.orders.statusUpdates.last.$3, OrderStatus.delivered);
      await _flushSnackbar(tester);
      expect(c.status, OrderStatus.delivered);
    });

    testWidgets('seeded Figma example (Steve Harvey): three "Noodle Ex (3)" '
        'rows, Delivery Charges Rs 1,500, stored total', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      final order = fakes.orders.allOrders.firstWhere(
        (o) => o.orderId == 1947042,
      );
      Get.toNamed(AppRoutes.adminOrderSummary, arguments: order);
      await tester.pumpAndSettle();
      final view = find.byType(AdminOrderSummaryView);
      Finder inView(Finder f) => find.descendant(of: view, matching: f);

      final line = AppStrings.orderItemLabel(AppStrings.noodleEx, 3);
      expect(inView(find.text(line)), findsNWidgets(3));
      final rows = inView(find.byType(OrderSummaryRow));
      expect(rows, findsNWidgets(4)); // 3 items + Delivery Charges
      for (var i = 0; i < 4; i++) {
        expect(
          find.descendant(of: rows.at(i), matching: find.text('Rs 1,500')),
          findsOneWidget,
        );
      }
      expect(find.text(SeedData.address), findsOneWidget);
      expect(find.text(SeedData.instructions), findsOneWidget);
      expect(find.text('Rs 6,000'), findsOneWidget); // 3 x 1,500 + 1,500
      expect(find.text('Steve Harvey'), findsNothing);
      expect(tester.takeException(), isNull);

      // Kept controller method: written to Firestore like any order.
      unawaited(Get.find<AdminOrderSummaryController>().accept());
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.accept);
      expect(fakes.orders.statusUpdates.single, (
        SeedData.steve.id,
        1947042,
        OrderStatus.processing,
      ));
      await _flushSnackbar(tester);
      expect(
        Get.find<AdminOrderSummaryController>().status,
        OrderStatus.processing,
      );
    });
  });

  group('Deals', () {
    testWidgets('list shows the seeded deal; the switch writes Firestore', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminDeals);
      expect(find.byType(DealsListView), findsOneWidget);
      final card = find.byType(DealCard);
      expect(card, findsOneWidget);
      expect(tester.getRect(card).left, 16);
      expect(tester.getRect(card).right, 375 - 16);
      expect(find.text(AppStrings.specialStudentDeal), findsOneWidget);
      expect(find.text(AppStrings.price(800)), findsOneWidget);
      expect(find.text(AppStrings.price(900)), findsOneWidget); // struck

      await tester.tap(
        find.byKey(const ValueKey('deal-active-${SeedData.dealId}')),
      );
      await tester.pumpAndSettle();
      expect(fakes.menu.deals.single.isActive, isFalse);
      expect(fakes.menu.dealWrites.single.id, SeedData.dealId);
    });

    testWidgets('no deals in Firestore → empty state', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _pump(tester, AppRoutes.adminDeals);
      expect(find.byType(DealCard), findsNothing);
      expect(find.text(AppStrings.noDealsYet), findsOneWidget);
    });

    testWidgets('Create a Deal: validation, item picker, saved without '
        'waiting for the server', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _pump(tester, AppRoutes.adminDeals);
      await tester.tap(find.byKey(const ValueKey('admin-add-deal')));
      await tester.pumpAndSettle();
      expect(find.byType(CreateDealView), findsOneWidget);
      expect(find.text(AppStrings.createADeal), findsOneWidget);

      // Button: sides 16, 46 high, top 714.
      final save = tester.getRect(
        find.byKey(const ValueKey('deal-save-button')),
      );
      expect(save.left, 16);
      expect(save.height, 46);
      expect(save.top, 714);
      expect(
        tester.getSize(find.byKey(const ValueKey('deal-photo-box'))).height,
        92,
      );

      // Empty form → errors, nothing written.
      await tester.tap(find.byKey(const ValueKey('deal-save-button')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.selectAtLeastTwo), findsOneWidget);
      expect(fakes.menu.writesStarted, 0);

      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('deal-title-field')),
          matching: find.byType(TextField),
        ),
        'Combo',
      );
      // Picker: search, tick 2, Done.
      await tester.tap(find.byKey(const ValueKey('deal-items-field')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('picker-search')),
          matching: find.byType(TextField),
        ),
        'zinger',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('picker-item-chicken-roll-0')),
        findsNothing,
      );
      await tester.tap(
        find.byKey(const ValueKey('picker-item-zinger-burger-0')),
      );
      await tester.tap(
        find.byKey(const ValueKey('picker-item-zinger-burger-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('picker-done')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.selectAtLeastTwo), findsNothing);
      expect(
        find.text('${AppStrings.zingerBurger}, ${AppStrings.zingerBurger}'),
        findsOneWidget,
      );

      Future<void> enter(String key, String text) => tester.enterText(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(TextField),
        ),
        text,
      );

      // Discount must be less than the price.
      await enter('deal-price-field', '900');
      await enter('deal-discount-field', '900');
      await tester.tap(find.byKey(const ValueKey('deal-save-button')));
      await tester.pumpAndSettle();
      expect(fakes.menu.writesStarted, 0);

      await enter('deal-discount-field', '100');
      fakes.menu.writeGate = Completer<void>(); // never acknowledged
      await tester.tap(find.byKey(const ValueKey('deal-save-button')));
      await tester.pumpAndSettle();
      expect(find.byType(CreateDealView), findsNothing);
      expect(find.text(AppStrings.dealCreated), findsOneWidget);
      final saved = fakes.menu.dealWrites.single;
      expect(saved.title, 'Combo');
      expect(saved.productIds, ['zinger-burger-0', 'zinger-burger-1']);
      expect(saved.finalPrice, 800);
      await _flushSnackbar(tester);
      // The real deal replaces the sample in the list.
      expect(find.text('Combo'), findsOneWidget);
      expect(find.text(AppStrings.specialStudentDeal), findsNothing);
    });

    testWidgets('edit + delete a real deal', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await fakes.menu.addDeal(
        const DealModel(
          id: '',
          title: 'Old',
          productIds: ['zinger-burger-0', 'chicken-roll-0'],
          itemNames: [AppStrings.zingerBurger, AppStrings.chickenRoll],
          price: 700,
        ),
      );
      await _pump(tester, AppRoutes.adminDeals);
      final id = fakes.menu.deals.single.id;
      await tester.tap(find.byKey(ValueKey('deal-edit-$id')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.editDealTitle), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('deal-title-field')),
          matching: find.byType(TextField),
        ),
        'New',
      );
      await tester.tap(find.byKey(const ValueKey('deal-save-button')));
      await tester.pumpAndSettle();
      expect(fakes.menu.deals.single.title, 'New');
      await _flushSnackbar(tester);

      await tester.tap(find.byKey(ValueKey('deal-edit-$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('deal-delete-button')));
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.delete);
      expect(fakes.menu.deals, isEmpty);
      await _flushSnackbar(tester);
      expect(find.byType(DealsListView), findsOneWidget);
    });
  });

  group('User Home deals', () {
    testWidgets('seeded deal above Most Popular; + adds one cart line', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      seedFakes();
      await _pump(tester, AppRoutes.home);
      final card = find.byType(HomeDealCard);
      expect(card, findsOneWidget);
      expect(tester.getSize(card), const Size(240, 120));
      expect(
        tester.getTopLeft(find.text(AppStrings.deals)).dy,
        lessThan(tester.getTopLeft(find.text(AppStrings.mostPopular)).dy),
      );
      await tester.tap(
        find.byKey(const ValueKey('home-deal-add-${SeedData.dealId}')),
      );
      await tester.pumpAndSettle();
      final line = Get.find<CartController>().items.last;
      expect(line.name, AppStrings.dealCartName(AppStrings.specialStudentDeal));
      expect(line.price, 800);
      expect(line.quantity, 1);
      await _flushSnackbar(tester);
    });

    testWidgets('no active deals → no section', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await fakes.menu.addDeal(
        const DealModel(
          id: '',
          title: 'Hidden',
          productIds: ['a', 'b'],
          price: 500,
          isActive: false,
        ),
      );
      await _pump(tester, AppRoutes.home);
      expect(find.byType(HomeDealCard), findsNothing);
      expect(find.byKey(const ValueKey('home-deals')), findsNothing);
    });
  });

  group('No overflow', () {
    for (final (name, size) in [
      ('375 x 812', figmaFrame),
      ('360 x 640', smallPhone),
    ]) {
      testWidgets('Orders, Order Summary, Deals, Create a Deal at $name', (
        tester,
      ) async {
        useScreen(tester, size);
        await _admin();
        seedFakes();
        await _openOrdersTab(tester);
        expect(find.byType(AdminShellView), findsOneWidget);
        await tester.tap(find.text(AppStrings.viewDetails).first);
        await tester.pumpAndSettle();
        expect(find.byType(AdminOrderSummaryView), findsOneWidget);
        Get.back();
        await tester.pumpAndSettle();
        Get.toNamed(AppRoutes.adminDeals);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('deal-edit-${SeedData.dealId}')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CreateDealView), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Home deals at 360 x 640', (tester) async {
      useScreen(tester, smallPhone);
      registerFakeAuth();
      seedFakes();
      await _pump(tester, AppRoutes.home);
      expect(find.byType(HomeDealCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
