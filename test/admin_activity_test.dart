import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/admin_dashboard_controller.dart';
import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/admin_notification.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/models/review_model.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/utils/formatters.dart';
import 'package:smart_canteen/views/admin_dashboard/orders_sheet.dart';
import 'package:smart_canteen/views/admin_notifications/admin_notifications_view.dart';
import 'package:smart_canteen/views/admin_order_summary/admin_order_summary_view.dart';
import 'package:smart_canteen/views/admin_reviews/admin_reviews_view.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/small_stat_card.dart';
import 'package:smart_canteen/widgets/thumb_image.dart';

import 'helpers/fakes.dart';

const _uid = 'user-a';

OrderModel _order(
  int id,
  String status, {
  DateTime? at,
  String productId = 'zinger-burger-0',
  String name = 'Zinger Burger',
  String customer = 'Ali Khan',
}) {
  final when = at ?? clock.now().subtract(const Duration(minutes: 5));
  return OrderModel(
    orderId: id,
    items: [
      OrderItem(
        name: name,
        price: 450,
        quantity: 1,
        image: '',
        productId: productId,
      ),
    ],
    itemsCount: 1,
    subtotal: 450,
    deliveryCharges: 100,
    total: 550,
    address: 'Hostel 4',
    instructions: '',
    paymentMethod: PaymentMethod.paypal.name,
    createdAt: when,
    statusUpdatedAt: when,
    status: status,
    customerName: customer,
  );
}

ReviewModel _review(String id, {DateTime? at, double rating = 5}) =>
    ReviewModel(
      id: id,
      userId: 'u-$id',
      userName: 'Sara $id',
      title: 'Tasty',
      rating: rating,
      text: 'Very good.',
      createdAt: at ?? clock.now().subtract(const Duration(minutes: 30)),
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

Future<void> _confirm(WidgetTester tester, String text) async {
  await tester.tap(
    find.descendant(of: find.byType(Dialog), matching: find.text(text)),
  );
  await tester.pumpAndSettle();
}

int _small(WidgetTester tester, String key) =>
    tester.widget<SmallStatCard>(find.byKey(ValueKey(key))).value;

Finder _inSheet(Finder f) =>
    find.descendant(of: find.byType(OrdersSheet), matching: f);

void main() {
  tearDown(Get.reset);

  group('Formatters', () {
    final now = DateTime(2026, 6, 15, 12);
    test('relative time', () {
      String r(Duration d) => Formatters.relativeTime(now.subtract(d), now);
      expect(r(Duration.zero), AppStrings.justNow);
      expect(r(const Duration(seconds: 59)), AppStrings.justNow);
      expect(r(const Duration(minutes: 20)), '20 min ago');
      expect(r(const Duration(minutes: 59)), '59 min ago');
      expect(r(const Duration(hours: 3)), '3 hr ago');
      expect(r(const Duration(hours: 24)), '1 day ago');
      expect(r(const Duration(days: 4)), '4 days ago');
      // A future time (clock skew) reads as now.
      expect(
        Formatters.relativeTime(now.add(const Duration(minutes: 2)), now),
        AppStrings.justNow,
      );
    });
    test('two digits and dd/MM/yyyy', () {
      expect(Formatters.twoDigits(5), '05');
      expect(Formatters.twoDigits(20), '20');
      expect(Formatters.twoDigits(120), '120');
      expect(Formatters.dateSlash(DateTime(2020, 12, 20)), '20/12/2020');
    });
  });

  group('Notification building', () {
    final now = DateTime(2026, 6, 15, 12);

    test('new + cancelled orders and reviews, newest first', () {
      final items = AdminNotification.build(
        [
          _order(1, 'new', at: now.subtract(const Duration(hours: 2))),
          _order(2, 'processing', at: now.subtract(const Duration(hours: 1))),
          _order(3, 'delivered', at: now.subtract(const Duration(hours: 1))),
          _order(
            4,
            'cancelled',
            at: now.subtract(const Duration(hours: 3)),
          ).copyWith(statusUpdatedAt: now.subtract(const Duration(minutes: 1))),
          _order(
            5,
            'new',
            at: now.subtract(const Duration(hours: 5)),
            customer: '',
          ),
        ],
        [
          _review(
            'r1',
            at: now.subtract(const Duration(minutes: 30)),
            rating: 4,
          ),
        ],
        now,
      );
      expect(items.map((i) => i.kind), [
        AdminNotificationKind.cancelledOrder, // status time 1 min ago
        AdminNotificationKind.review,
        AdminNotificationKind.newOrder,
        AdminNotificationKind.newOrder,
      ]);
      expect(items[0].action, AppStrings.cancelledAnOrder);
      expect(items[0].order!.orderId, 4);
      expect(items[1].action, 'left a 4 star review');
      expect(items[1].name, 'Sara r1');
      expect(items[2].action, AppStrings.placedNewOrder);
      expect(items[2].name, 'Ali Khan');
      expect(items[3].name, AppStrings.customerFallback);
    });

    test('at most 50, pending time counts as now', () {
      final many = [
        for (var i = 0; i < 60; i++)
          _order(i, 'new', at: now.subtract(Duration(minutes: i))),
      ];
      final items = AdminNotification.build(many, const [], now);
      expect(items, hasLength(AdminNotification.limit));
      expect(items.first.order!.orderId, 0);

      final pending = OrderModel.fromCart(
        orderId: 99,
        cartItems: const [],
        deliveryCharges: 0,
        address: '',
        instructions: '',
        paymentMethod: 'card',
      );
      expect(AdminNotification.build([pending], const [], now).single.at, now);
    });
  });

  group('Dashboard: RUNNING ORDERS / ORDER REQUEST', () {
    testWidgets('seeded data shows 07 / 05, card style', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      expect(_small(tester, 'stat-running'), 7);
      expect(_small(tester, 'stat-requests'), 5);
      final running = find.byKey(const ValueKey('stat-running'));
      expect(
        find.descendant(of: running, matching: find.text('07')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('stat-requests')),
          matching: find.text('05'),
        ),
        findsOneWidget,
      );
      final label = find.descendant(
        of: running,
        matching: find.text(AppStrings.runningOrdersLabel),
      );
      expect(tester.widget<Text>(label).style, AppTextStyles.smallStatLabel);
      final number = find.descendant(of: running, matching: find.text('07'));
      expect(
        tester.getTopLeft(number).dy - tester.getTopLeft(running).dy,
        greaterThanOrEqualTo(14),
      );
    });

    testWidgets('real counts: processing = running, new = requests', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.orders
        ..seed(_uid, _order(1, 'processing'))
        ..seed(_uid, _order(2, 'processing'))
        ..seed(_uid, _order(3, 'new'))
        ..seed(_uid, _order(4, 'delivered'))
        ..seed(_uid, _order(5, 'cancelled'));
      await _pump(tester, AppRoutes.adminShell);
      expect(_small(tester, 'stat-running'), 2);
      expect(_small(tester, 'stat-requests'), 1);
    });
  });

  group('Running Orders sheet', () {
    testWidgets('seeded Figma rows; Done writes Firestore', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      await tester.tap(find.byKey(const ValueKey('stat-running')));
      await tester.pumpAndSettle();

      final sheet = tester.getRect(find.byType(OrdersSheet));
      expect(sheet.height, closeTo(812 * 0.8, 0.01));
      expect(sheet.bottom, 812);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('orders-sheet-title')))
            .data,
        // 5 Breakfast orders + Albert Flores' 2 processing orders.
        '7 Running Orders',
      );
      final title = tester.getRect(
        find.byKey(const ValueKey('orders-sheet-title')),
      );
      expect(title.left, 24);
      expect(title.top - sheet.top, 12 + 5 + 24);
      expect(_inSheet(find.text('#Breakfast')), findsWidgets);
      expect(_inSheet(find.text('Chicken Thai Biriyani')), findsOneWidget);
      expect(_inSheet(find.text('ID: 1947043')), findsOneWidget);
      expect(_inSheet(find.text('Rs 600')), findsOneWidget);
      final image = tester.getRect(_inSheet(find.byType(ThumbImage)).first);
      expect(image.size, const Size(102, 102));
      expect(image.left, 24);
      final done = tester.getRect(
        find.byKey(const ValueKey('sheet-primary-1947043')),
      );
      final cancel = tester.getRect(
        find.byKey(const ValueKey('sheet-cancel-1947043')),
      );
      expect(done.height, 30);
      expect(cancel.left - done.right, 10);
      expect(cancel.right, 375 - 24);
      expect(_inSheet(find.text(AppStrings.done)), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('sheet-primary-1947043')));
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.markAsDelivered);
      expect(fakes.orders.statusUpdates.single, (
        SeedData.tanbir.id,
        1947043,
        OrderStatus.delivered,
      ));
      expect(_inSheet(find.text('Chicken Thai Biriyani')), findsNothing);
      expect(find.text(AppStrings.orderDelivered), findsOneWidget);
      await _flushSnackbar(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('real running order: Cancel → cancelled, row leaves', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.orders.seed(_uid, _order(1000001, 'processing'));
      await _pump(tester, AppRoutes.adminShell);
      await tester.tap(find.byKey(const ValueKey('stat-running')));
      await tester.pumpAndSettle();
      expect(find.text('1 Running Orders'), findsOneWidget);
      // Category and image from the product of the first item.
      expect(_inSheet(find.text('#${AppStrings.burger}')), findsOneWidget);
      expect(_inSheet(find.text('Zinger Burger')), findsOneWidget);
      expect(_inSheet(find.text('Rs 550')), findsOneWidget);
      expect(
        _inSheet(find.byKey(const ValueKey('thumb-placeholder'))),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('sheet-cancel-1000001')));
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.cancelOrder);
      expect(fakes.orders.statusUpdates.single, (
        _uid,
        1000001,
        OrderStatus.cancelled,
      ));
      expect(_inSheet(find.text('Zinger Burger')), findsNothing);
      expect(find.text(AppStrings.orderCancelled), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('order requests: Accept → processing', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.orders.seed(_uid, _order(1000002, 'new'));
      await _pump(tester, AppRoutes.adminShell);
      await tester.tap(find.byKey(const ValueKey('stat-requests')));
      await tester.pumpAndSettle();
      expect(find.text('1 Order Requests'), findsOneWidget);
      expect(_inSheet(find.text(AppStrings.accept)), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sheet-primary-1000002')));
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.accept);
      expect(fakes.orders.statusUpdates.single.$3, OrderStatus.processing);
      expect(_inSheet(find.text('Zinger Burger')), findsNothing);
      await _flushSnackbar(tester);
    });

    testWidgets('seeded requests sheet: the 5 new orders, newest first', (
      tester,
    ) async {
      useScreen(tester, smallPhone);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      await tester.ensureVisible(find.byKey(const ValueKey('stat-requests')));
      await tester.tap(find.byKey(const ValueKey('stat-requests')));
      await tester.pumpAndSettle();
      expect(find.text('5 Order Requests'), findsOneWidget);
      expect(
        Get.find<AdminDashboardController>()
            .sheetOrders(OrdersSheetKind.requests)
            .map((o) => o.orderId),
        [1947034, 1947042, 1947049, 1947048, 1947035],
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Notifications', () {
    testWidgets('bell → seeded Figma rows; tabs; dot cleared after the visit', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      expect(find.byKey(const ValueKey('admin-bell-dot')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('admin-bell')));
      await tester.pumpAndSettle();
      expect(find.byType(AdminNotificationsView), findsOneWidget);

      // Title left-aligned 12 after the standard 36 back button (x 18).
      final back = tester.getRect(find.byType(BackSquareButton));
      final title = find.descendant(
        of: find.byType(AdminNotificationsView),
        matching: find.text(AppStrings.notifications),
      );
      expect(tester.getTopLeft(title.first).dx, back.right + 12);
      expect(find.text(AppStrings.messagesTab(0)), findsOneWidget);

      // The Figma rows, now built from the seeded orders / reviews.
      bool hasRow(String name, String action) => tester
          .widgetList<RichText>(find.byType(RichText))
          .map((t) => t.text.toPlainText())
          .contains('$name $action');
      expect(hasRow('Tanbir Ahmed', AppStrings.placedNewOrder), isTrue);
      expect(hasRow('Pabel Vuiya', AppStrings.placedNewOrder), isTrue);
      expect(hasRow('Royal Bengol', 'agreed to cancel'), isTrue);
      expect(hasRow('Salim Smith', 'left a 5 star review'), isTrue);
      // Tanbir's request, Royal's cancel and Salim's review.
      expect(find.text('20 min ago'), findsNWidgets(3));
      final row = tester.getRect(find.byKey(const ValueKey('notif-0')));
      expect(row.left, 24);
      expect(row.right, 375 - 24);
      expect(row.height, 76);
      final thumbs = find.descendant(
        of: find.byKey(const ValueKey('notif-0')),
        matching: find.byType(ThumbImage),
      );
      expect(tester.getSize(thumbs.first), const Size(54, 54));
      final box = tester.widget<Container>(
        find
            .descendant(
              of: thumbs.first,
              matching: find.byKey(const ValueKey('thumb-placeholder')),
            )
            .first,
      );
      expect(
        (box.decoration! as BoxDecoration).color,
        AppColors.figmaPlaceholder,
      );

      // Messages tab: Coming soon.
      await tester.tap(find.text(AppStrings.messagesTab(0)));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.comingSoon), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-bell-dot')), findsNothing);
    });

    testWidgets('real rows; a new order after the visit brings the dot back; '
        'tap opens the order / Reviews', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.orders.seed(_uid, _order(1000001, 'new'));
      fakes.reviews.seed(_review('r1'));
      await _pump(tester, AppRoutes.adminShell);
      await tester.tap(find.byKey(const ValueKey('admin-bell')));
      await tester.pumpAndSettle();
      expect(find.text('5 min ago'), findsOneWidget);
      expect(find.text('30 min ago'), findsOneWidget);
      expect(
        find.textContaining(AppStrings.placedNewOrder, findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('notif-1')));
      await tester.pumpAndSettle();
      expect(find.byType(AdminReviewsView), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('notif-0')));
      await tester.pumpAndSettle();
      expect(find.byType(AdminOrderSummaryView), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();
      Get.back();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-bell-dot')), findsNothing);

      fakes.orders.seed(
        _uid,
        _order(1000002, 'new', at: clock.now().add(const Duration(minutes: 1))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('admin-bell-dot')), findsOneWidget);
    });
  });

  group('Reviews', () {
    testWidgets('drawer Feedbacks → seeded Figma reviews, layout', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminShell);
      await tester.tap(find.byKey(const ValueKey('admin-menu-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.feedbacks));
      await tester.pumpAndSettle();
      expect(find.byType(AdminReviewsView), findsOneWidget);
      // Bessie Cooper's 2024 reviews (seed v2) come first: scroll down.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('review-seed_review_2')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Great Food and Service'), findsWidgets);
      expect(find.text(SeedData.reviewLongText), findsWidgets);
      expect(find.text('20/12/2020'), findsWidgets);
      final first = find.byKey(const ValueKey('review-seed_review_1'));
      final avatar = tester.getRect(
        find.descendant(of: first, matching: find.byType(ThumbImage)),
      );
      expect(avatar.left, 24);
      expect(avatar.size, const Size(43, 43));
      final card = tester.getRect(
        find.descendant(
          of: first,
          matching: find.byKey(const ValueKey('review-card')),
        ),
      );
      expect(card.left, avatar.right + 12);
      expect(card.right, 375 - 24);
      expect(card.top, avatar.top);
      final second = tester.getRect(
        find.byKey(const ValueKey('review-seed_review_2')),
      );
      expect(second.top - tester.getRect(first).bottom, 18);

      Iterable<IconData?> stars(Finder item) => tester
          .widgetList<Icon>(
            find.descendant(
              of: find.descendant(
                of: item,
                matching: find.byKey(const ValueKey('review-stars')),
              ),
              matching: find.byType(Icon),
            ),
          )
          .map((i) => i.icon);
      expect(stars(first), List.filled(5, Icons.star));
      expect(stars(find.byKey(const ValueKey('review-seed_review_2'))), [
        ...List.filled(4, Icons.star),
        Icons.star_border,
      ]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('seeded review delete writes Firestore', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _pump(tester, AppRoutes.adminFeedbacks);
      // Bessie Cooper's 2024 reviews (seed v2) come first: scroll down.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('review-more-seed_review_1')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('review-more-seed_review_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.deleteReview));
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.delete);
      expect(find.byKey(const ValueKey('review-seed_review_1')), findsNothing);
      expect(fakes.reviews.deleted, ['seed_review_1']);
      expect(find.text(AppStrings.reviewDeleted), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('real delete never waits for the server', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.reviews.seed(_review('r1'));
      fakes.reviews.writeGate = Completer<void>(); // never acknowledged
      await _pump(tester, AppRoutes.adminFeedbacks);
      expect(find.text('Tasty'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('review-more-r1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.deleteReview));
      await tester.pumpAndSettle();
      await _confirm(tester, AppStrings.delete);
      expect(fakes.reviews.deleted, ['r1']);
      expect(find.byKey(const ValueKey('review-r1')), findsNothing);
      expect(find.text(AppStrings.reviewDeleted), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('no reviews in Firestore → "No reviews yet"', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _pump(tester, AppRoutes.adminFeedbacks);
      expect(find.text(AppStrings.noReviewsYet), findsOneWidget);
    });
  });

  group('No overflow', () {
    for (final (name, size) in [
      ('375 x 812', figmaFrame),
      ('360 x 640', smallPhone),
    ]) {
      testWidgets('Dashboard, sheet, Notifications, Reviews at $name', (
        tester,
      ) async {
        useScreen(tester, size);
        await _admin();
        await _pump(tester, AppRoutes.adminShell);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(const ValueKey('stat-running')));
        await tester.tap(find.byKey(const ValueKey('stat-running')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Get.back();
        await tester.pumpAndSettle();
        Get.toNamed(AppRoutes.adminNotifications);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Get.toNamed(AppRoutes.adminFeedbacks);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
