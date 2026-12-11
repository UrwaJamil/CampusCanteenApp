import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/product_model.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/views/add_delivery_address/add_delivery_address_view.dart';
import 'package:smart_canteen/views/home/home_view.dart';
import 'package:smart_canteen/views/order_summary/order_summary_view.dart';
import 'package:smart_canteen/views/payment_methods/payment_methods_view.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/bottom_action_panel.dart';
import 'package:smart_canteen/widgets/box_text_field.dart';
import 'package:smart_canteen/widgets/custom_button.dart';
import 'package:smart_canteen/widgets/order_summary_row.dart';

import 'helpers/fakes.dart';

const _address = 'Address Line 1, Lahore, Punjab, 54000, Pakistan';

Future<void> _openSummary(WidgetTester tester) async {
  await tester.pumpWidget(const SmartCanteenApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.navCart));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.proceedToOrder));
  await tester.pumpAndSettle();
}

Future<void> _openAddress(WidgetTester tester) async {
  await _openSummary(tester);
  await tester.tap(find.text(AppStrings.continueText));
  await tester.pumpAndSettle();
}

Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Finder _continueIn(Type screen) => _in(
  find.byType(screen),
  find.widgetWithText(CustomButton, AppStrings.continueText),
);

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  group('Order Summary', () {
    testWidgets('matches Figma positions and amounts', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSummary(tester);
      expect(find.byType(OrderSummaryView), findsOneWidget);
      expect(find.text(AppStrings.navHome), findsNothing); // no bottom nav

      // Back button 40 x 40 at (25, 52); title centred, vertically aligned.
      expect(
        tester.getRect(find.byType(BackSquareButton)),
        const Rect.fromLTWH(25, 52, 40, 40),
      );
      final title = find.text(AppStrings.orderSummary);
      expect(tester.getCenter(title), const Offset(375 / 2, 72));
      expect(tester.widget<Text>(title).style, AppTextStyles.sectionTitle);

      // "Order ID #1234567" at (27, 115).
      final orderId = find.textContaining(
        RegExp(r'^Order ID #\d{7}$'),
        findRichText: true,
      );
      expect(orderId, findsOneWidget);
      expect(tester.getTopLeft(orderId), const Offset(27, 115));

      // Rows: 2 cart lines + Delivery Charges, first at top 142.
      final rows = find.byType(OrderSummaryRow);
      expect(rows, findsNWidgets(3));
      final r0 = tester.getRect(rows.at(0));
      final r1 = tester.getRect(rows.at(1));
      expect(r0, const Rect.fromLTWH(18, 142, 339, 46));
      expect(r1.top - r0.bottom, 8);

      final label = _in(rows.at(0), find.text('Noodle Ex (3)'));
      expect(tester.getTopLeft(label).dx, 18 + 12);
      expect(tester.getCenter(label).dy, r0.center.dy);
      expect(tester.widget<Text>(label).style, AppTextStyles.orderItemName);
      final amount = _in(rows.at(0), find.text('Rs 1,500'));
      expect(tester.getTopRight(amount).dx, 357 - 10);
      expect(tester.getCenter(amount).dy, r0.center.dy);
      expect(tester.widget<Text>(amount).style, AppTextStyles.orderItemAmount);
      expect(
        _in(rows.at(2), find.text(AppStrings.deliveryCharges)),
        findsOneWidget,
      );
      expect(_in(rows.at(2), find.text('Rs 100')), findsOneWidget);

      // Panel: full width, 150 high, #F3F3F3, top radius 16.
      final panel = find.byType(BottomActionPanel);
      final p = tester.getRect(panel);
      expect(p, const Rect.fromLTWH(0, 812 - 150, 375, 150));
      final panelBox = tester.widget<Container>(
        _in(panel, find.byType(Container)).first,
      );
      final deco = panelBox.decoration! as BoxDecoration;
      expect(deco.color, AppColors.bottomPanel);
      expect(
        deco.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(16)),
      );

      // Total row 19 from the panel top, 16 from the sides.
      final totalLabel = _in(panel, find.text(AppStrings.total));
      expect(tester.getTopLeft(totalLabel), Offset(16, p.top + 19));
      expect(tester.widget<Text>(totalLabel).style, AppTextStyles.orderTotal);
      final totalAmount = _in(panel, find.text('Rs 3,100'));
      expect(tester.getTopRight(totalAmount), Offset(375 - 16, p.top + 19));

      // Continue at Figma top 713.
      expect(
        tester.getRect(_continueIn(OrderSummaryView)),
        const Rect.fromLTWH(16, 713, 343, 48),
      );
    });

    testWidgets('back returns to the cart', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSummary(tester);
      await tester.tap(find.byType(BackSquareButton));
      await tester.pumpAndSettle();
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.text(AppStrings.proceedToOrder), findsOneWidget);
    });
  });

  group('Add Delivery Address', () {
    testWidgets('matches Figma positions and prefills from the profile', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddress(tester);
      expect(find.byType(AddDeliveryAddressView), findsOneWidget);

      // Back (24, 60) 40 x 40; title left-aligned 11 after it, centred
      // vertically with it.
      expect(
        tester.getRect(find.byType(BackSquareButton)),
        const Rect.fromLTWH(24, 60, 40, 40),
      );
      final title = find.text(AppStrings.addDeliveryAddress).first;
      expect(tester.getTopLeft(title).dx, 24 + 40 + 11);
      expect(tester.getCenter(title).dy, 80);
      expect(tester.widget<Text>(title).style, AppTextStyles.appBarTitleLeft);

      // Labels and boxes.
      final addressLabel = find.text(AppStrings.addDeliveryAddress).last;
      expect(tester.getTopLeft(addressLabel), const Offset(46, 149));
      expect(
        tester.widget<Text>(addressLabel).style,
        AppTextStyles.deliveryLabel,
      );
      final boxes = find.byType(BoxTextField);
      expect(
        tester.getRect(boxes.at(0)),
        const Rect.fromLTWH(39, 171, 297, 80),
      );
      expect(
        tester.getTopLeft(find.text(AppStrings.deliveryInstructions)),
        const Offset(46, 273),
      );
      expect(
        tester.getRect(boxes.at(1)),
        const Rect.fromLTWH(39, 294, 297, 150),
      );

      // Box text: Lato 12 / 1.4; instructions justified.
      final fields = find.byType(TextField);
      final addressField = tester.widget<TextField>(fields.at(0));
      final instructionsField = tester.widget<TextField>(fields.at(1));
      expect(addressField.style, AppTextStyles.deliveryBoxText);
      expect(addressField.style!.fontFamily, 'Lato');
      expect(instructionsField.textAlign, TextAlign.justify);
      expect(
        addressField.decoration!.contentPadding,
        const EdgeInsets.fromLTRB(9, 10, 9, 10),
      );

      // Prefill.
      expect(addressField.controller!.text, _address);
      expect(
        instructionsField.controller!.text,
        AppStrings.deliveryInstructionsFor(_address),
      );

      // Panel 119 high, Continue at Figma top 713.
      expect(
        tester.getRect(find.byType(BottomActionPanel)),
        const Rect.fromLTWH(0, 812 - 119, 375, 119),
      );
      expect(
        tester.getRect(_continueIn(AddDeliveryAddressView)),
        const Rect.fromLTWH(16, 713, 343, 48),
      );
    });

    testWidgets('typing in the address keeps instructions in sync', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddress(tester);
      final fields = find.byType(TextField);

      await tester.enterText(fields.at(0), 'House 9, Karachi');
      await tester.pump();
      expect(
        find.text(AppStrings.deliveryInstructionsFor('House 9, Karachi')),
        findsOneWidget,
      );

      await tester.enterText(fields.at(1), 'Call me at the gate');
      await tester.enterText(fields.at(0), 'House 10, Karachi');
      await tester.pump();
      expect(find.text('Call me at the gate'), findsOneWidget);
    });

    testWidgets('empty address: red error, stays on the screen', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddress(tester);

      await tester.enterText(find.byType(TextField).at(0), '');
      await tester.tap(_continueIn(AddDeliveryAddressView));
      await tester.pump();

      final error = find.text(AppStrings.addressRequired);
      expect(error, findsOneWidget);
      expect(tester.widget<Text>(error).style!.color, AppColors.error);
      // Inside the 22px gap: under the box, above the next label.
      expect(tester.getTopLeft(error).dy, greaterThanOrEqualTo(171 + 80));
      expect(tester.getBottomLeft(error).dy, lessThanOrEqualTo(273));
      // Label 2 did not move.
      expect(
        tester.getTopLeft(find.text(AppStrings.deliveryInstructions)).dy,
        273,
      );
      expect(find.byType(AddDeliveryAddressView), findsOneWidget);
      expect(Get.find<CartController>().items, hasLength(2));
    });

    testWidgets('Continue opens Payment Methods (cart untouched)', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddress(tester);

      await tester.tap(_continueIn(AddDeliveryAddressView));
      await tester.pumpAndSettle();
      expect(find.byType(PaymentMethodsView), findsOneWidget);
      expect(Get.find<CartController>().items, hasLength(2));
    });

    testWidgets('back keeps the same order id', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSummary(tester);
      String id() => tester
          .widget<RichText>(
            find.byWidgetPredicate(
              (w) =>
                  w is RichText &&
                  w.text.toPlainText().startsWith(AppStrings.orderIdLabel),
            ),
          )
          .text
          .toPlainText();
      final before = id();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackSquareButton));
      await tester.pumpAndSettle();
      expect(find.byType(OrderSummaryView), findsOneWidget);
      expect(id(), before);

      // Address screen still works after coming back.
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      expect(find.byType(AddDeliveryAddressView), findsOneWidget);
      expect(find.text(_address), findsOneWidget);
    });
  });

  testWidgets('empty cart: Proceed to Order shows a snackbar instead', (
    tester,
  ) async {
    useScreen(tester, figmaFrame);
    registerFakeAuth();
    await tester.pumpWidget(
      const SmartCanteenApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();
    final cart = Get.find<CartController>()..clear();
    cart.proceedToOrder();
    await tester.pumpAndSettle();
    expect(find.byType(OrderSummaryView), findsNothing);
    expect(find.text(AppStrings.cartEmpty), findsOneWidget);
    await _flushSnackbar(tester);
  });

  group('No overflow', () {
    for (final size in [figmaFrame, smallPhone]) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('Order Summary with many items at $label', (tester) async {
        useScreen(tester, size);
        registerFakeAuth();
        await tester.pumpWidget(
          const SmartCanteenApp(initialRoute: AppRoutes.home),
        );
        await tester.pumpAndSettle();
        final cart = Get.find<CartController>();
        for (var i = 0; i < 12; i++) {
          cart.addItem(
            ProductModel(
              id: 'extra-$i',
              name: '${AppStrings.periPeriPizzaSmall} with a long name $i',
              price: 123456,
              imageAsset: AppAssets.bigPizza,
            ),
          );
        }
        await tester.tap(find.text(AppStrings.navCart));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.proceedToOrder));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Last row (Delivery Charges) ends above the panel.
        final panelTop = tester.getTopLeft(find.byType(BottomActionPanel)).dy;
        expect(
          tester.getRect(find.byType(OrderSummaryRow).last).bottom,
          lessThanOrEqualTo(panelTop),
        );
      });

      testWidgets('Add Delivery Address with the keyboard open at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openAddress(tester);
        expect(tester.takeException(), isNull);

        // Keyboard up (~40% of the height), focus the instructions box.
        tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
        await tester.tap(find.byType(TextField).at(1));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // The instructions box can be scrolled fully above the keyboard.
        final keyboardTop = size.height - size.height * 0.4;
        expect(
          tester.getRect(find.byType(BoxTextField).at(1)).bottom,
          lessThanOrEqualTo(keyboardTop),
        );
      });
    }
  });
}
