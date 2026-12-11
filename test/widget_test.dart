import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_sizes.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/views/sign_in/sign_in_view.dart';
import 'package:smart_canteen/views/sign_up/sign_up_view.dart';
import 'package:smart_canteen/widgets/auth_footer_text.dart';
import 'package:smart_canteen/widgets/custom_button.dart';

// These tests never reach Firebase: AuthService only touches
// FirebaseAuth.instance when a sign-in/up call passes validation.

/// Simulates the Figma iPhone frame: 375 x 812, 44px status bar,
/// 34px home indicator.
void _useFigmaFrame(WidgetTester tester) {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: 44, bottom: 34);
  tester.view.viewPadding = FakeViewPadding(top: 44, bottom: 34);
  addTearDown(tester.view.reset);
}

Future<void> _pumpApp(WidgetTester tester, String route) async {
  await tester.pumpWidget(SmartCanteenApp(initialRoute: route));
  await tester.pumpAndSettle();
}

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

void main() {
  tearDown(Get.reset);

  testWidgets('Sign In shows validation errors for an empty form', (
    tester,
  ) async {
    await _pumpApp(tester, AppRoutes.signIn);
    expect(find.byType(SignInView), findsOneWidget);

    await tester.tap(find.byType(CustomButton));
    await tester.pump();

    expect(
      find.text(AppStrings.fieldRequired(AppStrings.phoneLabel)),
      findsOneWidget,
    );
    expect(
      find.text(AppStrings.fieldRequired(AppStrings.passwordLabel)),
      findsOneWidget,
    );
  });

  testWidgets('Sign In matches Figma positions and styles', (tester) async {
    _useFigmaFrame(tester);
    await _pumpApp(tester, AppRoutes.signIn);

    final title = find.text(AppStrings.signIn).first;
    final fields = find.byType(TextField);

    expect(_top(tester, title), 60);
    expect(tester.getSize(title).height, 36);
    expect(_top(tester, find.byType(Image)), 139);
    expect(tester.getSize(find.byType(Image)), const Size(117, 106));
    expect(_top(tester, find.text(AppStrings.phoneLabel)), 304);
    expect(_top(tester, fields.at(0)), 327);
    expect(tester.getSize(fields.at(0)).height, 48);
    expect(_top(tester, find.text(AppStrings.passwordLabel)), 380);
    expect(_top(tester, fields.at(1)), 403);
    expect(_top(tester, find.text(AppStrings.forgotPassword)), 459);
    expect(
      tester.getTopRight(find.text(AppStrings.forgotPassword)).dx,
      tester.getTopRight(fields.at(1)).dx,
    );
    expect(_top(tester, find.byType(CustomButton)), 507);
    expect(tester.getSize(find.byType(CustomButton)).height, 48);
    expect(_top(tester, find.byType(AuthFooterText)), 733);
    expect(tester.getSize(find.byType(AuthFooterText)).height, 16);

    final titleStyle = tester.widget<Text>(title).style!;
    expect(titleStyle.fontFamily, AppTextStyles.fontFamily);
    expect(titleStyle.fontWeight, FontWeight.w500);
    expect(titleStyle.color, AppColors.title);

    final footer = tester.widget<Text>(
      find.text('${AppStrings.dontHaveAccount} '),
    );
    expect(footer.style!.fontFamily, AppTextStyles.footerFontFamily);
    expect(footer.style!.fontSize, 14);
  });

  testWidgets('Sign Up matches Figma positions', (tester) async {
    _useFigmaFrame(tester);
    await _pumpApp(tester, AppRoutes.signUp);
    expect(find.byType(SignUpView), findsOneWidget);

    final fields = find.byType(TextField);
    // Figma tops; everything under the account-type toggle (not in the
    // frame) sits AppSizes.signUpToggleShift (25) lower.
    const s = AppSizes.signUpToggleShift;
    expect(s, 25);
    // Order: Full Name, Phone, Address, City, State, Zip, Country, Password.
    const expectedTops = [162.0, 247, 332, 388, 388, 444, 444, 530];
    for (var i = 0; i < expectedTops.length; i++) {
      expect(
        _top(tester, fields.at(i)),
        expectedTops[i] + s,
        reason: 'field $i',
      );
    }
    expect(_top(tester, find.text(AppStrings.signUp).first), 60);
    expect(_top(tester, find.text(AppStrings.fullNameLabel)), 139 + s);
    expect(_top(tester, find.text(AppStrings.phoneLabel)), 224 + s);
    expect(_top(tester, find.text(AppStrings.addressLabel)), 309 + s);
    expect(_top(tester, find.text(AppStrings.passwordLabel)), 507 + s);
    expect(_top(tester, find.byType(CustomButton)), 634 + s);
    // The footer stays at Figma 733 (no scrolling on the Figma frame).
    expect(_top(tester, find.byType(AuthFooterText)), 733);

    // Half fields: 16px gap, equal widths.
    final city = tester.getRect(fields.at(3));
    final state = tester.getRect(fields.at(4));
    expect(state.left - city.right, 16);
    expect(city.width, state.width);
  });

  testWidgets('Sign Up scrolls without overflow when the keyboard is open', (
    tester,
  ) async {
    _useFigmaFrame(tester);
    tester.view.viewInsets = FakeViewPadding(bottom: 300);
    await _pumpApp(tester, AppRoutes.signUp);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('"Sign up" link opens Sign Up', (tester) async {
    await _pumpApp(tester, AppRoutes.signIn);

    await tester.tap(find.text(AppStrings.signUpLink));
    await tester.pumpAndSettle();

    expect(find.byType(SignUpView), findsOneWidget);
  });
}
