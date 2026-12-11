import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_constants.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/views/admin_shell/admin_shell_view.dart';
import 'package:smart_canteen/views/edit_profile/edit_profile_view.dart';
import 'package:smart_canteen/views/home/home_view.dart';
import 'package:smart_canteen/views/settings/password_manager_view.dart';
import 'package:smart_canteen/widgets/custom_text_field.dart';

import 'package:smart_canteen/widgets/user_avatar.dart';

import 'helpers/fakes.dart';

/// 1 x 1 transparent PNG.
const _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

Future<FakeAuthService> _admin() async {
  final auth = registerFakeAuth();
  auth.profile = auth.profile.copyWith(role: UserModel.roleAdmin);
  await auth.loadRole(FakeAuthService.user.uid);
  // Admins sign up without an address.
  fakes.profile.current = fakes.profile.current.copyWith(
    role: UserModel.roleAdmin,
    addressLine: '',
    city: '',
    state: '',
    zipCode: '',
    country: '',
  );
  return auth;
}

Future<void> _pump(WidgetTester tester, String route) async {
  await tester.pumpWidget(SmartCanteenApp(initialRoute: route));
  await tester.pumpAndSettle();
}

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  group('Edit Profile for admins', () {
    testWidgets('no address block; Update saves and closes at once', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _pump(tester, AppRoutes.adminShell);
      Get.toNamed(AppRoutes.editProfile);
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileView), findsOneWidget);
      expect(find.text(AppStrings.fullNameLabel), findsOneWidget);
      expect(find.text(AppStrings.emailLabel), findsOneWidget);
      expect(find.text(AppStrings.phoneLabel), findsOneWidget);
      expect(find.text(AppStrings.addressLabel), findsNothing);
      expect(find.text(AppStrings.cityHint), findsNothing);
      expect(find.text(AppStrings.zipCodeHint), findsNothing);
      expect(find.byType(CustomTextField), findsNWidgets(3));
      expect(
        tester
            .widget<CustomTextField>(find.byType(CustomTextField).at(2))
            .readOnly,
        isTrue,
      );

      await tester.enterText(find.byType(TextField).first, 'Admin Person');
      await tester.tap(find.text(AppStrings.update));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileView), findsNothing);
      expect(find.text(AppStrings.profileUpdated), findsOneWidget);
      expect(fakes.profile.current.fullName, 'Admin Person');
      expect(fakes.profile.current.addressLine, ''); // untouched
      await _flushSnackbar(tester);
    });
  });

  group('Edit Profile for users', () {
    testWidgets('users keep the address block', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _pump(tester, AppRoutes.editProfile);
      expect(find.text(AppStrings.addressLabel), findsOneWidget);
      expect(find.byType(CustomTextField), findsNWidgets(8));
    });
  });

  group('Drawer header photo', () {
    Future<void> openDrawer(WidgetTester tester) async {
      await _pump(tester, AppRoutes.adminShell);
      await tester.tap(find.byKey(const ValueKey('admin-menu-button')));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'no photo / no business name → zaraStore.png + "Smart Canteen"',
      (tester) async {
        useScreen(tester, figmaFrame);
        await _admin();
        await openDrawer(tester);
        final photo = find.byKey(const ValueKey('drawer-store-photo'));
        expect(photo, findsOneWidget);
        expect(tester.getSize(photo), const Size(48, 48));
        final avatar = tester.widget<UserAvatar>(photo);
        expect(avatar.fallbackAsset, AppAssets.zaraStore);
        expect(
          find.descendant(
            of: photo,
            matching: find.byKey(const ValueKey('avatar-fallback-asset')),
          ),
          findsOneWidget,
        );
        expect(find.text(AppConstants.canteenDisplayName), findsOneWidget);
        expect(find.text(AppConstants.canteenCity), findsOneWidget);
      },
    );

    testWidgets("the admin's businessName and store photo", (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.profile.current = fakes.profile.current.copyWith(
        photoBase64: _tinyPngBase64,
        businessName: 'Zara Store',
      );
      await openDrawer(tester);
      final photo = find.byKey(const ValueKey('drawer-store-photo'));
      expect(tester.getSize(photo), const Size(48, 48));
      expect(
        find.descendant(
          of: photo,
          matching: find.byKey(const ValueKey('avatar-fallback-asset')),
        ),
        findsNothing,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('drawer-business-name')))
            .data,
        'Zara Store',
      );
      expect(find.text(AppConstants.canteenDisplayName), findsNothing);
      expect(find.text(AppConstants.canteenCity), findsOneWidget);
    });
  });

  group('Role guards', () {
    const userRoutes = [
      AppRoutes.home,
      AppRoutes.categories,
      AppRoutes.categoryProducts,
      AppRoutes.orderSummary,
      AppRoutes.addDeliveryAddress,
      AppRoutes.paymentMethods,
      AppRoutes.addCard,
      AppRoutes.paymentSuccessful,
      AppRoutes.trackOrder,
      AppRoutes.settings,
      AppRoutes.address,
      AppRoutes.addNewAddress,
    ];
    const adminRoutes = [
      AppRoutes.adminShell,
      AppRoutes.adminCategoryProducts,
      AppRoutes.adminMenuForm,
      AppRoutes.adminOrderSummary,
      AppRoutes.adminDeals,
      AppRoutes.adminDealForm,
      AppRoutes.adminFeedbacks,
      AppRoutes.adminNotifications,
      AppRoutes.adminEditProfile,
      AppRoutes.adminSettings,
    ];

    testWidgets('admins never reach user-only screens', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _pump(tester, AppRoutes.adminShell);
      for (final route in userRoutes) {
        Get.toNamed(route);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.adminShell, reason: route);
        expect(find.byType(HomeView), findsNothing, reason: route);
        Get.back();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('users never reach admin screens', (tester) async {
      useScreen(tester, figmaFrame);
      final auth = registerFakeAuth();
      await auth.loadRole(FakeAuthService.user.uid);
      await _pump(tester, AppRoutes.home);
      for (final route in adminRoutes) {
        Get.toNamed(route);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.home, reason: route);
        expect(find.byType(AdminShellView), findsNothing, reason: route);
        Get.back();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('both roles can open Edit Profile and Password Manager', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _pump(tester, AppRoutes.editProfile);
      expect(find.byType(EditProfileView), findsOneWidget);
      Get.toNamed(AppRoutes.passwordManager);
      await tester.pumpAndSettle();
      expect(find.byType(PasswordManagerView), findsOneWidget);
    });
  });

  group('No overflow', () {
    for (final (name, size) in [
      ('375 x 812', figmaFrame),
      ('360 x 640', smallPhone),
    ]) {
      testWidgets('admin Edit Profile at $name', (tester) async {
        useScreen(tester, size);
        await _admin();
        await _pump(tester, AppRoutes.editProfile);
        expect(find.byType(EditProfileView), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
