import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/app/routes/role_router.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/views/admin_dashboard/admin_dashboard_view.dart';
import 'package:smart_canteen/views/admin_shell/admin_shell_view.dart';
import 'package:smart_canteen/views/home/home_view.dart';
import 'package:smart_canteen/views/order_summary/order_summary_view.dart';
import 'package:smart_canteen/views/sign_in/sign_in_view.dart';
import 'package:smart_canteen/views/sign_up/sign_up_view.dart';
import 'package:smart_canteen/widgets/auth_footer_text.dart';
import 'package:smart_canteen/widgets/custom_button.dart';
import 'package:smart_canteen/widgets/segmented_toggle.dart';

import 'helpers/fakes.dart';

// The admin code below is a FAKE (FakeAuthService.fakeAdminCode). The real
// code exists only in the published Firestore rules.

const _newUser = UserModel(
  fullName: 'Ali Khan',
  phone: '03001112222',
  addressLine: 'Street 1',
  city: 'Lahore',
  state: 'Punjab',
  zipCode: '54000',
  country: 'Pakistan',
);

Future<void> _pumpApp(WidgetTester tester, String route) async {
  await tester.pumpWidget(SmartCanteenApp(initialRoute: route));
  await tester.pumpAndSettle();
}

Future<void> _settleSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Finder get _fields => find.byType(TextField);

Future<void> _selectAdmin(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.accountTypeAdmin));
  await tester.pumpAndSettle();
}

/// Admin form: Full Name, Phone, Password, Admin Access Code.
Future<void> _fillAdminForm(WidgetTester tester, String code) async {
  await tester.enterText(_fields.at(0), 'Admin One');
  await tester.enterText(_fields.at(1), '03009998888');
  await tester.enterText(_fields.at(2), 'secret1');
  await tester.enterText(_fields.at(3), code);
}

Future<void> _tapSignUp(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(CustomButton));
  await tester.tap(find.byType(CustomButton));
  await tester.pump();
  await tester.pump();
}

/// Makes the fake signed-in account an admin and caches the role.
Future<void> _becomeAdmin(FakeAuthService auth) async {
  auth.profile = auth.profile.copyWith(role: UserModel.roleAdmin);
  await auth.loadRole(FakeAuthService.user.uid);
}

void main() {
  tearDown(Get.reset);

  group('UserModel role', () {
    test('old docs without role and unknown roles read as user', () {
      expect(UserModel.fromMap(const {}).role, UserModel.roleUser);
      expect(
        UserModel.fromMap(const {'role': 'superuser'}).role,
        UserModel.roleUser,
      );
      expect(UserModel.fromMap(const {'role': 'admin'}).isAdmin, isTrue);
    });

    test('toMap writes role and never the admin code', () {
      final map = _newUser.copyWith(role: UserModel.roleAdmin).toMap();
      expect(map['role'], UserModel.roleAdmin);
      expect(map.containsKey(AuthService.adminCodeField), isFalse);
      expect(_newUser.toMap()['role'], UserModel.roleUser);
    });
  });

  group('AuthService.signUp', () {
    test('user: role user, no adminCode, role cached', () async {
      final auth = FakeAuthService(signedIn: false);
      final saved = await auth.signUp(_newUser, 'secret1');
      expect(saved.role, UserModel.roleUser);
      final doc = auth.writtenDocs[saved.uid]!;
      expect(doc['role'], UserModel.roleUser);
      expect(doc.containsKey(AuthService.adminCodeField), isFalse);
      expect(auth.currentRole, UserModel.roleUser);
    });

    test('admin with the right code: role admin + adminCode', () async {
      final auth = FakeAuthService(signedIn: false);
      final saved = await auth.signUp(
        _newUser,
        'secret1',
        adminCode: FakeAuthService.fakeAdminCode,
      );
      expect(saved.isAdmin, isTrue);
      final doc = auth.writtenDocs[saved.uid]!;
      expect(doc['role'], UserModel.roleAdmin);
      expect(doc[AuthService.adminCodeField], FakeAuthService.fakeAdminCode);
      expect(auth.isAdmin, isTrue);
      expect(auth.deletedCreatedUsers, 0);
    });

    test('wrong admin code: Auth user deleted, nothing written', () async {
      final auth = FakeAuthService(signedIn: false);
      await expectLater(
        auth.signUp(_newUser, 'secret1', adminCode: 'wrong'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            AppStrings.invalidAdminCode,
          ),
        ),
      );
      expect(auth.createdAuthUsers, 1);
      expect(auth.deletedCreatedUsers, 1);
      expect(auth.signedIn, isFalse);
      expect(auth.writtenDocs, isEmpty);
      expect(auth.currentRole, isNull);
      // The phone can register again (no half-created account left).
      await auth.signUp(_newUser, 'secret1');
      expect(auth.writtenDocs, hasLength(1));
    });

    test('other Firestore failure: Auth user deleted, friendly message', () {
      final auth = FakeAuthService(signedIn: false)
        ..writeFailCode = 'unavailable';
      expect(
        auth.signUp(
          _newUser,
          'secret1',
          adminCode: FakeAuthService.fakeAdminCode,
        ),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            AppStrings.networkError,
          ),
        ),
      );
    });

    test(
      'permission-denied for a USER is not reported as a bad code',
      () async {
        final auth = FakeAuthService(signedIn: false)
          ..writeFailCode = 'permission-denied';
        await expectLater(
          auth.signUp(_newUser, 'secret1'),
          throwsA(
            isA<AuthFailure>().having(
              (e) => e.message,
              'message',
              AppStrings.genericError,
            ),
          ),
        );
        expect(auth.deletedCreatedUsers, 1);
      },
    );
  });

  group('RoleRouter', () {
    test('homeFor', () {
      expect(RoleRouter.homeFor(UserModel.roleAdmin), AppRoutes.adminShell);
      expect(RoleRouter.homeFor(UserModel.roleUser), AppRoutes.home);
      expect(RoleRouter.homeFor(null), AppRoutes.home);
    });

    test('initialRoute by auth state and role', () async {
      expect(
        await RoleRouter.initialRoute(FakeAuthService(signedIn: false)),
        AppRoutes.signIn,
      );
      // Old account: FakeAuthService.user has no explicit role → user.
      final user = FakeAuthService();
      expect(await RoleRouter.initialRoute(user), AppRoutes.home);
      expect(user.currentRole, UserModel.roleUser);

      final admin = FakeAuthService()
        ..profile = FakeAuthService.user.copyWith(role: UserModel.roleAdmin);
      expect(await RoleRouter.initialRoute(admin), AppRoutes.adminShell);
      expect(admin.isAdmin, isTrue);

      final offline = FakeAuthService()
        ..getUserDataFailure = const AuthFailure(AppStrings.networkError);
      expect(await RoleRouter.initialRoute(offline), AppRoutes.home);
    });
  });

  group('Sign Up account-type toggle', () {
    testWidgets('Figma size and styles; User selected by default', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _pumpApp(tester, AppRoutes.signUp);

      final toggle = tester.getRect(find.byType(SegmentedToggle));
      expect(toggle.top, 108); // title 60 + 36 + 12
      expect(toggle.height, 40);
      expect(toggle.left, 39);
      expect(toggle.right, figmaFrame.width - 39);
      expect(
        tester.getTopLeft(find.text(AppStrings.fullNameLabel)).dy,
        toggle.bottom + 16,
      );

      // Selected pill: inset 3, half the inner width, on the left.
      final pill = tester.getRect(
        find.byKey(const ValueKey('segmented-toggle-pill')),
      );
      expect(pill.left, toggle.left + 3);
      expect(pill.top, toggle.top + 3);
      expect(pill.height, 34);
      expect(pill.width, (toggle.width - 6) / 2);

      Text text(String s) => tester.widget<Text>(find.text(s));
      DefaultTextStyle styleOf(String s) => tester.widget<DefaultTextStyle>(
        find
            .ancestor(of: find.text(s), matching: find.byType(DefaultTextStyle))
            .first,
      );
      expect(text(AppStrings.accountTypeUser).data, 'User');
      expect(styleOf(AppStrings.accountTypeUser).style.color, AppColors.white);
      expect(
        styleOf(AppStrings.accountTypeUser).style.fontWeight,
        FontWeight.w500,
      );
      expect(styleOf(AppStrings.accountTypeAdmin).style.color, AppColors.text);
      expect(
        styleOf(AppStrings.accountTypeAdmin).style,
        AppTextStyles.toggleUnselected,
      );
    });

    testWidgets('switches between the user and the admin form', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _pumpApp(tester, AppRoutes.signUp);

      expect(_fields, findsNWidgets(8));
      expect(find.text(AppStrings.addressLabel), findsOneWidget);
      expect(find.text(AppStrings.adminCodeLabel), findsNothing);

      await tester.tap(find.text(AppStrings.accountTypeAdmin));
      await tester.pump(const Duration(milliseconds: 100)); // mid-animation
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();

      expect(_fields, findsNWidgets(4));
      expect(find.text(AppStrings.fullNameLabel), findsOneWidget);
      expect(find.text(AppStrings.phoneLabel), findsOneWidget);
      expect(find.text(AppStrings.passwordLabel), findsOneWidget);
      expect(find.text(AppStrings.adminCodeLabel), findsOneWidget);
      expect(find.text(AppStrings.adminCodeHint), findsOneWidget);
      expect(find.text(AppStrings.addressLabel), findsNothing);
      expect(find.text(AppStrings.cityHint), findsNothing);
      // Admin code is obscured (eye toggle) and below Password.
      expect(tester.widget<TextField>(_fields.at(3)).obscureText, isTrue);
      expect(
        tester.getTopLeft(find.text(AppStrings.adminCodeLabel)).dy,
        greaterThan(tester.getTopLeft(find.text(AppStrings.passwordLabel)).dy),
      );
      // Button text and footer unchanged.
      expect(
        find.descendant(
          of: find.byType(CustomButton),
          matching: find.text(AppStrings.signUp),
        ),
        findsOneWidget,
      );
      expect(find.text(AppStrings.signInLink), findsOneWidget);

      await tester.tap(find.text(AppStrings.accountTypeUser));
      await tester.pumpAndSettle();
      expect(_fields, findsNWidgets(8));
      expect(find.text(AppStrings.adminCodeLabel), findsNothing);
    });

    testWidgets('admin form: code required, address not validated', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..signedIn = false;
      await _pumpApp(tester, AppRoutes.signUp);
      await _selectAdmin(tester);

      await _tapSignUp(tester);
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.adminCodeLabel)),
        findsOneWidget,
      );
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.addressLabel)),
        findsNothing,
      );
      expect(auth.createdAuthUsers, 0);
    });

    testWidgets('no overflow in admin mode (375 x 812, 360 x 640)', (
      tester,
    ) async {
      for (final size in [figmaFrame, smallPhone]) {
        useScreen(tester, size);
        registerFakeAuth();
        await _pumpApp(tester, AppRoutes.signUp);
        // Check every frame of both animations (user → admin → user).
        for (final label in [
          AppStrings.accountTypeAdmin,
          AppStrings.accountTypeUser,
        ]) {
          await tester.tap(find.text(label));
          for (var ms = 0; ms <= 250; ms += 25) {
            await tester.pump(const Duration(milliseconds: 25));
            expect(tester.takeException(), isNull, reason: '$size $label $ms');
          }
          await tester.pumpAndSettle();
        }
        await _selectAdmin(tester);
        expect(tester.takeException(), isNull, reason: '$size');
        // Admin form fits the Figma frame: footer still at 733.
        if (size == figmaFrame) {
          expect(
            tester.getTopLeft(find.byType(AuthFooterText)).dy,
            closeTo(733, 1),
          );
        }
        await tester.pumpWidget(const SizedBox());
        Get.reset();
      }
    });
  });

  group('Sign Up → role routing', () {
    testWidgets('wrong admin code: error, Auth user removed, stays', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..signedIn = false;
      await _pumpApp(tester, AppRoutes.signUp);
      await _selectAdmin(tester);
      await _fillAdminForm(tester, 'not-the-code');
      await _tapSignUp(tester);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.invalidAdminCode), findsOneWidget);
      expect(find.byType(SignUpView), findsOneWidget);
      expect(auth.createdAuthUsers, 1);
      expect(auth.deletedCreatedUsers, 1);
      expect(auth.signedIn, isFalse);
      expect(auth.writtenDocs, isEmpty);
      // The wrong code is wiped from the field.
      expect(tester.widget<TextField>(_fields.at(3)).controller!.text, isEmpty);
      await _settleSnackbar(tester);
    });

    testWidgets('admin with the right code opens the admin shell', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..signedIn = false;
      await _pumpApp(tester, AppRoutes.signUp);
      await _selectAdmin(tester);
      await _fillAdminForm(tester, FakeAuthService.fakeAdminCode);
      await _tapSignUp(tester);
      await tester.pumpAndSettle();

      expect(find.byType(AdminShellView), findsOneWidget);
      expect(find.byType(AdminDashboardView), findsOneWidget);
      final doc = auth.writtenDocs.values.single;
      expect(doc['role'], UserModel.roleAdmin);
      expect(doc['addressLine'], '');
    });

    testWidgets('user sign-up opens the user home', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..signedIn = false;
      await _pumpApp(tester, AppRoutes.signUp);
      const values = [
        'Ali Khan',
        '03001112222',
        'Street 1',
        'Lahore',
        'Punjab',
        '54000',
        'Pakistan',
        'secret1',
      ];
      for (var i = 0; i < values.length; i++) {
        await tester.enterText(_fields.at(i), values[i]);
      }
      await _tapSignUp(tester);
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
      final doc = auth.writtenDocs.values.single;
      expect(doc['role'], UserModel.roleUser);
      expect(doc.containsKey(AuthService.adminCodeField), isFalse);
    });
  });

  group('Sign In → role routing', () {
    Future<void> signIn(WidgetTester tester) async {
      await tester.enterText(_fields.at(0), '03001234567');
      await tester.enterText(_fields.at(1), 'secret1');
      await tester.tap(find.byType(CustomButton));
      await tester.pump();
      await tester.pumpAndSettle();
    }

    testWidgets('admin → admin shell', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..signedIn = false;
      auth.profile = auth.profile.copyWith(role: UserModel.roleAdmin);
      await _pumpApp(tester, AppRoutes.signIn);
      await signIn(tester);
      expect(find.byType(AdminShellView), findsOneWidget);
      expect(auth.isAdmin, isTrue);
    });

    testWidgets('old account without a role → user home', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()..signedIn = false;
      await _pumpApp(tester, AppRoutes.signIn);
      await signIn(tester);
      expect(find.byType(HomeView), findsOneWidget);
      expect(auth.currentRole, UserModel.roleUser);
    });

    testWidgets('role unreadable → signed out again, error shown', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth()
        ..signedIn = false
        ..getUserDataFailure = const AuthFailure(AppStrings.networkError);
      await _pumpApp(tester, AppRoutes.signIn);
      await signIn(tester);
      expect(find.byType(SignInView), findsOneWidget);
      expect(find.text(AppStrings.networkError), findsOneWidget);
      expect(auth.signOutCalls, 1);
      expect(auth.signedIn, isFalse);
      await _settleSnackbar(tester);
    });
  });

  group('Route middlewares', () {
    testWidgets('admins are sent from user routes to the admin shell', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _becomeAdmin(registerFakeAuth());
      await _pumpApp(tester, AppRoutes.home);
      expect(find.byType(AdminShellView), findsOneWidget);
      expect(find.byType(HomeView), findsNothing);

      for (final route in [AppRoutes.orderSummary, AppRoutes.trackOrder]) {
        Get.toNamed(route);
        await tester.pumpAndSettle();
        expect(find.byType(OrderSummaryView), findsNothing, reason: route);
        expect(find.byType(AdminShellView), findsWidgets, reason: route);
      }
    });

    testWidgets('non-admins are sent from the admin shell to home', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await auth.loadRole(FakeAuthService.user.uid);
      await _pumpApp(tester, AppRoutes.adminShell);
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(AdminShellView), findsNothing);
    });

    testWidgets('signed out: admin shell → Sign In', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth().signedIn = false;
      await _pumpApp(tester, AppRoutes.adminShell);
      expect(find.byType(SignInView), findsOneWidget);
    });

    testWidgets('admin shell Log Out → Sign In, role forgotten', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await _becomeAdmin(auth);
      await _pumpApp(tester, AppRoutes.adminShell);
      // Drawer → Log Out → confirm dialog → Log Out.
      await tester.tap(find.byKey(const ValueKey('admin-menu-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.logOut));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.logOutTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.logOut).last);
      await tester.pumpAndSettle();
      expect(find.byType(SignInView), findsOneWidget);
      expect(auth.signOutCalls, 1);
      expect(auth.currentRole, isNull);
    });
  });
}
