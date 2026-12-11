import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/admin_dashboard_controller.dart';
import 'package:smart_canteen/controllers/categories_controller.dart';
import 'package:smart_canteen/controllers/category_products_controller.dart';
import 'package:smart_canteen/controllers/home_controller.dart';
import 'package:smart_canteen/data/demo_cart.dart';
import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/models/product_model.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_icons.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/utils/firestore_errors.dart';
import 'package:smart_canteen/utils/formatters.dart';
import 'package:smart_canteen/views/admin_dashboard/admin_dashboard_view.dart';
import 'package:smart_canteen/views/admin_deals/deals_list_view.dart';
import 'package:smart_canteen/views/admin_order_summary/admin_order_summary_view.dart';
import 'package:smart_canteen/views/admin_shell/admin_drawer.dart';
import 'package:smart_canteen/views/admin_shell/admin_shell_view.dart';
import 'package:smart_canteen/views/profile/profile_view.dart';
import 'package:smart_canteen/widgets/admin_order_card.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/app_image.dart';
import 'package:smart_canteen/widgets/custom_bottom_nav_bar.dart';
import 'package:smart_canteen/widgets/profile_order_card.dart';
import 'package:smart_canteen/widgets/stat_card.dart';

import 'helpers/fakes.dart';

const _uidA = 'user-a';
const _uidB = 'user-b';

OrderModel _order(int id, DateTime createdAt, String status) =>
    OrderModel.fromCart(
      orderId: id,
      cartItems: DemoCart.items(),
      deliveryCharges: 100,
      address: 'A',
      instructions: '',
      paymentMethod: PaymentMethod.paypal.name,
    ).copyWith(
      createdAt: createdAt,
      statusUpdatedAt: createdAt,
      status: status,
    );

/// Signed-in admin with the role cached (as after Sign In).
Future<FakeAuthService> _admin({bool emptyMenu = false}) async {
  final auth = registerFakeAuth(emptyMenu: emptyMenu);
  auth.profile = auth.profile.copyWith(role: UserModel.roleAdmin);
  await auth.loadRole(FakeAuthService.user.uid);
  return auth;
}

Future<void> _openAdmin(WidgetTester tester) async {
  await tester.pumpWidget(
    const SmartCanteenApp(initialRoute: AppRoutes.adminShell),
  );
  await tester.pumpAndSettle();
  expect(find.byType(AdminShellView), findsOneWidget);
}

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('admin-menu-button')));
  await tester.pumpAndSettle();
  expect(find.byType(AdminDrawer), findsOneWidget);
}

/// 5 orders of 2 users: 2 new, 1 processing, 1 delivered, 1 cancelled.
void _seedOrders() {
  final now = clock.now();
  fakes.orders
    ..seed(
      _uidA,
      _order(
        1000001,
        now.subtract(const Duration(hours: 3)),
        OrderStatus.delivered,
      ),
    )
    ..seed(
      _uidA,
      _order(
        1000002,
        now.subtract(const Duration(hours: 2)),
        OrderStatus.newOrder,
      ),
    )
    ..seed(
      _uidB,
      _order(
        1000003,
        now.subtract(const Duration(hours: 1)),
        OrderStatus.newOrder,
      ),
    )
    ..seed(
      _uidB,
      _order(
        1000004,
        now.subtract(const Duration(minutes: 30)),
        OrderStatus.processing,
      ),
    )
    ..seed(
      _uidB,
      _order(
        1000005,
        now.subtract(const Duration(minutes: 10)),
        OrderStatus.cancelled,
      ),
    );
}

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

int _statValue(WidgetTester tester, String key) =>
    tester.widget<StatCard>(find.byKey(ValueKey(key))).value;

void main() {
  tearDown(Get.reset);

  group('Seeded menu (SeedData)', () {
    test('7 categories (Pizza first, Drinks / Breakfast without image), '
        '22 products, the 4 pizzas oldest', () {
      final base = DateTime(2026, 1, 1);
      final cats = SeedData.fullMenuCategories(base);
      expect(cats.map((c) => c.name), [
        AppStrings.pizza,
        AppStrings.burger,
        AppStrings.shawarma,
        AppStrings.rolls,
        AppStrings.drinks,
        AppStrings.breakfast,
        AppStrings.noodles,
      ]);
      expect(cats.map((c) => c.id), [
        'pizza',
        'burger',
        'shawarma',
        'rolls',
        'drinks',
        'seed_breakfast',
        'seed_noodles',
      ]);
      expect(cats.first.imageAsset, AppAssets.pizza);
      expect(cats[4].imageAsset, isNull);
      expect(cats[5].imageAsset, isNull);
      expect(cats.last.imageAsset, AppAssets.noodles);
      // Categories keep the seed order (Breakfast / Noodles last).
      for (var i = 1; i < cats.length; i++) {
        expect(cats[i].createdAt!.isAfter(cats[i - 1].createdAt!), isTrue);
      }

      final products = SeedData.fullMenuProducts(base);
      expect(products, hasLength(22));
      final pizza = products.first;
      expect(pizza.id, 'seed_pizza_1');
      expect(pizza.name, AppStrings.periPeriPizzaSmall);
      expect(pizza.price, 500);
      expect(pizza.imageAsset, AppAssets.bigPizza);
      expect(pizza.categoryId, 'pizza');
      expect(pizza.categoryName, AppStrings.pizza);
      expect(pizza.isAvailable, isTrue);
      expect(pizza.discount, 0);
      expect(products.take(4).map((p) => p.id), SeedData.pizzaIds);
      for (var i = 1; i < products.length; i++) {
        expect(
          products[i].createdAt!.isAfter(products[i - 1].createdAt!),
          isTrue,
        );
      }
      // Breakfast (Figma "Running Orders" items) and Noodle Ex.
      final byName = {for (final p in products) p.name: p};
      expect(byName['Chicken Thai Biriyani']!.price, 600);
      expect(byName['Chicken Bhuna']!.price, 300);
      expect(byName['Vegetarian Poutine']!.price, 350);
      expect(byName['Turkey Bacon Strips']!.price, 450);
      expect(byName['Veggie Burrito']!.price, 400);
      expect(byName['Veggie Burrito']!.imageAsset, isNull);
      expect(byName[AppStrings.noodleEx]!.price, 500);
      expect(byName[AppStrings.noodleEx]!.imageAsset, AppAssets.noodles);
      expect(byName[AppStrings.noodleEx]!.categoryName, AppStrings.noodles);
      // Item count per category = products with that categoryId.
      final counts = CategoriesController.countByCategory(products);
      expect(counts, {
        'pizza': 4,
        'burger': 4,
        'shawarma': 4,
        'rolls': 4,
        'seed_breakfast': 5,
        'seed_noodles': 1,
      });
    });

    testWidgets('opening the admin dashboard seeds once (meta/seed behind); '
        'the banner shows while it runs and never blocks', (tester) async {
      await _admin();
      fakes.seed.upToDate = false;
      fakes.seed.writeGate = Completer<void>(); // never acknowledged yet
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.adminShell),
      );
      await tester.pump();
      await tester.pump();
      expect(fakes.seed.seedCalls, 1);
      expect(find.byKey(const ValueKey('seeding-banner')), findsOneWidget);
      expect(find.text(AppStrings.seedingBanner), findsOneWidget);
      // The seeded data is already on screen (local cache) and usable.
      expect(
        _statValue(tester, 'stat-total'),
        SeedData.orders(clock.now()).length,
      );
      await tester.tap(find.byKey(const ValueKey('admin-menu-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(AppStrings.deals), findsOneWidget);

      fakes.seed.writeGate!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('seeding-banner')), findsNothing);
      expect(fakes.seed.upToDate, isTrue);
    });

    testWidgets('an up-to-date meta/seed does not seed again', (tester) async {
      await _admin();
      await _openAdmin(tester);
      expect(fakes.seed.seedCalls, 0);
      expect(find.byKey(const ValueKey('seeding-banner')), findsNothing);
    });

    testWidgets('a failed seed shows a red snackbar and hides the banner', (
      tester,
    ) async {
      await _admin();
      fakes.seed
        ..upToDate = false
        ..failNext = const AuthFailure(AppStrings.permissionDenied);
      await _openAdmin(tester);
      expect(find.text(AppStrings.seedFailed), findsOneWidget);
      expect(find.text(AppStrings.permissionDenied), findsOneWidget);
      expect(find.byKey(const ValueKey('seeding-banner')), findsNothing);
      expect(fakes.seed.upToDate, isFalse); // retried on the next visit
      await _flushSnackbar(tester);
    });
  });

  group('Pure helpers', () {
    test('dashboard summary: total, delivered, new newest first', () {
      final t = DateTime(2026, 12, 10, 12);
      final s = AdminDashboardController.summarize([
        _order(1, t, OrderStatus.newOrder),
        _order(2, t.add(const Duration(minutes: 5)), OrderStatus.newOrder),
        _order(3, t, OrderStatus.delivered),
        _order(4, t, OrderStatus.delivered),
        _order(5, t, OrderStatus.cancelled),
        _order(6, t, OrderStatus.processing),
      ]);
      expect(s.total, 6);
      expect(s.completed, 2);
      expect(s.newOrders.map((o) => o.orderId), [2, 1]);
    });

    test('FirestoreErrors.indexLink', () {
      const link =
          'https://console.firebase.google.com/v1/r/project/p/firestore/indexes?create_exemption=abc';
      expect(
        FirestoreErrors.indexLink(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'failed-precondition',
            message:
                'The query requires an index. You can create it here: $link',
          ),
        ),
        link,
      );
      expect(
        FirestoreErrors.indexLink(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ),
        isNull,
      );
      expect(FirestoreErrors.indexLink(StateError('x')), isNull);
    });

    test('Formatters.time12 ("h:mm a")', () {
      expect(Formatters.time12(DateTime(2026, 1, 1, 14, 5)), '2:05 PM');
      expect(Formatters.time12(DateTime(2026, 1, 1, 0, 0)), '12:00 AM');
      expect(Formatters.time12(DateTime(2026, 1, 1, 12, 30)), '12:30 PM');
      expect(Formatters.time12(DateTime(2026, 1, 1, 9, 9)), '9:09 AM');
    });
  });

  group('AppImage', () {
    Future<void> pumpImage(WidgetTester tester, AppImage image) =>
        tester.pumpWidget(
          MaterialApp(
            home: Center(child: SizedBox(width: 60, height: 60, child: image)),
          ),
        );

    testWidgets('base64 → memory, else asset, else placeholder', (
      tester,
    ) async {
      // 1x1 PNG.
      const png =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';
      await pumpImage(
        tester,
        const AppImage(imageBase64: png, imageAsset: AppAssets.pizza),
      );
      expect(
        tester.widget<Image>(find.byType(Image)).image,
        isA<MemoryImage>(),
      );
      expect(
        (tester.widget<Image>(find.byType(Image)).image as MemoryImage).bytes,
        base64Decode(png),
      );

      await pumpImage(tester, const AppImage(imageAsset: AppAssets.pizza));
      expect(
        tester.widget<Image>(find.byType(Image)).image,
        const AssetImage(AppAssets.pizza),
      );

      await pumpImage(tester, const AppImage());
      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(AppIcons.imagePlaceholder), findsOneWidget);

      // Broken base64 falls back to the asset.
      await pumpImage(
        tester,
        const AppImage(imageBase64: '%%%', imageAsset: AppAssets.pizza),
      );
      expect(
        tester.widget<Image>(find.byType(Image)).image,
        const AssetImage(AppAssets.pizza),
      );
    });
  });

  group('User app reads the menu live', () {
    testWidgets('Drinks (no image) shows the placeholder; unavailable '
        'products disappear', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      final home = Get.find<HomeController>();
      expect(home.categories, hasLength(7));
      expect(
        home.popularProducts.map((p) => p.id).first,
        SeedData.pizzaIds.first,
      );

      // Admin makes the first pizza unavailable → Home updates live.
      final first = fakes.menu.products.first;
      fakes.menu.setProduct(
        ProductModel(
          id: first.id,
          name: first.name,
          price: first.price,
          categoryId: first.categoryId,
          categoryName: first.categoryName,
          imageAsset: first.imageAsset,
          isAvailable: false,
          createdAt: first.createdAt,
        ),
      );
      await tester.pump();
      expect(
        home.popularProducts.map((p) => p.id),
        isNot(contains(SeedData.pizzaIds.first)),
      );

      // Category Products of Pizza: only the 3 available ones.
      home.openCategoryProducts(home.categories.first);
      await tester.pumpAndSettle();
      final c = Get.find<CategoryProductsController>();
      expect(c.categoryId, 'pizza');
      expect(c.items, hasLength(3));
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Profile status', () {
    testWidgets('cancelled order: History card with a red "Cancelled" label, '
        'Re-Order works', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      fakes.orders.seed(
        FakeAuthService.user.uid,
        _order(
          3333333,
          clock.now().subtract(const Duration(days: 1)),
          OrderStatus.cancelled,
        ),
      );
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.navProfile));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileView), findsOneWidget);
      // Ongoing is empty: the user has a real order, so no samples.
      expect(find.byType(ProfileOrderCard), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(ProfileView),
          matching: find.text(AppStrings.history),
        ),
      );
      await tester.pumpAndSettle();
      final label = find.text(AppStrings.cancelled);
      expect(label, findsOneWidget);
      expect(tester.widget<Text>(label).style, AppTextStyles.cancelledLabel);
      expect(AppTextStyles.cancelledLabel.color, const Color(0xFFF04C3B));
      expect(AppTextStyles.cancelledLabel.fontSize, 10);
      await tester.tap(find.text(AppStrings.reOrder));
      await tester.pump();
      expect(find.text(AppStrings.itemsAddedToCart), findsOneWidget);
      await _flushSnackbar(tester);
    });
  });

  group('Admin shell + dashboard', () {
    testWidgets('Figma positions at 375 x 812', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openAdmin(tester);

      final menu = tester.getRect(
        find.byKey(const ValueKey('admin-menu-button')),
      );
      expect(menu.left, 16);
      expect(menu.size, const Size(40, 40));
      expect(menu.center.dy, 60 + 24); // centred in the 48 header row
      final logo = find.byWidgetPredicate(
        (w) => w is Image && w.image == const AssetImage(AppAssets.uniLogo),
      );
      expect(tester.getTopLeft(logo), const Offset(16 + 40 + 10, 60));
      expect(tester.getSize(logo), const Size(48, 48));
      final name = find.text('Begum Nusrat Bhutto Women University, Sukkur');
      expect(tester.getTopLeft(name).dx, 66 + 48 + 8);
      expect(
        tester.widget<Text>(name).style,
        AppTextStyles.adminUniversityName,
      );
      final bell = find.byWidgetPredicate(
        (w) => w is AppIcon && w.asset == AppAssets.iconNotification2,
      );
      expect(tester.getTopRight(bell).dx, 375 - 16);

      final total = tester.getRect(find.byKey(const ValueKey('stat-total')));
      final done = tester.getRect(find.byKey(const ValueKey('stat-completed')));
      expect(total.top, 148);
      expect(total.height, 129);
      expect(total.left, 16);
      expect(done.right, 375 - 16);
      expect(done.left - total.right, 14);
      expect(total.width, done.width);
      // Small stat cards (Figma "20 RUNNING ORDERS") 14 below, 90 high; "New
      // Orders" keeps its 28 gap below them: 305 + 14 + 90 = 409.
      final running = tester.getRect(
        find.byKey(const ValueKey('stat-running')),
      );
      final requests = tester.getRect(
        find.byKey(const ValueKey('stat-requests')),
      );
      expect(running.top, 148 + 129 + 14);
      expect(running.height, 90);
      expect(running.left, 16);
      expect(requests.right, 375 - 16);
      expect(requests.left - running.right, 14);
      expect(running.width, requests.width);
      expect(_top(tester, find.text(AppStrings.newOrders)), 409);
      expect(find.text(AppStrings.noNewOrders), findsOneWidget);

      // Bottom nav: 4 tabs, Dashboard active (#008C8C).
      final nav = find.byType(CustomBottomNavBar);
      expect(
        find.descendant(of: nav, matching: find.byType(AppIcon)),
        findsNWidgets(4),
      );
      final dash = tester.widget<AppIcon>(
        find.descendant(
          of: nav,
          matching: find.byWidgetPredicate(
            (w) => w is AppIcon && w.asset == AppAssets.iconDashboard,
          ),
        ),
      );
      expect(dash.color, AppColors.primary);
    });

    testWidgets('live counts and new order cards; Cancel and View Order', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      _seedOrders();
      await _openAdmin(tester);

      int stat(String key) =>
          tester.widget<StatCard>(find.byKey(ValueKey(key))).value;
      expect(stat('stat-total'), 5);
      expect(stat('stat-completed'), 1);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('stat-total')),
          matching: find.text('5'),
        ),
        findsOneWidget,
      );

      // Only status 'new', newest first, 10 apart, 16 from the sides.
      final cards = find.byType(AdminOrderCard);
      expect(cards, findsNWidgets(2));
      final first = tester.widget<AdminOrderCard>(cards.first).order;
      expect(first.orderId, 1000003);
      expect(first.userId, _uidB);
      final r0 = tester.getRect(cards.at(0));
      final r1 = tester.getRect(cards.at(1));
      expect(r0.left, 16);
      expect(r0.right, 375 - 16);
      expect(r1.top - r0.bottom, 10);
      expect(r0.top, 409 + 24 + 12);
      expect(
        find.descendant(
          of: cards.first,
          matching: find.text(Formatters.time12(first.createdAt!)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: cards.first, matching: find.text('Rs 3,100')),
        findsOneWidget,
      );

      // Buttons: equal widths, 14 apart, 28 high.
      final cancel = tester.getRect(
        find.descendant(
          of: cards.first,
          matching: find.text(AppStrings.cancel),
        ),
      );
      final view = tester.getRect(
        find.descendant(
          of: cards.first,
          matching: find.text(AppStrings.viewOrder),
        ),
      );
      expect(cancel.center.dy, view.center.dy);
      final buttons = find.descendant(
        of: cards.first,
        matching: find.byType(ElevatedButton),
      );
      final b0 = tester.getRect(buttons.at(0));
      final b1 = tester.getRect(buttons.at(1));
      expect(b0.height, 28);
      expect(b0.width, b1.width);
      expect(b1.left - b0.right, 14);

      // Cancel → confirm → status cancelled for the right user.
      await tester.tap(
        find.descendant(
          of: cards.first,
          matching: find.text(AppStrings.cancel),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.cancelOrderTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.cancelOrder));
      await tester.pumpAndSettle();
      expect(fakes.orders.statusUpdates.single, (
        _uidB,
        1000003,
        OrderStatus.cancelled,
      ));
      expect(find.byType(AdminOrderCard), findsOneWidget);
      expect(stat('stat-total'), 5);
      expect(find.text(AppStrings.orderCancelled), findsOneWidget);
      await _flushSnackbar(tester);

      // View Order → admin Order Summary, back.
      await tester.tap(find.text(AppStrings.viewOrder));
      await tester.pumpAndSettle();
      expect(find.byType(AdminOrderSummaryView), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();
      expect(find.byType(AdminDashboardView), findsOneWidget);

      // A delivered order raises the completed count live.
      await fakes.orders.updateStatus(_uidA, '1000002', OrderStatus.delivered);
      await tester.pump();
      expect(stat('stat-completed'), 2);
      expect(find.text(AppStrings.noNewOrders), findsOneWidget);
    });

    testWidgets('drawer: 78% wide, gradient, items, nav still visible', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openAdmin(tester);
      await _openDrawer(tester);

      final drawer = tester.getRect(find.byType(Drawer));
      expect(drawer.width, 375 * 0.78);
      expect(drawer.left, 0);
      final navTop = tester.getTopLeft(find.byType(CustomBottomNavBar)).dy;
      expect(drawer.bottom, navTop); // the nav stays visible below it
      expect(
        tester
            .widget<Scaffold>(
              find
                  .ancestor(
                    of: find.byType(Drawer),
                    matching: find.byType(Scaffold),
                  )
                  .first,
            )
            .drawerScrimColor,
        AppColors.drawerScrim,
      );

      expect(find.text('Smart Canteen'), findsOneWidget);
      expect(find.text('Italy'), findsOneWidget);
      // Default store photo (zaraStore.png) in the 48 circle at (20, 60).
      final photo = find.byKey(const ValueKey('drawer-store-photo'));
      expect(tester.getTopLeft(photo), const Offset(20, 60));
      expect(tester.getSize(photo), const Size(48, 48));
      // First item row at top 150; rows 44 high; label 24 + 20 + 14 in.
      final deals = find.text(AppStrings.deals);
      final dealsIcon = find.byWidgetPredicate(
        (w) => w is AppIcon && w.asset == AppAssets.iconDeals,
      );
      expect(tester.getTopLeft(dealsIcon).dx, 24);
      expect(tester.getCenter(dealsIcon).dy, 150 + 22);
      expect(tester.getTopLeft(deals).dx, 24 + 20 + 14);
      expect(
        tester.getCenter(find.text(AppStrings.feedbacks)).dy -
            tester.getCenter(deals).dy,
        44,
      );
      expect(tester.widget<AppIcon>(dealsIcon).color, AppColors.white);
      expect(tester.widget<Text>(deals).style, AppTextStyles.drawerItem);
      // Log Out row centred in the bottom 80, under the divider.
      expect(
        drawer.bottom - tester.getCenter(find.text(AppStrings.logOut)).dy,
        closeTo((80 - 1) / 2, 0.5),
      );

      await tester.tap(deals);
      await tester.pumpAndSettle();
      expect(find.byType(DealsListView), findsOneWidget);
      expect(find.text(AppStrings.deals), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();
      expect(find.byType(AdminDrawer), findsNothing); // closed before opening
    });

    testWidgets('"requires an index" → link printed, snackbar shown', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      const link =
          'https://console.firebase.google.com/v1/r/project/p/firestore/indexes?create_exemption=xyz';
      fakes.orders.watchAllError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'failed-precondition',
        message: 'The query requires an index. You can create it here: $link',
      );
      final printed = <String>[];
      final original = debugPrint;
      debugPrint = (String? m, {int? wrapWidth}) => printed.add(m ?? '');
      try {
        await _openAdmin(tester);
      } finally {
        // Restore inside the test (the binding checks it before teardown).
        debugPrint = original;
      }
      expect(printed.single, contains(link));
      expect(find.text(AppStrings.indexNeeded), findsOneWidget);
      await _flushSnackbar(tester);
    });

    group('No overflow', () {
      for (final size in [figmaFrame, smallPhone]) {
        testWidgets('dashboard + drawer at ${size.width}x${size.height}', (
          tester,
        ) async {
          useScreen(tester, size);
          await _admin();
          final now = clock.now();
          for (var i = 0; i < 6; i++) {
            fakes.orders.seed(
              _uidA,
              _order(
                2000000 + i,
                now.subtract(Duration(minutes: i)),
                OrderStatus.newOrder,
              ),
            );
          }
          await _openAdmin(tester);
          expect(tester.takeException(), isNull);
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -3000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final navTop = tester.getTopLeft(find.byType(CustomBottomNavBar)).dy;
          expect(
            tester.getRect(find.byType(AdminOrderCard).last).bottom,
            lessThanOrEqualTo(navTop),
          );
          // Back to the top (the header scrolls with the list).
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, 3000),
          );
          await tester.pumpAndSettle();
          await _openDrawer(tester);
          expect(tester.takeException(), isNull);
        });
      }
    });
  });
}
