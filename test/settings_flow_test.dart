import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/controllers/payment_controller.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/address_model.dart';
import 'package:smart_canteen/models/payment_models.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_icons.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/views/order_summary/order_summary_view.dart';
import 'package:smart_canteen/views/payment_methods/payment_methods_view.dart';
import 'package:smart_canteen/views/settings/add_new_address_view.dart';
import 'package:smart_canteen/views/settings/address_view.dart';
import 'package:smart_canteen/views/settings/password_manager_view.dart';
import 'package:smart_canteen/views/settings/settings_view.dart';
import 'package:smart_canteen/views/sign_in/sign_in_view.dart';
import 'package:smart_canteen/widgets/address_card.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/bottom_action_panel.dart';
import 'package:smart_canteen/widgets/custom_button.dart';
import 'package:smart_canteen/widgets/custom_text_field.dart';
import 'package:smart_canteen/widgets/settings_row.dart';

import 'helpers/fakes.dart';

const _uid = 'test-uid';

Future<void> _openSettings(WidgetTester tester) async {
  await tester.pumpWidget(const SmartCanteenApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.navProfile));
  await tester.pumpAndSettle();
  await tester.tap(_icon(AppAssets.iconSetting));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsView), findsOneWidget);
}

Future<void> _openRow(WidgetTester tester, String label) async {
  await _openSettings(tester);
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Finder _icon(String asset) =>
    find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset);

Finder _dialogText(String text) =>
    _in(find.byType(AlertDialog), find.text(text));

Finder _field(int i) => find.byType(CustomTextField).at(i);

Rect _input(WidgetTester tester, int i) =>
    tester.getRect(_in(_field(i), find.byType(TextFormField)));

Finder _button(String text) => find.widgetWithText(CustomButton, text);

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void _expectTopBar(WidgetTester tester, String title) {
  expect(
    tester.getRect(find.byType(BackSquareButton).last),
    const Rect.fromLTWH(23, 53, 40, 40),
  );
  final t = find.text(title).first;
  expect(tester.getCenter(t), const Offset(375 / 2, 73));
  expect(tester.widget<Text>(t).style, AppTextStyles.sectionTitle);
}

void main() {
  tearDown(Get.reset);

  group('Settings', () {
    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSettings(tester);
      _expectTopBar(tester, AppStrings.settings);

      final rows = find.byType(SettingsRow);
      expect(rows, findsNWidgets(5));
      for (var i = 0; i < 5; i++) {
        expect(
          tester.getRect(rows.at(i)),
          Rect.fromLTWH(25, 104.0 + 62 * i, 325, 62),
        );
      }
      // First row centre at Figma 135; icon 9 in, label 49 in.
      final payIcon = tester.getRect(_icon(AppAssets.iconPaymentFile));
      expect(payIcon.size, const Size(20, 20));
      expect(payIcon.left, 25 + 9);
      expect(payIcon.center.dy, closeTo(135, 0.6));
      final label = find.text(AppStrings.paymentMethod);
      expect(tester.getTopLeft(label).dx, 25 + 49);
      expect(tester.widget<Text>(label).style, AppTextStyles.settingsRow);

      // Chevrons only on Payment Method and Change Password.
      final chevrons = _icon(AppAssets.iconForwardBlack);
      expect(chevrons, findsNWidgets(2));
      expect(tester.getRect(chevrons.first).size, const Size(16, 16));
      expect(tester.getRect(chevrons.first).right, 350);
      expect(_icon(AppAssets.iconLock), findsOneWidget);
      expect(_icon(AppAssets.iconLocation), findsOneWidget);
      expect(_icon(AppAssets.iconDeleteAccount), findsOneWidget);
      expect(find.byIcon(AppIcons.logout), findsOneWidget);

      // Dividers under every row except the last.
      Color dividerOf(int i) => tester
          .widget<ColoredBox>(_in(rows.at(i), find.byType(ColoredBox)).last)
          .color;
      for (var i = 0; i < 4; i++) {
        expect(dividerOf(i), AppColors.settingsDivider);
      }
      expect(dividerOf(4), AppColors.white);
    });

    testWidgets('Log Out: cancel keeps you signed in, confirm signs out', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await _openSettings(tester);
      await tester.tap(find.text(AppStrings.logOut));
      await tester.pumpAndSettle();
      expect(_dialogText(AppStrings.logOutTitle), findsOneWidget);
      await tester.tap(_dialogText(AppStrings.cancel));
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 0);

      await tester.tap(find.text(AppStrings.logOut));
      await tester.pumpAndSettle();
      await tester.tap(_dialogText(AppStrings.logOut));
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 1);
      expect(find.byType(SignInView), findsOneWidget);
    });
  });

  group('Delete Account', () {
    Future<void> confirmDelete(WidgetTester tester) async {
      await tester.tap(find.text(AppStrings.deleteAccount));
      await tester.pumpAndSettle();
      expect(_dialogText(AppStrings.deleteAccountMessage), findsOneWidget);
      await tester.tap(_dialogText(AppStrings.delete));
      // Not pumpAndSettle: while a password dialog is open after the data
      // was deleted, Settings shows its (endless) busy spinner.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> enterPassword(WidgetTester tester, String password) async {
      expect(_dialogText(AppStrings.confirmPasswordTitle), findsOneWidget);
      await tester.enterText(
        _in(find.byType(AlertDialog), find.byType(TextField)),
        password,
      );
      await tester.tap(_dialogText(AppStrings.confirm));
      await tester.pumpAndSettle();
    }

    testWidgets('recent login: deletes data, then the account', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await _openSettings(tester);
      await confirmDelete(tester);
      expect(fakes.profile.deleteAllCalls, 1);
      expect(auth.deleted, isTrue);
      expect(auth.reauthCalls, 0);
      expect(find.byType(SignInView), findsOneWidget);
      expect(find.text(AppStrings.accountDeleted), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('cancel deletes nothing', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await _openSettings(tester);
      await tester.tap(find.text(AppStrings.deleteAccount));
      await tester.pumpAndSettle();
      await tester.tap(_dialogText(AppStrings.cancel));
      await tester.pumpAndSettle();
      expect(fakes.profile.deleteAllCalls, 0);
      expect(auth.deleted, isFalse);
      expect(find.byType(SettingsView), findsOneWidget);
    });

    testWidgets('old login: password asked FIRST; wrong password deletes '
        'nothing', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..recentLogin = false;
      await _openSettings(tester);
      await confirmDelete(tester);
      await enterPassword(tester, 'wrong');
      expect(find.text(AppStrings.incorrectPassword), findsOneWidget);
      expect(fakes.profile.deleteAllCalls, 0);
      expect(auth.deleted, isFalse);
      await _flushSnackbar(tester);

      await confirmDelete(tester);
      await enterPassword(tester, 'secret1');
      expect(fakes.profile.deleteAllCalls, 1);
      expect(auth.deleted, isTrue);
      expect(find.byType(SignInView), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('requires-recent-login on delete: reauthenticate + retry', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..deleteNeedsReauth = true;
      await _openSettings(tester);
      await confirmDelete(tester);
      expect(fakes.profile.deleteAllCalls, 1); // data first
      await enterPassword(tester, 'secret1');
      expect(auth.reauthCalls, 1);
      expect(auth.deleted, isTrue);
      expect(find.byType(SignInView), findsOneWidget);
      await _flushSnackbar(tester);
    });
  });

  group('Payment Methods (settings mode)', () {
    testWidgets('chevrons on every row, plain Proceed button at 733', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.paymentMethod);
      expect(find.byType(PaymentMethodsView), findsOneWidget);
      expect(find.byType(BottomActionPanel), findsNothing);
      expect(find.text(AppStrings.payAndConfirm), findsNothing);

      final chevrons = _icon(AppAssets.iconForwardYellow);
      expect(chevrons, findsNWidgets(4)); // card + 3 options
      for (var i = 0; i < 4; i++) {
        final r = tester.getRect(chevrons.at(i));
        expect(r.size, const Size(16, 16));
        expect(r.right, 375 - 24 - 14);
      }
      expect(
        tester.getRect(_button(AppStrings.proceedToPayment)),
        const Rect.fromLTWH(25, 733, 325, 46),
      );
      expect(
        tester
            .widget<Text>(
              _in(_button(AppStrings.proceedToPayment), find.byType(Text)),
            )
            .style,
        AppTextStyles.stButton,
      );
      // Selected row: check before the chevron.
      await tester.tap(find.text(AppStrings.paypal));
      await tester.pump();
      final check = tester.getRect(find.byIcon(AppIcons.checkCircle));
      expect(tester.getRect(chevrons.at(1)).left - check.right, 8);
    });

    testWidgets('saves the default; cart has items → Order Summary, and '
        'checkout preselects it', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.paymentMethod);
      await tester.tap(find.text(AppStrings.googlePay));
      await tester.pump();
      await tester.tap(find.text(AppStrings.proceedToPayment));
      await tester.pumpAndSettle();
      expect(fakes.profile.current.defaultPaymentMethod, 'googlePay');
      expect(
        Get.find<PaymentController>().defaultMethod.value,
        PaymentMethod.googlePay,
      );
      expect(find.byType(OrderSummaryView), findsOneWidget);

      // Continue → address → checkout Payment Methods: Google Pay preselected.
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueText));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.payAndConfirm), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(AppStrings.googlePay).last).style,
        AppTextStyles.paymentOptionSelected,
      );
    });

    testWidgets('empty cart → snackbar + back to Settings', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openSettings(tester);
      Get.find<CartController>().clear();
      await tester.tap(find.text(AppStrings.paymentMethod));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.paypal));
      await tester.pump();
      await tester.tap(find.text(AppStrings.proceedToPayment));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsView), findsOneWidget);
      expect(find.text(AppStrings.defaultPaymentSaved), findsOneWidget);
      expect(fakes.profile.current.defaultPaymentMethod, 'paypal');
      await _flushSnackbar(tester);
    });

    testWidgets('stored default (user doc) is preselected at checkout', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      auth.profile = FakeAuthService.user.copyWith(
        defaultPaymentMethod: 'applePay',
      );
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
      expect(
        Get.find<PaymentController>().selected.value,
        PaymentMethod.applePay,
      );
      expect(find.byIcon(AppIcons.checkCircle), findsOneWidget);
    });
  });

  group('Password Manager', () {
    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.changePassword);
      expect(find.byType(PasswordManagerView), findsOneWidget);
      _expectTopBar(tester, AppStrings.newPasswordTitle);

      const tops = [143.0, 250.0, 335.0];
      const labels = [
        AppStrings.currentPassword,
        AppStrings.newPassword,
        AppStrings.confirmNewPassword,
      ];
      for (var i = 0; i < 3; i++) {
        final field = _input(tester, i);
        expect(field, Rect.fromLTWH(23, tops[i], 329, 44));
        // label occurrences: "New Password" is also the title → use last.
        final l = tester.getRect(_in(_field(i), find.text(labels[i])));
        expect(l.left, 25);
        expect(field.top - l.bottom, 3);
        expect(
          tester.widget<Text>(_in(_field(i), find.text(labels[i]))).style,
          AppTextStyles.passwordLabel,
        );
        // Eye PNG 18, 14 from the field's right edge, centred.
        final eye = tester.getRect(
          _in(_field(i), _icon(AppAssets.iconViewPassword)),
        );
        expect(eye.size, const Size(18, 18));
        expect(field.right - eye.right, 14);
        expect(eye.center.dy, field.center.dy);
        // Hint centred, 14 in.
        final hint = tester.getRect(
          _in(_field(i), find.text(AppStrings.passwordHint)),
        );
        expect(hint.center.dy, closeTo(field.center.dy, 0.5));
        expect(hint.left, field.left + 14);
      }
      expect(
        _input(tester, 0).top -
            tester.getRect(find.text(AppStrings.currentPassword)).bottom,
        3,
      );
      expect(tester.getRect(find.text(AppStrings.currentPassword)).top, 128);

      final forgot = find.text(AppStrings.forgotPassword);
      expect(tester.getTopRight(forgot), const Offset(375 - 23, 204));
      expect(tester.widget<Text>(forgot).style, AppTextStyles.forgotSmall);

      expect(
        tester.getRect(_button(AppStrings.updatePassword)),
        const Rect.fromLTWH(23, 720, 329, 46),
      );
      // Border #E0E0E0, radius 6.
      final deco = tester
          .widget<TextField>(_in(_field(0), find.byType(TextField)))
          .decoration!;
      final border = deco.enabledBorder! as OutlineInputBorder;
      expect(border.borderSide.color, AppColors.passwordFieldBorder);
      expect(border.borderRadius, BorderRadius.circular(6));
    });

    testWidgets('eye toggles visibility', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.changePassword);
      TextField field() =>
          tester.widget<TextField>(_in(_field(0), find.byType(TextField)));
      expect(field().obscureText, isTrue);
      await tester.tap(_in(_field(0), _icon(AppAssets.iconViewPassword)));
      await tester.pump();
      expect(field().obscureText, isFalse);
    });

    testWidgets('validation errors', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await _openRow(tester, AppStrings.changePassword);
      await tester.tap(find.text(AppStrings.updatePassword));
      await tester.pump();
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.currentPassword)),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.newPassword)),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.confirmNewPassword)),
        findsOneWidget,
      );

      Future<void> fill(String cur, String nw, String conf) async {
        await tester.enterText(_in(_field(0), find.byType(TextField)), cur);
        await tester.enterText(_in(_field(1), find.byType(TextField)), nw);
        await tester.enterText(_in(_field(2), find.byType(TextField)), conf);
        await tester.tap(find.text(AppStrings.updatePassword));
        await tester.pump();
      }

      await fill('secret1', 'abc', 'abc');
      expect(find.text(AppStrings.passwordTooShort), findsOneWidget);
      await fill('secret1', 'secret1', 'secret1');
      expect(find.text(AppStrings.newPasswordSameAsCurrent), findsOneWidget);
      await fill('secret1', 'newpass1', 'newpass2');
      expect(find.text(AppStrings.passwordsDontMatch), findsOneWidget);
      expect(auth.changePasswordCalls, 0);
    });

    testWidgets('wrong current password → error; right → updated + back', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await _openRow(tester, AppStrings.changePassword);
      Future<void> submit(String current) async {
        await tester.enterText(_in(_field(0), find.byType(TextField)), current);
        await tester.enterText(
          _in(_field(1), find.byType(TextField)),
          'newpass1',
        );
        await tester.enterText(
          _in(_field(2), find.byType(TextField)),
          'newpass1',
        );
        await tester.tap(find.text(AppStrings.updatePassword));
        await tester.pump();
      }

      await submit('nope12');
      expect(find.text(AppStrings.currentPasswordIncorrect), findsOneWidget);
      expect(auth.password, 'secret1');
      await _flushSnackbar(tester);

      await submit('secret1');
      await tester.pumpAndSettle();
      expect(auth.password, 'newpass1');
      expect(find.byType(SettingsView), findsOneWidget);
      expect(find.text(AppStrings.passwordUpdated), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('Forgot Password → contact admin dialog', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.changePassword);
      await tester.tap(find.text(AppStrings.forgotPassword));
      await tester.pumpAndSettle();
      expect(_dialogText(AppStrings.contactAdminMessage), findsOneWidget);
      await tester.tap(_dialogText(AppStrings.ok));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  group('Address', () {
    testWidgets('first open creates HOME; Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.address);
      expect(find.byType(AddressView), findsOneWidget);
      _expectTopBar(tester, AppStrings.address);

      final card = find.byType(AddressCard);
      expect(card, findsOneWidget);
      final c = tester.getRect(card);
      expect(c.topLeft, const Offset(25, 118));
      expect(c.width, 325);
      expect(c.height, greaterThanOrEqualTo(100));
      final type = _in(card, find.text('HOME'));
      expect(tester.getTopLeft(type), Offset(25 + 16, 118 + 16));
      expect(tester.widget<Text>(type).style, AppTextStyles.addressType);
      final text = _in(
        card,
        find.text('Address Line 1, Lahore, Punjab 54000, Pakistan'),
      );
      expect(tester.getTopLeft(text).dy, tester.getBottomLeft(type).dy + 10);
      expect(tester.widget<Text>(text).style, AppTextStyles.addressText);
      expect(tester.widget<Text>(text).maxLines, 3);
      expect(tester.getRect(text).right, lessThanOrEqualTo(c.right - 60));

      final edit = tester.getRect(_in(card, _icon(AppAssets.iconEditBlue)));
      final bin = tester.getRect(_in(card, _icon(AppAssets.iconBin)));
      expect(bin.size, const Size(16, 16));
      expect(edit.size, const Size(16, 16));
      expect(c.right - bin.right, 14);
      expect(bin.top - c.top, 14);
      expect(bin.left - edit.right, 10);
      expect(edit.top, bin.top);

      final deco =
          tester
                  .widget<Container>(_in(card, find.byType(Container)).first)
                  .decoration!
              as BoxDecoration;
      expect(deco.color, AppColors.addressCard);
      expect(deco.borderRadius, BorderRadius.circular(8));

      expect(
        tester.getRect(_button(AppStrings.addNewAddress)),
        const Rect.fromLTWH(25, 720, 325, 46),
      );
      expect(fakes.addresses.of(_uid), hasLength(1));
    });

    testWidgets('delete → empty state; HOME is not re-created', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.address);
      await tester.tap(_icon(AppAssets.iconBin));
      await tester.pumpAndSettle();
      await tester.tap(_dialogText(AppStrings.delete));
      await tester.pumpAndSettle();
      expect(find.byType(AddressCard), findsNothing);
      expect(find.text(AppStrings.noSavedAddresses), findsOneWidget);
      await _flushSnackbar(tester);

      await tester.tap(find.byType(BackSquareButton).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.address));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.noSavedAddresses), findsOneWidget);
    });

    testWidgets('edit: prefilled, saved uppercase, list updates', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.address);
      await tester.tap(_icon(AppAssets.iconEditBlue));
      await tester.pumpAndSettle();
      expect(find.byType(AddNewAddressView), findsOneWidget);
      expect(find.text(AppStrings.editAddress), findsOneWidget);
      String value(int i) => tester
          .widget<TextField>(_in(_field(i), find.byType(TextField)))
          .controller!
          .text;
      expect(value(0), 'HOME');
      expect(value(1), 'Address Line 1');
      expect(value(2), 'Lahore');

      await tester.enterText(_in(_field(0), find.byType(TextField)), 'office');
      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();
      expect(find.byType(AddressView), findsOneWidget);
      expect(find.text('OFFICE'), findsOneWidget);
      expect(fakes.addresses.of(_uid).single.type, 'OFFICE');
      await _flushSnackbar(tester);
    });
  });

  group('Add New Address', () {
    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.address);
      await tester.tap(find.text(AppStrings.addNewAddress));
      await tester.pumpAndSettle();
      expect(find.byType(AddNewAddressView), findsOneWidget);
      _expectTopBar(tester, AppStrings.addNewAddress);

      expect(_input(tester, 0), const Rect.fromLTWH(38, 156, 299, 48));
      expect(_input(tester, 1), const Rect.fromLTWH(38, 236, 299, 48));
      final type = tester.getRect(
        _in(_field(0), find.text(AppStrings.typeLabel)),
      );
      expect(type.topLeft, const Offset(46, 139));
      expect(
        tester.getRect(_in(_field(1), find.text(AppStrings.addressLabel))).top,
        219,
      );
      expect(
        tester
            .widget<Text>(_in(_field(0), find.text(AppStrings.typeLabel)))
            .style,
        AppTextStyles.addressFieldLabel,
      );
      final city = _input(tester, 2);
      final state = _input(tester, 3);
      expect(city.top, 291);
      expect(state.top, 291);
      expect(city.left, 38);
      expect(state.right, 375 - 38);
      expect(state.left - city.right, 19);
      expect(_input(tester, 4).top, 345);
      expect(_input(tester, 5).top, 345);
      expect(
        tester
            .widget<TextField>(_in(_field(4), find.byType(TextField)))
            .keyboardType,
        TextInputType.number,
      );
      expect(find.text(AppStrings.typeHint), findsOneWidget);
      expect(
        tester.getRect(_button(AppStrings.save)),
        const Rect.fromLTWH(25, 720, 325, 46),
      );
    });

    testWidgets('validation, then save adds a WORK card', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openRow(tester, AppStrings.address);
      await tester.tap(find.text(AppStrings.addNewAddress));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.save));
      await tester.pump();
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.typeLabel)),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.addressLabel)),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.cityLabel)),
        findsOneWidget,
      );

      await tester.enterText(_in(_field(0), find.byType(TextField)), 'work');
      await tester.enterText(
        _in(_field(1), find.byType(TextField)),
        'Office 5, Main Blvd',
      );
      await tester.enterText(_in(_field(2), find.byType(TextField)), 'Karachi');
      await tester.enterText(_in(_field(4), find.byType(TextField)), '74000');
      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();
      expect(find.byType(AddressView), findsOneWidget);
      expect(find.byType(AddressCard), findsNWidgets(2));
      expect(find.text('WORK'), findsOneWidget);
      expect(find.text('Office 5, Main Blvd, Karachi, 74000'), findsOneWidget);
      final saved = fakes.addresses.of(_uid).last;
      expect(saved, isA<AddressModel>());
      expect(saved.type, 'WORK');
      expect(find.text(AppStrings.addressSaved), findsOneWidget);
      await _flushSnackbar(tester);
    });
  });

  group('No overflow', () {
    for (final size in [figmaFrame, smallPhone]) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('Settings + Payment (settings mode) at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openSettings(tester);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(AppStrings.paymentMethod));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Password Manager with keyboard + errors at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openRow(tester, AppStrings.changePassword);
        await tester.tap(find.text(AppStrings.updatePassword));
        await tester.pump();
        tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
        await tester.tap(_in(_field(2), find.byType(TextField)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_input(tester, 2).bottom, lessThanOrEqualTo(size.height * 0.6));
      });

      testWidgets('Address with many cards at $label', (tester) async {
        useScreen(tester, size);
        registerFakeAuth();
        for (var i = 0; i < 6; i++) {
          await fakes.addresses.addAddress(
            _uid,
            AddressModel(
              type: 'place $i',
              addressLine:
                  'House $i, A Very Long Street Name That Wraps Over Lines',
              city: 'Lahore',
              state: 'Punjab',
              zipCode: '54000',
              country: 'Pakistan',
            ),
          );
        }
        await _openRow(tester, AppStrings.address);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Add New Address with keyboard + errors at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openRow(tester, AppStrings.address);
        await tester.tap(find.text(AppStrings.addNewAddress));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.save));
        await tester.pump();
        tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
        await tester.tap(_in(_field(5), find.byType(TextField)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_input(tester, 5).bottom, lessThanOrEqualTo(size.height * 0.6));
      });
    }
  });
}
