import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/controllers/payment_controller.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_icons.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/views/add_card/add_card_view.dart';
import 'package:smart_canteen/views/home/home_view.dart';
import 'package:smart_canteen/views/payment_methods/payment_methods_view.dart';
import 'package:smart_canteen/views/payment_successful/payment_successful_view.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/bottom_action_panel.dart';
import 'package:smart_canteen/widgets/circle_close_button.dart';
import 'package:smart_canteen/widgets/custom_button.dart';
import 'package:smart_canteen/widgets/custom_text_field.dart';
import 'package:smart_canteen/widgets/payment_option_box.dart';

import 'helpers/fakes.dart';

/// Home → Cart → Order Summary → Add Delivery Address → Payment Methods.
Future<void> _openPaymentMethods(WidgetTester tester) async {
  await tester.pumpWidget(const SmartCanteenApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.navCart));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.proceedToOrder));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.continueText)); // summary
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.continueText)); // address
  await tester.pumpAndSettle();
  expect(find.byType(PaymentMethodsView), findsOneWidget);
}

Future<void> _openAddCard(WidgetTester tester) async {
  await _openPaymentMethods(tester);
  await tester.tap(find.text(AppStrings.addCard));
  await tester.pumpAndSettle();
  expect(find.byType(AddCardView), findsOneWidget);
}

/// Pays with Paypal → Payment Successful.
Future<void> _openSuccess(WidgetTester tester) async {
  await _openPaymentMethods(tester);
  await tester.tap(find.text(AppStrings.paypal));
  await tester.pump();
  await tester.tap(find.text(AppStrings.payAndConfirm));
  await tester.pumpAndSettle();
  expect(find.byType(PaymentSuccessfulView), findsOneWidget);
}

Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Finder _icon(String asset) =>
    find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset);

Finder _panelButton() =>
    _in(find.byType(BottomActionPanel), find.byType(CustomButton));

Finder _field(int i) => find.byType(CustomTextField).at(i);

/// The 48px input of the i-th CustomTextField (without its label).
Rect _input(WidgetTester tester, int i) =>
    tester.getRect(_in(_field(i), find.byType(TextFormField)));

const _addCardLabels = [
  AppStrings.cardHolderName,
  AppStrings.cardNumber,
  AppStrings.expireDate,
  AppStrings.cvv,
];

const _addCardHints = [
  AppStrings.enterName,
  AppStrings.cardNumberHint,
  AppStrings.expiryHint,
  AppStrings.cvvHint,
];

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Future<void> _fillCard(WidgetTester tester) async {
  await tester.enterText(
    _in(_field(0), find.byType(TextField)),
    'Steve Harvey',
  );
  await tester.enterText(
    _in(_field(1), find.byType(TextField)),
    '4000123412345678',
  );
  await tester.enterText(_in(_field(2), find.byType(TextField)), '122099');
  await tester.enterText(_in(_field(3), find.byType(TextField)), '321');
  await tester.pump();
}

void _expectPanel(WidgetTester tester) {
  expect(
    tester.getRect(find.byType(BottomActionPanel)),
    const Rect.fromLTWH(0, 812 - 118, 375, 118),
  );
  expect(tester.getRect(_panelButton()), const Rect.fromLTWH(16, 714, 343, 48));
}

void main() {
  tearDown(Get.reset);

  group('Payment Methods', () {
    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPaymentMethods(tester);
      expect(find.text(AppStrings.navHome), findsNothing); // no bottom nav

      // Back 40 x 40 at (24, 58); title left-aligned 10 after it.
      expect(
        tester.getRect(find.byType(BackSquareButton)),
        const Rect.fromLTWH(24, 58, 40, 40),
      );
      final title = find.text(AppStrings.paymentMethods);
      expect(tester.getTopLeft(title).dx, 24 + 40 + 10);
      expect(tester.getCenter(title).dy, 78);
      expect(tester.widget<Text>(title).style, AppTextStyles.appBarTitleLeft);

      expect(
        tester.getTopLeft(find.text(AppStrings.creditDebitCard)),
        const Offset(24, 127),
      );
      expect(
        tester.widget<Text>(find.text(AppStrings.creditDebitCard)).style,
        AppTextStyles.paymentHeading,
      );

      // Card row 327 x 50 at (24, 159): icon 13, text 48 from its left.
      final boxes = find.byType(PaymentOptionBox);
      final card = tester.getRect(boxes.at(0));
      expect(card, const Rect.fromLTWH(24, 159, 327, 50));
      final cardIcon = tester.getRect(_icon(AppAssets.iconCard));
      expect(cardIcon.size, const Size(20, 20));
      expect(cardIcon.left, 24 + 13);
      expect(cardIcon.center.dy, card.center.dy);
      final addCard = find.text(AppStrings.addCard);
      expect(tester.getTopLeft(addCard).dx, 24 + 48);
      expect(tester.widget<Text>(addCard).style, AppTextStyles.paymentOption);

      // Box style: white, r8, 1px #F0F0F0, shadow black 5% blur 8 (0,2).
      final deco =
          tester
                  .widget<DecoratedBox>(
                    _in(boxes.at(0), find.byType(DecoratedBox)).first,
                  )
                  .decoration
              as BoxDecoration;
      expect(deco.color, AppColors.white);
      expect(deco.borderRadius, BorderRadius.circular(8));
      expect((deco.border! as Border).top.color, AppColors.paymentBorder);
      expect(deco.boxShadow!.single.color, AppColors.paymentShadow);
      expect(deco.boxShadow!.single.blurRadius, 8);
      expect(deco.boxShadow!.single.offset, const Offset(0, 2));

      expect(
        tester.getTopLeft(find.text(AppStrings.morePaymentOptions)),
        const Offset(24, 235),
      );

      // Group at 268: 3 rows of 47 + two 1px dividers.
      final group = tester.getRect(boxes.at(1));
      expect(group, const Rect.fromLTWH(24, 268, 327, 47 * 3 + 2));
      final paypalIcon = tester.getRect(_icon(AppAssets.iconPaypal));
      expect(paypalIcon.left, 24 + 12);
      expect(paypalIcon.center.dy, 268 + 47 / 2);
      expect(tester.getTopLeft(find.text(AppStrings.paypal)).dx, 24 + 37);
      expect(
        tester.getRect(_icon(AppAssets.iconApple)).center.dy,
        268 + 47 + 1 + 47 / 2,
      );
      expect(
        tester.getRect(_icon(AppAssets.iconGoogle)).center.dy,
        268 + (47 + 1) * 2 + 47 / 2,
      );

      expect(find.text(AppStrings.payAndConfirm), findsOneWidget);
      _expectPanel(tester);
    });

    testWidgets('Pay & Confirm with nothing selected shows a snackbar', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPaymentMethods(tester);
      await tester.tap(find.text(AppStrings.payAndConfirm));
      await tester.pump();
      expect(find.text(AppStrings.selectPaymentMethod), findsOneWidget);
      expect(find.byType(PaymentMethodsView), findsOneWidget);
      expect(Get.find<CartController>().items, hasLength(2));
      await _flushSnackbar(tester);
    });

    testWidgets('selecting an option: teal text + check, single choice', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPaymentMethods(tester);
      expect(find.byIcon(AppIcons.checkCircle), findsNothing);

      await tester.tap(find.text(AppStrings.applePay));
      await tester.pump();
      expect(
        tester.widget<Text>(find.text(AppStrings.applePay)).style,
        AppTextStyles.paymentOptionSelected,
      );
      final check = find.byIcon(AppIcons.checkCircle);
      expect(check, findsOneWidget);
      expect(tester.getSize(check), const Size(18, 18));
      expect(tester.getRect(check).right, 351 - 12);

      await tester.tap(find.text(AppStrings.googlePay));
      await tester.pump();
      expect(find.byIcon(AppIcons.checkCircle), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(AppStrings.applePay)).style,
        AppTextStyles.paymentOption,
      );
      expect(
        Get.find<PaymentController>().selected.value,
        PaymentMethod.googlePay,
      );
    });

    testWidgets('back returns to Add Delivery Address', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPaymentMethods(tester);
      await tester.tap(find.byType(BackSquareButton));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.deliveryInstructions), findsOneWidget);
    });
  });

  group('Add Card', () {
    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddCard(tester);

      expect(
        tester.getRect(find.byType(CircleCloseButton)),
        const Rect.fromLTWH(26, 50, 42, 42),
      );
      final closeBox = tester.widget<Container>(
        _in(find.byType(CircleCloseButton), find.byType(Container)),
      );
      expect(
        (closeBox.decoration! as BoxDecoration).color,
        AppColors.closeButtonBackground,
      );
      expect(tester.getSize(find.byIcon(AppIcons.close)), const Size(18, 18));
      final title = _in(
        find.byType(AddCardView),
        find.text(AppStrings.addCard),
      );
      expect(tester.getTopLeft(title).dx, 88);
      expect(tester.getCenter(title).dy, 71);

      // Label style: Poppins 400 12, line height 1.0, #9AA0A6.
      final labelStyle = tester
          .widget<Text>(find.text(AppStrings.cardHolderName))
          .style!;
      expect(labelStyle, AppTextStyles.cardFieldLabel);
      expect(labelStyle.fontSize, 12);
      expect(labelStyle.height, 1.0);
      expect(labelStyle.color, AppColors.hint);

      // Vertical rhythm (375 x 812): top bar ends at 92; first label 24
      // below it (116), 12px label box, 6 gap, 48 field, 16 to next label.
      Rect label(String s) => tester.getRect(find.text(s));
      expect(label(AppStrings.cardHolderName).top, 92 + 24);
      expect(_input(tester, 0), const Rect.fromLTWH(40, 134, 295, 48));
      expect(label(AppStrings.cardNumber).top, 134 + 48 + 16);
      expect(_input(tester, 1), const Rect.fromLTWH(40, 216, 295, 48));
      expect(label(AppStrings.expireDate).top, 216 + 48 + 16);
      expect(label(AppStrings.cvv).top, 216 + 48 + 16);
      final expiry = _input(tester, 2);
      final cvv = _input(tester, 3);
      expect(expiry.top, 298);
      expect(cvv.top, 298);
      expect(expiry.height, 48);
      expect(cvv.height, 48);
      expect(expiry.left, 40);
      expect(cvv.right, 375 - 40);
      expect(cvv.left - expiry.right, 18);
      expect(expiry.width, cvv.width);
      expect(label(AppStrings.cvv).left, cvv.left + 8);

      // Hints + CVV obscured, number keyboards.
      expect(find.text(AppStrings.enterName), findsOneWidget);
      expect(find.text(AppStrings.cardNumberHint), findsOneWidget);
      expect(find.text(AppStrings.expiryHint), findsOneWidget);
      expect(find.text(AppStrings.cvvHint), findsOneWidget);
      final cvvField = tester.widget<TextField>(
        _in(_field(3), find.byType(TextField)),
      );
      expect(cvvField.obscureText, isTrue);
      expect(cvvField.keyboardType, TextInputType.number);
      expect(
        tester
            .widget<TextField>(_in(_field(1), find.byType(TextField)))
            .keyboardType,
        TextInputType.number,
      );

      expect(find.text(AppStrings.addNewCard), findsOneWidget);
      _expectPanel(tester);
    });

    for (final size in [figmaFrame, largePhone, smallPhone]) {
      final sizeLabel = '${size.width.toInt()}x${size.height.toInt()}';
      testWidgets('alignment: equal margins, label spacing at $sizeLabel', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openAddCard(tester);

        // Fields stretch to the padded width: 40 on both sides.
        for (final i in [0, 1]) {
          final r = _input(tester, i);
          expect(r.left, 40);
          expect(size.width - r.right, 40);
          expect(r.height, 48);
        }
        final expiry = _input(tester, 2);
        final cvv = _input(tester, 3);
        expect(expiry.left, 40);
        expect(size.width - cvv.right, 40);
        expect(cvv.left - expiry.right, 18);
        expect(expiry.width, cvv.width);
        expect(expiry.top, cvv.top);

        for (var i = 0; i < 4; i++) {
          final field = _input(tester, i);
          final label = tester.getRect(find.text(_addCardLabels[i]));
          // Label 8 inside the field edge, 6 above it, never overlapping.
          expect(label.left, field.left + 8);
          expect(field.top - label.bottom, 6);
          // Hint vertically centred, 14 from the left.
          final hint = tester.getRect(find.text(_addCardHints[i]));
          expect(hint.center.dy, closeTo(field.center.dy, 0.5));
          expect(hint.left, field.left + 14);
        }
        // Both row labels on one line.
        expect(
          tester.getRect(find.text(AppStrings.expireDate)).top,
          tester.getRect(find.text(AppStrings.cvv)).top,
        );
        // 16 from a field's bottom to the next label.
        expect(
          tester.getRect(find.text(AppStrings.cardNumber)).top -
              _input(tester, 0).bottom,
          16,
        );
        expect(
          tester.getRect(find.text(AppStrings.expireDate)).top -
              _input(tester, 1).bottom,
          16,
        );
        // Title 20 after the close button, vertically centred with it.
        final close = tester.getRect(find.byType(CircleCloseButton));
        final title = tester.getRect(
          _in(find.byType(AddCardView), find.text(AppStrings.addCard)),
        );
        expect(close.left, 26);
        expect(title.left - close.right, 20);
        expect(title.center.dy, close.center.dy);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('formats while typing; empty form shows errors', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddCard(tester);

      await tester.tap(find.text(AppStrings.addNewCard));
      await tester.pump();
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.cardHolderName)),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.cardNumber)),
        findsOneWidget,
      );
      expect(find.byType(AddCardView), findsOneWidget);

      await _fillCard(tester);
      expect(find.text('4000 1234 1234 5678'), findsOneWidget);
      expect(find.text('12/2099'), findsOneWidget);
    });

    testWidgets('Add New Card saves only last 4 and returns, selected', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddCard(tester);
      await _fillCard(tester);
      await tester.tap(find.text(AppStrings.addNewCard));
      await tester.pumpAndSettle();

      expect(find.byType(PaymentMethodsView), findsOneWidget);
      expect(find.text(AppStrings.savedCardLabel('5678')), findsOneWidget);
      expect(find.text(AppStrings.change), findsOneWidget);
      expect(find.byIcon(AppIcons.checkCircle), findsOneWidget);
      // Selected card: teal border.
      final deco =
          tester
                  .widget<DecoratedBox>(
                    _in(
                      find.byType(PaymentOptionBox).first,
                      find.byType(DecoratedBox),
                    ).first,
                  )
                  .decoration
              as BoxDecoration;
      expect((deco.border! as Border).top.color, AppColors.primary);

      // Nothing of the full number / CVV is left anywhere.
      final payment = Get.find<PaymentController>();
      expect(payment.numberController.text, isEmpty);
      expect(payment.cvvController.text, isEmpty);
      expect(find.textContaining('4000'), findsNothing);
      expect(payment.savedCard.value.toString(), 'SavedCard(**** 5678)');

      // "Change" re-opens an EMPTY form.
      await tester.tap(find.text(AppStrings.change));
      await tester.pumpAndSettle();
      expect(find.byType(AddCardView), findsOneWidget);
      expect(find.text(AppStrings.cardNumberHint), findsOneWidget);
    });

    testWidgets('closing wipes the typed number and CVV', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openAddCard(tester);
      await _fillCard(tester);
      await tester.tap(find.byType(CircleCloseButton));
      await tester.pumpAndSettle();
      expect(find.byType(PaymentMethodsView), findsOneWidget);
      final payment = Get.find<PaymentController>();
      expect(payment.numberController.text, isEmpty);
      expect(payment.cvvController.text, isEmpty);
      expect(payment.savedCard.value, isNull);
    });
  });

  group('Payment Successful', () {
    testWidgets('matches Figma positions; cart emptied', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSuccess(tester);
      expect(Get.find<CartController>().isEmpty, isTrue);
      expect(Get.find<PaymentController>().selected.value, isNull);
      expect(find.byType(BackSquareButton), findsNothing);
      expect(find.text(AppStrings.navHome), findsNothing);

      final image = find.byType(Image);
      expect(
        tester.getRect(image),
        const Rect.fromLTWH((375 - 224) / 2, 234, 224, 208),
      );
      expect(
        tester.widget<Image>(image).image,
        const AssetImage(AppAssets.congratulations),
      );

      final title = find.text(AppStrings.congratulations);
      expect(tester.getTopLeft(title).dy, 480);
      expect(tester.getCenter(title).dx, 375 / 2);
      final titleStyle = tester.widget<Text>(title).style!;
      expect(titleStyle, AppTextStyles.successTitle);
      expect(titleStyle.fontFamily, 'Sen');
      expect(titleStyle.fontVariations, const [FontVariation('wght', 700)]);
      expect(titleStyle.fontSize, 22);
      expect(titleStyle.color, AppColors.successTitle);

      final subtitle = find.text(AppStrings.paymentSuccessMessage);
      expect(tester.getTopLeft(subtitle).dy, 530);
      expect(tester.getCenter(subtitle).dx, 375 / 2);
      final subStyle = tester.widget<Text>(subtitle).style!;
      expect(subStyle.fontVariations, const [FontVariation('wght', 400)]);
      expect(subStyle.fontSize, 13);
      expect(subStyle.height, 1.5);
      expect(subStyle.color, AppColors.successSubtitle);

      expect(find.text(AppStrings.backToHome), findsOneWidget);
      _expectPanel(tester);
    });

    testWidgets('Back To Home goes Home', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSuccess(tester);
      await tester.tap(find.text(AppStrings.backToHome));
      await tester.pumpAndSettle();
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(PaymentSuccessfulView), findsNothing);
    });

    testWidgets('system back button also goes Home', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSuccess(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(PaymentSuccessfulView), findsNothing);
    });
  });

  group('No overflow', () {
    for (final size in [figmaFrame, largePhone, smallPhone]) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('Payment Methods (card saved + selected) at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openPaymentMethods(tester);
        Get.find<PaymentController>()
          ..savedCard.value = const SavedCard(
            holderName: 'A Very Long Card Holder Name For Testing',
            last4: '5678',
            expiry: '12/2099',
          )
          ..select(PaymentMethod.card);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Add Card with keyboard + errors at $label', (tester) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openAddCard(tester);
        await tester.tap(find.text(AppStrings.addNewCard)); // show errors
        await tester.pump();
        tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
        await tester.tap(_in(_field(3), find.byType(TextField)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // The CVV field can be scrolled above the keyboard.
        expect(
          tester.getRect(_field(3)).bottom,
          lessThanOrEqualTo(size.height * 0.6),
        );
      });

      testWidgets('Payment Successful at $label', (tester) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openSuccess(tester);
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Subtitle scrolls fully above the panel.
        final panelTop = tester.getTopLeft(find.byType(BottomActionPanel)).dy;
        expect(
          tester.getRect(find.text(AppStrings.paymentSuccessMessage)).bottom,
          lessThanOrEqualTo(panelTop),
        );
      });
    }
  });
}
