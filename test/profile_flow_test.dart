import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/controllers/profile_controller.dart';
import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/data/demo_cart.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_icons.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/utils/formatters.dart';
import 'package:smart_canteen/views/edit_profile/edit_profile_view.dart';
import 'package:smart_canteen/views/home/home_content.dart';
import 'package:smart_canteen/views/profile/profile_view.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/custom_bottom_nav_bar.dart';
import 'package:smart_canteen/widgets/custom_button.dart';
import 'package:smart_canteen/widgets/custom_text_field.dart';
import 'package:smart_canteen/widgets/profile_order_card.dart';
import 'package:smart_canteen/widgets/user_avatar.dart';

import 'helpers/fakes.dart';

const _uid = 'test-uid';

/// 1x1 transparent PNG (a real image, so MemoryImage never errors).
final _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

/// Demo-cart order dated [createdAt]; [status] new (Ongoing) by default.
OrderModel _order(
  int id,
  DateTime createdAt, {
  String status = OrderStatus.newOrder,
}) => OrderModel.fromCart(
  orderId: id,
  cartItems: DemoCart.items(),
  deliveryCharges: 100,
  address: 'Address Line 1, Lahore',
  instructions: '',
  paymentMethod: PaymentMethod.paypal.name,
).copyWith(createdAt: createdAt, statusUpdatedAt: createdAt, status: status);

Future<void> _openProfile(WidgetTester tester) async {
  await tester.pumpWidget(const SmartCanteenApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.navProfile));
  await tester.pumpAndSettle();
  expect(find.byType(ProfileView), findsOneWidget);
}

Future<void> _openEditProfile(WidgetTester tester) async {
  await _openProfile(tester);
  await tester.tap(_icon(AppAssets.iconPencil));
  await tester.pumpAndSettle();
  expect(find.byType(EditProfileView), findsOneWidget);
}

Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Finder _icon(String asset) =>
    find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset);

Finder _profileText(String text) =>
    _in(find.byType(ProfileView), find.text(text));

Finder _field(int i) => find.byType(CustomTextField).at(i);

Rect _input(WidgetTester tester, int i) =>
    tester.getRect(_in(_field(i), find.byType(TextFormField)));

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  group('Profile', () {
    testWidgets('matches Figma positions (header, tabs, empty state)', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openProfile(tester);

      // Top bar: back 40 at (17, 46); title centred; settings 25 from right.
      final back = tester.getRect(
        _in(find.byType(ProfileView), find.byType(BackSquareButton)),
      );
      expect(back, const Rect.fromLTWH(17, 46, 40, 40));
      final title = _profileText(AppStrings.profile);
      expect(tester.getCenter(title), Offset(375 / 2, back.center.dy));
      expect(tester.widget<Text>(title).style, AppTextStyles.sectionTitle);
      // Settings: 20px icon, 25 from the right, in a centred 40 x 40 tap area.
      final gear = tester.getRect(_icon(AppAssets.iconSetting));
      expect(gear.size, const Size(20, 20));
      expect(375 - gear.right, 25);
      final tapArea = tester.getRect(
        find
            .ancestor(
              of: _icon(AppAssets.iconSetting),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      expect(tapArea.size, const Size(40, 40));
      expect(tapArea.center, gear.center);
      expect(tapArea.center.dy, back.center.dy);
      expect(gear.center.dy, back.center.dy);

      // Avatar 92 at (21, 98) with the 1.5 teal ring + 3 white gap.
      final avatar = find.descendant(
        of: find.byType(ProfileView),
        matching: find.byType(UserAvatar),
      );
      expect(tester.getRect(avatar), const Rect.fromLTWH(21, 98, 92, 92));
      final ring = tester.widget<DecoratedBox>(
        _in(avatar, find.byType(DecoratedBox)).first,
      );
      final border = (ring.decoration as BoxDecoration).border! as Border;
      expect(border.top.color, AppColors.primary);
      expect(border.top.width, 1.5);
      expect(
        tester.getSize(_in(avatar, find.byType(CircleAvatar))),
        const Size(92 - 9, 92 - 9),
      );

      // Name / email / phone / address at x 127, 6 apart.
      final name = _profileText('Steve Harvey');
      expect(tester.getTopLeft(name), const Offset(127, 109));
      expect(tester.widget<Text>(name).style, AppTextStyles.profileName);
      final email = _profileText('steve@example.com');
      expect(tester.getTopLeft(email).dy, tester.getBottomLeft(name).dy + 6);
      expect(tester.widget<Text>(email).style!.fontFamily, 'Lato');
      final phone = _profileText('+923001234567');
      expect(tester.getTopLeft(phone).dy, tester.getBottomLeft(email).dy + 6);
      final address = _profileText(
        'Address Line 1, Lahore, Punjab, 54000, Pakistan',
      );
      expect(tester.getTopLeft(address).dy, tester.getBottomLeft(phone).dy + 6);
      expect(tester.widget<Text>(address).maxLines, 2);
      expect(tester.getSize(address).width, lessThanOrEqualTo(181));

      // Pencil 20 at 24 from the right, top 113.
      final pencil = tester.getRect(_icon(AppAssets.iconPencil));
      expect(pencil, const Rect.fromLTWH(375 - 24 - 20, 113, 20, 20));

      // Tabs at 250: halves inside 24 margins, underline at 280.
      final ongoing = _profileText(AppStrings.ongoing);
      const half = (375 - 48) / 2;
      expect(tester.getCenter(ongoing).dx, 24 + half / 2);
      expect(tester.getCenter(ongoing).dy, 250 + 15);
      expect(tester.widget<Text>(ongoing).style, AppTextStyles.tabActive);
      expect(
        tester.widget<Text>(_profileText(AppStrings.history)).style,
        AppTextStyles.tabInactive,
      );
      final underline = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == AppColors.primary,
      );
      expect(tester.getRect(underline), const Rect.fromLTWH(24, 280, half, 2));
      final divider = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == AppColors.tabDivider,
      );
      expect(tester.getRect(divider), const Rect.fromLTWH(0, 282, 375, 1));

      // List area #F5F5F5 from 283; empty state.
      final list = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == AppColors.profileListBackground,
      );
      expect(tester.getRect(list).top, 283);
      expect(_profileText(AppStrings.noOngoingOrders), findsOneWidget);
      await tester.tap(_profileText(AppStrings.history));
      await tester.pump();
      expect(_profileText(AppStrings.noPastOrders), findsOneWidget);

      // Profile tab active teal.
      final navIcon = tester.widget<AppIcon>(
        _in(find.byType(CustomBottomNavBar), _icon(AppAssets.iconProfile)),
      );
      expect(navIcon.color, AppColors.navActiveProfile);
    });

    testWidgets('a new user starts empty: the seeded orders belong to the '
        'sample customers (admin side only)', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      seedFakes(); // 17 orders of the seed_user_* customers
      await _openProfile(tester);
      expect(find.byType(ProfileOrderCard), findsNothing);
      expect(_profileText(AppStrings.noOngoingOrders), findsOneWidget);
      await tester.tap(_profileText(AppStrings.history));
      await tester.pump();
      expect(find.byType(ProfileOrderCard), findsNothing);
      expect(_profileText(AppStrings.noPastOrders), findsOneWidget);
    });

    testWidgets('Figma values with Albert Flores\' seeded orders: 4 per tab', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      // As if Albert Flores (Figma "User profile") were signed in.
      final now = clock.now();
      final albert = SeedData.orders(now)
          .where((o) => o.userId == SeedData.albert.id)
          .take(8)
          .map((o) => o.order);
      for (final o in albert) {
        fakes.orders.seed(_uid, o);
      }
      await _openProfile(tester);

      // Ongoing: 4 cards, newest first, no Re-Order.
      final cards = find.byType(ProfileOrderCard);
      expect(cards, findsNWidgets(4));
      final first = cards.first;
      expect(
        _in(
          first,
          find.textContaining('Order ID #1947034', findRichText: true),
        ),
        findsOneWidget,
      );
      // The "#1947034" span is yellow (#F5B800).
      final idText = tester.widget<Text>(
        _in(
          first,
          find.byWidgetPredicate((w) => w is Text && w.textSpan != null),
        ).first,
      );
      final idSpan = idText.textSpan! as TextSpan;
      final value = idSpan.children!.last as TextSpan;
      expect(value.text, '#1947034');
      expect(value.style!.color, AppColors.accent);
      for (final text in [
        Formatters.date(now.subtract(const Duration(minutes: 5))),
        AppStrings.expectedDelivery,
        '20 Mins',
        AppStrings.items,
        '3',
        AppStrings.totalAmount,
        'Rs 1,500',
      ]) {
        expect(_in(first, find.text(text)), findsOneWidget, reason: text);
      }
      expect(find.text(AppStrings.reOrder), findsNothing);
      expect(_profileText(AppStrings.noOngoingOrders), findsNothing);

      // History: 4 delivered orders, each with the 138 x 28 Re-Order
      // button. The list is lazy, so the 4th is built after scrolling.
      await tester.tap(_profileText(AppStrings.history));
      await tester.pump();
      final profile = Get.find<ProfileController>();
      expect(
        profile.ordersFor(ProfileController.tabHistory).map((o) => o.status),
        List.filled(4, OrderStatus.delivered),
      );
      final button = _in(
        find.byType(ProfileOrderCard).first,
        find.byType(CustomButton),
      );
      expect(tester.getSize(button), const Size(138, 28));
      expect(_profileText(AppStrings.noPastOrders), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('seed_order_1947041')), findsOneWidget);
      expect(find.text(AppStrings.reOrder), findsWidgets);

      // Re-Order adds 3 x Noodle Ex (the seeded product) to the cart.
      final cart = Get.find<CartController>()..clear();
      await tester.tap(find.text(AppStrings.reOrder).last);
      await tester.pump();
      final line = cart.items.single;
      expect(line.id, SeedData.noodleExId);
      expect(line.name, AppStrings.noodleEx);
      expect(line.quantity, 3);
      expect(line.price, 500);
      expect(line.image, AppAssets.noodles);
      expect(
        tester
            .widget<AppIcon>(
              _in(find.byType(CustomBottomNavBar), _icon(AppAssets.iconCart)),
            )
            .color,
        AppColors.navActiveCart,
      );
      await _flushSnackbar(tester);
    });

    testWidgets('only the user\'s own orders: one ongoing, empty History', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      seedFakes();
      fakes.orders.seed(
        _uid,
        _order(2222222, clock.now().subtract(const Duration(minutes: 5))),
      );
      await _openProfile(tester);
      expect(find.byType(ProfileOrderCard), findsOneWidget);
      expect(
        find.textContaining('#2222222', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(_profileText(AppStrings.history));
      await tester.pump();
      final profile = Get.find<ProfileController>();
      expect(profile.ordersFor(ProfileController.tabHistory), isEmpty);
      expect(_profileText(AppStrings.noPastOrders), findsOneWidget);
      expect(
        profile.ordersFor(ProfileController.tabOngoing).single.orderId,
        2222222,
      );
      expect(find.text(AppStrings.reOrder), findsNothing);
    });

    testWidgets('order cards: layout, aligned values, ongoing → history', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      final now = clock.now();
      final recent = now.subtract(const Duration(minutes: 19));
      fakes.orders
        ..seed(
          _uid,
          _order(
            1111111,
            now.subtract(const Duration(days: 2)),
            status: OrderStatus.delivered,
          ),
        )
        ..seed(_uid, _order(2222222, recent));
      await _openProfile(tester);

      // Ongoing: the new order (status new).
      final card = find.byType(ProfileOrderCard);
      expect(card, findsOneWidget);
      final rect = tester.getRect(card);
      expect(rect.topLeft, const Offset(21, 283 + 10));
      expect(rect.width, 375 - 42);
      expect(rect.height, greaterThanOrEqualTo(125));
      final id = _in(
        card,
        find.textContaining('Order ID #2222222', findRichText: true),
      );
      expect(tester.getTopLeft(id), Offset(21 + 12, 293 + 16));
      // The order's own date (not "today": just after midnight they differ).
      expect(_in(card, find.text(Formatters.date(recent))), findsOneWidget);
      expect(_in(card, find.text('20 Mins')), findsOneWidget);
      expect(_in(card, find.text('6')), findsOneWidget); // items
      final total = _in(card, find.text('Rs 3,100'));
      final mins = _in(card, find.text('20 Mins'));
      // Right values line up.
      expect(tester.getTopLeft(total).dx, tester.getTopLeft(mins).dx);
      expect(tester.getTopLeft(total).dy - tester.getBottomLeft(mins).dy, 4);
      expect(tester.widget<Text>(total).style, AppTextStyles.orderCardValue);
      expect(find.text(AppStrings.reOrder), findsNothing);

      // An admin marks it delivered → it moves to History (no timer).
      await fakes.orders.updateStatus(_uid, '2222222', OrderStatus.delivered);
      await tester.pump();
      expect(find.byType(ProfileOrderCard), findsNothing);
      expect(_profileText(AppStrings.noOngoingOrders), findsOneWidget);
      await tester.tap(_profileText(AppStrings.history));
      await tester.pump();
      expect(find.byType(ProfileOrderCard), findsNWidgets(2));
      // Newest first.
      expect(
        tester
            .getTopLeft(find.textContaining('#2222222', findRichText: true))
            .dy,
        lessThan(
          tester
              .getTopLeft(find.textContaining('#1111111', findRichText: true))
              .dy,
        ),
      );

      // History card: centred 138 x 28 Re-Order, 10 from the card bottom.
      final first = find.byType(ProfileOrderCard).first;
      final button = _in(first, find.byType(CustomButton));
      final b = tester.getRect(button);
      final c = tester.getRect(first);
      expect(b.size, const Size(138, 28));
      expect(b.center.dx, c.center.dx);
      expect(c.bottom - b.bottom, 10);
      final rowsBottom = tester
          .getBottomLeft(_in(first, find.text('Rs 3,100')))
          .dy;
      expect(b.top - rowsBottom, 10);
      expect(
        tester.widget<Text>(_in(button, find.text(AppStrings.reOrder))).style,
        AppTextStyles.reorderButton,
      );
    });

    testWidgets('Re-Order adds the items and opens the Cart tab', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      fakes.orders.seed(
        _uid,
        _order(
          1111111,
          clock.now().subtract(const Duration(days: 1)),
          status: OrderStatus.delivered,
        ),
      );
      await _openProfile(tester);
      final cart = Get.find<CartController>()..clear();

      await tester.tap(_profileText(AppStrings.history));
      await tester.pump();
      await tester.tap(find.text(AppStrings.reOrder));
      await tester.pump();
      expect(find.text(AppStrings.itemsAddedToCart), findsOneWidget);
      expect(cart.items, hasLength(2));
      expect(cart.totalItems, 6);
      expect(cart.totalPrice, 3000);
      await _flushSnackbar(tester);
      // Cart tab active.
      expect(
        tester
            .widget<AppIcon>(
              _in(find.byType(CustomBottomNavBar), _icon(AppAssets.iconCart)),
            )
            .color,
        AppColors.navActiveCart,
      );

      // Re-ordering again merges into the same lines.
      await tester.tap(find.text(AppStrings.navProfile));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.reOrder));
      await tester.pump();
      expect(cart.items, hasLength(2));
      expect(cart.totalItems, 12);
      await _flushSnackbar(tester);
    });

    testWidgets('back goes to the Home tab', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openProfile(tester);
      await tester.tap(
        _in(find.byType(ProfileView), find.byType(BackSquareButton)),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppIcon>(
              _in(find.byType(CustomBottomNavBar), _icon(AppAssets.iconHome)),
            )
            .color,
        AppColors.navActiveHome,
      );
    });

    testWidgets('Pay & Confirm saves the order and it shows as Ongoing', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.navCart));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.proceedToOrder));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.googlePay));
      await tester.pump();
      await tester.tap(find.text(AppStrings.payAndConfirm));
      await tester.pumpAndSettle();

      final saved = fakes.orders.ordersOf(_uid).single;
      expect(saved.items, hasLength(2));
      expect(saved.itemsCount, 6);
      expect(saved.subtotal, 3000);
      expect(saved.total, 3100);
      expect(saved.address, 'Address Line 1, Lahore, Punjab, 54000, Pakistan');
      expect(saved.instructions, contains(saved.address));
      expect(saved.paymentMethod, 'googlePay');
      expect(saved.expectedDeliveryMins, 20);
      expect(Get.find<CartController>().isEmpty, isTrue);

      await tester.tap(find.text(AppStrings.backToHome));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.navProfile));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('#${saved.orderId}', findRichText: true),
        findsOneWidget,
      );
      await finishOngoingOrders(tester);
    });

    testWidgets('saving the order fails: error, cart kept, no success', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      fakes.orders.failWith = const AuthFailure(AppStrings.networkError);
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.navCart));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.proceedToOrder));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.paypal));
      await tester.pump();
      await tester.tap(find.text(AppStrings.payAndConfirm));
      await tester.pump();
      expect(find.text(AppStrings.networkError), findsOneWidget);
      expect(Get.find<CartController>().items, hasLength(2));
      expect(fakes.orders.ordersOf(_uid), isEmpty);
      await _flushSnackbar(tester);
      expect(find.text(AppStrings.payAndConfirm), findsOneWidget);
    });
  });

  group('Edit Profile', () {
    testWidgets('matches Figma positions and prefills the user', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openEditProfile(tester);
      expect(find.byType(CustomBottomNavBar), findsNothing);

      expect(
        tester.getRect(find.byType(BackSquareButton)),
        const Rect.fromLTWH(26, 46, 40, 40),
      );
      expect(tester.getCenter(find.text(AppStrings.editProfile)).dx, 375 / 2);

      // Avatar 95 centred at 118 + camera badge at its bottom-right.
      final avatar = tester.getRect(find.byType(UserAvatar));
      expect(avatar, const Rect.fromLTWH((375 - 95) / 2, 118, 95, 95));
      final badge = find.byIcon(AppIcons.camera);
      expect(tester.getSize(badge), const Size(14, 14));
      final badgeBox = tester.getRect(
        find.ancestor(of: badge, matching: find.byType(Container)).first,
      );
      expect(badgeBox.size, const Size(22, 22));
      expect(badgeBox.right, avatar.right);
      expect(badgeBox.bottom, avatar.bottom);

      // Fields: padding 39, stretch; Figma tops.
      const tops = [255.0, 337.0, 418.0, 499.0];
      for (var i = 0; i < 4; i++) {
        expect(_input(tester, i), Rect.fromLTWH(39, tops[i], 297, 48));
      }
      final city = _input(tester, 4);
      final state = _input(tester, 5);
      expect(city.top, 554);
      expect(state.top, 554);
      expect(city.left, 39);
      expect(state.right, 375 - 39);
      expect(state.left - city.right, 18);
      expect(_input(tester, 6).top, 609);
      expect(_input(tester, 7).top, 609);

      // Labels above the fields (8 in, 6 above).
      for (final (i, label) in [
        AppStrings.fullNameLabel,
        AppStrings.emailLabel,
        AppStrings.phoneLabel,
        AppStrings.addressLabel,
      ].indexed) {
        final l = tester.getRect(find.text(label));
        expect(l.left, 39 + 8);
        expect(_input(tester, i).top - l.bottom, 6);
        expect(
          tester.widget<Text>(find.text(label)).style,
          AppTextStyles.cardFieldLabel,
        );
      }

      // Prefill (read the controllers: some Figma hints equal the values,
      // e.g. "Steve Harvey", "Address Line 1").
      String value(int i) => tester
          .widget<TextField>(_in(_field(i), find.byType(TextField)))
          .controller!
          .text;
      expect(value(0), 'Steve Harvey');
      expect(value(1), 'steve@example.com');
      expect(value(3), 'Address Line 1');
      expect(value(4), 'Lahore');
      expect(value(5), 'Punjab');
      expect(value(6), '54000');
      expect(value(7), 'Pakistan');

      // Phone read-only, greyed, helper under it.
      final phoneField = tester.widget<TextField>(
        _in(_field(2), find.byType(TextField)),
      );
      expect(phoneField.enabled, isFalse);
      expect(phoneField.style, AppTextStyles.readOnlyInput);
      expect(phoneField.controller!.text, '+923001234567');
      final helper = find.text(AppStrings.phoneCantChange);
      expect(tester.widget<Text>(helper).style, AppTextStyles.helperText);
      expect(tester.getTopLeft(helper).dx, 39 + 8);
      expect(tester.getTopLeft(helper).dy, 418 + 48 + 2);
      expect(
        tester.getBottomLeft(helper).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.text(AppStrings.addressLabel)).dy,
        ),
      );

      // Update at 714, no grey panel.
      final update = find.widgetWithText(CustomButton, AppStrings.update);
      expect(tester.getRect(update), const Rect.fromLTWH(39, 714, 297, 48));
    });

    testWidgets('validation: name required, email format', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openEditProfile(tester);
      await tester.enterText(_in(_field(0), find.byType(TextField)), '  ');
      await tester.enterText(_in(_field(1), find.byType(TextField)), 'steve@');
      await tester.tap(find.text(AppStrings.update));
      await tester.pump();
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.fullNameLabel)),
        findsOneWidget,
      );
      expect(find.text(AppStrings.invalidEmail), findsOneWidget);
      expect(fakes.profile.updateCalls, 0);
      expect(find.byType(EditProfileView), findsOneWidget);
    });

    testWidgets('Update saves, goes back, header + Home update', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openEditProfile(tester);
      await tester.enterText(
        _in(_field(0), find.byType(TextField)),
        'Steve Smith',
      );
      await tester.enterText(_in(_field(1), find.byType(TextField)), '');
      await tester.enterText(_in(_field(4), find.byType(TextField)), 'Karachi');
      await tester.tap(find.text(AppStrings.update));
      await tester.pumpAndSettle();

      expect(fakes.profile.updateCalls, 1);
      final saved = fakes.profile.current;
      expect(saved.fullName, 'Steve Smith');
      expect(saved.email, ''); // optional, cleared
      expect(saved.city, 'Karachi');
      expect(saved.phone, '+923001234567'); // never changed
      expect(find.byType(EditProfileView), findsNothing);
      expect(find.text(AppStrings.profileUpdated), findsOneWidget);
      expect(_profileText('Steve Smith'), findsOneWidget);
      await _flushSnackbar(tester);

      await tester.tap(find.text(AppStrings.navHome));
      await tester.pumpAndSettle();
      expect(
        _in(find.byType(HomeContent), find.text('Steve Smith')),
        findsOneWidget,
      );
      expect(
        _in(find.byType(HomeContent), find.text('Karachi')),
        findsOneWidget,
      );
    });

    testWidgets('photo: choose (shown at once, no wait for the server), '
        'shown everywhere, remove', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      fakes.photos.next = Uint8List.fromList(_tinyPng);
      await _openEditProfile(tester);

      // No photo yet: only "Choose from gallery".
      await tester.tap(find.byType(UserAvatar));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.chooseFromGallery), findsOneWidget);
      expect(find.text(AppStrings.removePhoto), findsNothing);

      final gate = Completer<void>();
      fakes.profile.photoGate = gate;
      await tester.tap(find.text(AppStrings.chooseFromGallery));
      await tester.pump();
      await tester.pump();
      expect(fakes.photos.pickCalls, 1);
      // Never acknowledged yet: the photo is already shown, no spinner.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        tester
            .widget<CircleAvatar>(
              _in(find.byType(UserAvatar), find.byType(CircleAvatar)),
            )
            .backgroundImage,
        isA<MemoryImage>(),
      );
      gate.complete();
      fakes.profile.photoGate = null;
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(fakes.profile.current.photoBase64, base64Encode(_tinyPng));
      final circle = tester.widget<CircleAvatar>(
        _in(find.byType(UserAvatar), find.byType(CircleAvatar)),
      );
      expect(circle.backgroundImage, isA<MemoryImage>());

      // Now "Remove photo" is offered.
      await tester.tap(find.byType(UserAvatar));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.removePhoto));
      await tester.pumpAndSettle();
      expect(fakes.profile.current.photoBase64, '');
      expect(
        tester
            .widget<CircleAvatar>(
              _in(find.byType(UserAvatar), find.byType(CircleAvatar)),
            )
            .backgroundImage,
        isNull,
      );
    });

    testWidgets('photo over 500 KB: snackbar, nothing saved', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      fakes.photos.next = Uint8List(400 * 1024);
      await _openEditProfile(tester);
      await tester.tap(find.byIcon(AppIcons.camera));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.chooseFromGallery));
      await tester.pump();
      await tester.pump();
      expect(find.text(AppStrings.photoTooLarge), findsOneWidget);
      expect(fakes.profile.current.photoBase64, '');
      await _flushSnackbar(tester);
    });

    testWidgets('Home header shows the saved photo', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      fakes.profile.current = fakes.profile.current.copyWith(
        photoBase64: base64Encode(_tinyPng),
      );
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      final home = tester.widget<CircleAvatar>(
        _in(
          _in(find.byType(HomeContent), find.byType(UserAvatar)),
          find.byType(CircleAvatar),
        ),
      );
      expect(home.backgroundImage, isA<MemoryImage>());
      expect(
        tester.getSize(_in(find.byType(HomeContent), find.byType(UserAvatar))),
        const Size(46, 46),
      );
    });
  });

  group('No overflow', () {
    for (final size in [figmaFrame, smallPhone]) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('Profile with many orders at $label', (tester) async {
        useScreen(tester, size);
        registerFakeAuth();
        final now = clock.now();
        for (var i = 0; i < 8; i++) {
          fakes.orders.seed(
            _uid,
            _order(
              1000000 + i,
              now.subtract(Duration(days: i + 1)),
              status: OrderStatus.delivered,
            ),
          );
        }
        fakes.profile.current = fakes.profile.current.copyWith(
          fullName: 'A Very Long Customer Name That Will Not Fit',
          addressLine: 'House 123, Street 45, A Very Long Neighbourhood Name',
        );
        await _openProfile(tester);
        await tester.tap(_profileText(AppStrings.history));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Last card scrolls fully above the bottom nav.
        final navTop = tester.getTopLeft(find.byType(CustomBottomNavBar)).dy;
        expect(
          tester.getRect(find.byType(ProfileOrderCard).last).bottom,
          lessThanOrEqualTo(navTop),
        );
      });

      testWidgets('Edit Profile with keyboard + errors at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openEditProfile(tester);
        await tester.enterText(_in(_field(0), find.byType(TextField)), '');
        await tester.tap(find.text(AppStrings.update));
        await tester.pump();
        tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
        await tester.tap(_in(_field(7), find.byType(TextField)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_input(tester, 7).bottom, lessThanOrEqualTo(size.height * 0.6));
      });
    }
  });
}
