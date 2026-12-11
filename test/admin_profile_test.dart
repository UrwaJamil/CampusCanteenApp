import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/admin_profile_controller.dart';
import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/admin_notification.dart';
import 'package:smart_canteen/models/review_model.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/services/launcher_service.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_constants.dart';
import 'package:smart_canteen/utils/app_icons.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/utils/formatters.dart';
import 'package:smart_canteen/views/admin_dashboard/admin_dashboard_view.dart';
import 'package:smart_canteen/views/admin_edit_profile/admin_edit_profile_view.dart';
import 'package:smart_canteen/views/admin_profile/admin_profile_view.dart';
import 'package:smart_canteen/views/admin_reviews/admin_reviews_view.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/custom_bottom_nav_bar.dart';
import 'package:smart_canteen/widgets/user_avatar.dart';

import 'helpers/fakes.dart';

/// 1 x 1 transparent PNG.
const _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

/// Signed-in admin whose own doc has the Figma "Supplier profile" values.
Future<void> _admin({bool filled = true}) async {
  final auth = registerFakeAuth();
  auth.profile = auth.profile.copyWith(role: UserModel.roleAdmin);
  await auth.loadRole(FakeAuthService.user.uid);
  fakes.profile.current = fakes.profile.current.copyWith(
    role: UserModel.roleAdmin,
    businessName: filled ? 'Zara Store' : '',
    email: filled ? 'albertflores@mail.com' : '',
    address: filled ? SeedData.address : '',
  );
}

Future<void> _pump(WidgetTester tester, String route) async {
  await tester.pumpWidget(SmartCanteenApp(initialRoute: route));
  await tester.pumpAndSettle();
}

Future<void> _openProfileTab(WidgetTester tester) async {
  await _pump(tester, AppRoutes.adminShell);
  await tester.tap(
    find.descendant(
      of: find.byType(CustomBottomNavBar),
      matching: find.text(AppStrings.profile),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(AdminProfileView), findsOneWidget);
}

Future<void> _openEditProfile(WidgetTester tester) async {
  await _openProfileTab(tester);
  await tester.tap(find.byKey(const ValueKey('admin-profile-edit')));
  await tester.pumpAndSettle();
  expect(find.byType(AdminEditProfileView), findsOneWidget);
}

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

ReviewModel _review(String id, double rating, DateTime at) => ReviewModel(
  id: id,
  userId: 'u-$id',
  userName: 'Bessie Cooper',
  title: 'Trendy Threads',
  rating: rating,
  text: SeedData.trendyText,
  createdAt: at,
);

Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Rect _fieldRect(WidgetTester tester, String key) =>
    tester.getRect(_in(find.byKey(ValueKey(key)), find.byType(TextField)));

void main() {
  tearDown(Get.reset);

  group('Rating (ReviewModel.rating is a double)', () {
    test('average of every review, one decimal', () {
      final at = DateTime(2024, 1, 24);
      expect(ReviewModel.average(const []), 0);
      expect(Formatters.rating(ReviewModel.average(const [])), '0.0');
      final three = [
        _review('a', 4.5, at),
        _review('b', 4.5, at),
        _review('c', 4.5, at),
      ];
      expect(Formatters.rating(ReviewModel.average(three)), '4.5');
      expect(
        ReviewModel.average([_review('a', 5, at), _review('b', 4, at)]),
        4.5,
      );
      // The seeded reviews: 5, 4 x 4, 5, 3 x 4.5 → 39.5 / 9 = 4.39 → "4.4".
      expect(
        Formatters.rating(ReviewModel.average(SeedData.reviews(at))),
        '4.4',
      );
    });

    test('old int ratings still read; halves kept; clamped 1-5', () {
      ReviewModel read(Object? rating) =>
          ReviewModel.fromMap({'rating': rating}, id: 'r');
      expect(read(4).rating, 4.0);
      expect(read(4.5).rating, 4.5);
      expect(read(9).rating, 5.0);
      expect(read(0).rating, 1.0);
      expect(read(null).rating, 5.0);
      final map = _review('a', 4.5, DateTime(2024)).toMap();
      expect(map['rating'], 4.5);
      expect(ReviewModel.fromMap(map, id: 'a').rating, 4.5);
    });

    test('formatters + notification text', () {
      expect(Formatters.monthDayYear(DateTime(2024, 1, 24)), 'Jan 24, 2024');
      expect(Formatters.monthDayYear(DateTime(2020, 12, 5)), 'Dec 5, 2020');
      expect(Formatters.ratingShort(5), '5');
      expect(Formatters.ratingShort(4.5), '4.5');
      final items = AdminNotification.build(const [], [
        _review('a', 4.5, DateTime(2024)),
      ], DateTime(2024, 2));
      expect(items.single.action, 'left a 4.5 star review');
    });

    test('Google Maps directions URL to the canteen', () {
      expect(
        LauncherService.directionsUri(AppConstants.canteenLocation).toString(),
        'https://www.google.com/maps/dir/?api=1&destination=28.3808,70.3745',
      );
    });
  });

  group('Admin Profile tab (Figma "Supplier profile")', () {
    testWidgets('Figma positions, styles, default store photo', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _openProfileTab(tester);

      // App bar: back 40 at left 16 (Figma top 46, assumed), centred title,
      // pencil 22 at 16 from the right.
      final back = tester.getRect(
        _in(find.byType(AdminProfileView), find.byType(BackSquareButton)),
      );
      expect(back, const Rect.fromLTWH(16, 46, 40, 40));
      final title = _in(
        find.byType(AdminProfileView),
        find.text(AppStrings.profile),
      );
      expect(tester.getCenter(title).dx, 375 / 2);
      expect(tester.widget<Text>(title).style, AppTextStyles.sectionTitle);
      final pencil = tester.getRect(
        _in(
          find.byKey(const ValueKey('admin-profile-edit')),
          find.byType(AppIcon),
        ),
      );
      expect(pencil.size, const Size(22, 22));
      expect(pencil.right, 375 - 16);

      // Store photo 96 at (20, 96), #F5B800 2px ring, zaraStore.png.
      final photo = find.byKey(const ValueKey('admin-profile-photo'));
      expect(tester.getRect(photo), const Rect.fromLTWH(20, 96, 96, 96));
      final avatar = tester.widget<UserAvatar>(photo);
      expect(avatar.ringColor, AppColors.accent);
      expect(avatar.ringWidth, 2);
      expect(avatar.fallbackAsset, AppAssets.zaraStore);
      expect(
        _in(photo, find.byKey(const ValueKey('avatar-fallback-asset'))),
        findsOneWidget,
      );

      // Name at left 126 (#0052CC), rating "4.4" + star 12 at right 16.
      final name = find.byKey(const ValueKey('admin-profile-name'));
      expect(tester.getTopLeft(name).dx, 126);
      expect(tester.widget<Text>(name).data, 'Zara Store');
      expect(tester.widget<Text>(name).style!.color, AppColors.businessBlue);
      final rating = find.byKey(const ValueKey('admin-profile-rating'));
      expect(tester.widget<Text>(rating).data, '4.4');
      final star = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is AppIcon &&
              w.asset == AppAssets.iconYellowStar &&
              w.size == 12,
        ),
      );
      expect(star.right, 375 - 16);
      expect(star.left - tester.getRect(rating).right, 4);

      // Email / phone (Lato 11), address (Lato 10 grey, 181 wide, 2 lines).
      expect(find.text('albertflores@mail.com'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('albertflores@mail.com')).style,
        AppTextStyles.apContact,
      );
      expect(find.text(FakeAuthService.user.phone), findsOneWidget);
      final address = find.byKey(const ValueKey('admin-profile-address'));
      expect(tester.widget<Text>(address).style, AppTextStyles.apAddress);
      expect(tester.widget<Text>(address).maxLines, 2);
      expect(tester.getSize(address).width, 181);
      final directions = tester.getRect(
        find.byKey(const ValueKey('admin-profile-directions')),
      );
      expect(directions.size, const Size(22 + 7, 22));
      expect(directions.right, 375 - 16); // icon at right 23 (+ 7 padding)

      // Reviews 40 below the header (photo bottom 192), blocks 158 high,
      // 24 apart, newest first.
      final list = find.byKey(const ValueKey('admin-profile-reviews'));
      expect(tester.getTopLeft(list).dy, 192 + 40);
      final first = find.byKey(const ValueKey('profile-review-seed_review_6'));
      final second = find.byKey(
        const ValueKey('profile-review-seed_review_bessie_1'),
      );
      expect(tester.getRect(first).top, 232);
      expect(tester.getRect(first).left, 16);
      expect(tester.getSize(first).height, 158);
      expect(tester.getRect(second).top - tester.getRect(first).bottom, 24);
      final quote = tester.widget<Icon>(_in(second, find.byType(Icon)));
      expect(quote.icon, AppIcons.quote);
      expect(quote.size, 26);
      final text = tester.widget<Text>(
        _in(second, find.text(AppStrings.quoted(SeedData.trendyText))),
      );
      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(text.style, AppTextStyles.apReviewText);
      expect(_in(second, find.text('Bessie Cooper')), findsOneWidget);
      expect(_in(second, find.text('4.5')), findsOneWidget);
      expect(_in(second, find.text('Order Jan 24, 2024')), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Bottom nav: Profile active in #F5B800.
      final nav = tester.widget<CustomBottomNavBar>(
        find.byType(CustomBottomNavBar),
      );
      expect(nav.items.last.activeColor, AppColors.accent);
      expect(nav.items.first.activeColor, AppColors.primary);
      expect(nav.currentIndex, 3);
    });

    testWidgets('a review → Reviews; directions → Google Maps; back → '
        'Dashboard', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      seedFakes();
      await _openProfileTab(tester);
      await tester.tap(
        find.byKey(const ValueKey('profile-review-seed_review_6')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdminReviewsView), findsOneWidget);
      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('admin-profile-directions')));
      await tester.pump();
      expect(fakes.launcher.directions, [AppConstants.canteenLocation]);

      fakes.launcher.succeed = false;
      await tester.tap(find.byKey(const ValueKey('admin-profile-directions')));
      await tester.pump();
      expect(find.text(AppStrings.directionsFailed), findsOneWidget);
      await _flushSnackbar(tester);

      await tester.tap(
        _in(find.byType(AdminProfileView), find.byType(BackSquareButton)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdminDashboardView), findsOneWidget);
    });

    testWidgets('no reviews → "No reviews yet", rating 0.0; live updates', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openProfileTab(tester);
      expect(find.text(AppStrings.noReviewsYet), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(AppStrings.noReviewsYet)).style,
        AppTextStyles.emptyState,
      );
      expect(Get.find<AdminProfileController>().ratingText, '0.0');

      fakes.reviews.seed(_review('r1', 4.5, DateTime(2024, 1, 24)));
      fakes.reviews.seed(_review('r2', 3.5, DateTime(2024, 1, 25)));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.noReviewsYet), findsNothing);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('admin-profile-rating')))
            .data,
        '4.0',
      );
    });

    testWidgets('a saved photo replaces zaraStore.png', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.profile.current = fakes.profile.current.copyWith(
        photoBase64: _tinyPngBase64,
      );
      await _openProfileTab(tester);
      expect(
        _in(
          find.byKey(const ValueKey('admin-profile-photo')),
          find.byKey(const ValueKey('avatar-fallback-asset')),
        ),
        findsNothing,
      );
    });
  });

  group('Admin Edit Profile', () {
    testWidgets('Figma positions; prefilled; phone read-only', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openEditProfile(tester);

      final view = find.byType(AdminEditProfileView);
      expect(tester.getRect(_in(view, find.byType(BackSquareButton))).left, 16);
      expect(
        tester.getCenter(_in(view, find.text(AppStrings.editProfile))).dx,
        375 / 2,
      );

      // Photo 94, centred, top 126, #F5B800 ring; badge 22 bottom-right.
      final photo = tester.getRect(find.byKey(const ValueKey('aep-photo')));
      expect(photo.top, 126);
      expect(photo.size, const Size(94, 94));
      expect(photo.center.dx, 375 / 2);
      final badge = tester.getRect(
        find.byKey(const ValueKey('aep-camera-badge')),
      );
      expect(badge.size, const Size(22, 22));
      expect(badge.bottomRight, photo.bottomRight);
      final camera = tester.widget<Icon>(
        _in(find.byKey(const ValueKey('aep-camera-badge')), find.byType(Icon)),
      );
      expect(camera.size, 13);
      expect(camera.color, AppColors.cameraBadgeIcon);

      // Labels / fields (Figma tops), sides 39.
      for (final (key, label, labelTop, fieldTop, height) in [
        ('aep-business-name', AppStrings.businessNameLabel, 261.0, 274.0, 48.0),
        ('aep-email', AppStrings.emailLabel, 350.0, 363.0, 48.0),
        ('aep-phone', AppStrings.phoneLabel, 439.0, 452.0, 48.0),
        ('aep-address', AppStrings.addressLabel, 528.0, 541.0, 82.0),
      ]) {
        final field = _fieldRect(tester, key);
        expect(field.top, fieldTop, reason: key);
        expect(field.height, height, reason: key);
        expect(field.left, 39, reason: key);
        expect(field.right, 375 - 39, reason: key);
        final labelText = _in(find.byKey(ValueKey(key)), find.text(label));
        expect(tester.getTopLeft(labelText).dy, labelTop, reason: key);
        expect(tester.getTopLeft(labelText).dx, 39 + 8, reason: key);
        expect(tester.widget<Text>(labelText).style, AppTextStyles.aepLabel);
      }

      // Update: sides 37, 46 high, top 656, #0052CC.
      final update = tester.getRect(find.byKey(const ValueKey('aep-update')));
      expect(update, const Rect.fromLTRB(37, 656, 375 - 37, 656 + 46));
      expect(find.text(AppStrings.update), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(AppStrings.update)).style,
        AppTextStyles.aepButton,
      );

      // Prefilled from the admin's doc.
      expect(find.text('Zara Store'), findsOneWidget);
      expect(find.text('albertflores@mail.com'), findsOneWidget);
      expect(find.text(SeedData.address), findsOneWidget);

      // Phone: the login ID, read-only + helper.
      final phone = tester.widget<TextField>(
        _in(find.byKey(const ValueKey('aep-phone')), find.byType(TextField)),
      );
      expect(phone.enabled, isFalse);
      expect(phone.controller!.text, FakeAuthService.user.phone);
      expect(find.text(AppStrings.phoneCantChange), findsOneWidget);
      await tester.enterText(
        _in(find.byKey(const ValueKey('aep-phone')), find.byType(TextField)),
        '+920000000000',
      );
      expect(phone.controller!.text, FakeAuthService.user.phone);
      expect(tester.takeException(), isNull);
    });

    testWidgets('validation: Business Name required, email format', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin(filled: false);
      await _openEditProfile(tester);
      await tester.enterText(
        _in(find.byKey(const ValueKey('aep-email')), find.byType(TextField)),
        'not-an-email',
      );
      await tester.tap(find.byKey(const ValueKey('aep-update')));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.businessNameLabel)),
        findsOneWidget,
      );
      expect(find.text(AppStrings.invalidEmail), findsOneWidget);
      expect(fakes.profile.adminProfileWrites, isEmpty);
      expect(find.byType(AdminEditProfileView), findsOneWidget);
    });

    testWidgets('Update: photo + fields saved, closes WITHOUT waiting for the '
        'server, "Profile updated"; Profile + drawer update live', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.profile.adminGate = Completer<void>(); // never acknowledged
      fakes.photos.next = base64Decode(_tinyPngBase64);
      await _openEditProfile(tester);

      await tester.tap(find.byKey(const ValueKey('aep-photo')));
      await tester.pumpAndSettle();
      expect(fakes.photos.lastMaxWidth, AppConstants.photoMaxSize);
      expect(fakes.photos.lastQuality, AppConstants.photoQuality);
      expect(fakes.profile.adminProfileWrites, isEmpty); // saved on Update

      Future<void> type(String key, String text) => tester.enterText(
        _in(find.byKey(ValueKey(key)), find.byType(TextField)),
        text,
      );
      await type('aep-business-name', '  Zara Outlet ');
      await type('aep-email', 'zara@example.com');
      await type('aep-address', 'Shop 4\nMain Bazaar');
      await tester.tap(find.byKey(const ValueKey('aep-update')));
      await tester.pumpAndSettle();

      expect(find.byType(AdminEditProfileView), findsNothing);
      expect(find.text(AppStrings.profileUpdated), findsOneWidget);
      expect(fakes.profile.adminProfileWrites.single, {
        'businessName': 'Zara Outlet',
        'email': 'zara@example.com',
        'address': 'Shop 4\nMain Bazaar',
        'photoBase64': base64Encode(base64Decode(_tinyPngBase64)),
      });
      expect(fakes.profile.current.phone, FakeAuthService.user.phone);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('admin-profile-name')))
            .data,
        'Zara Outlet',
      );
      await _flushSnackbar(tester);
    });

    testWidgets('a photo over 500 KB is refused', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.photos.next = Uint8List(600 * 1024);
      await _openEditProfile(tester);
      await tester.tap(find.byKey(const ValueKey('aep-photo')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.photoTooLarge), findsOneWidget);
      await _flushSnackbar(tester);
      expect(
        find.byKey(const ValueKey('avatar-fallback-asset')),
        findsOneWidget,
      );
    });

    testWidgets('a rejected write still shows the error', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openEditProfile(tester);
      fakes.profile.failWith = const AuthFailure(AppStrings.permissionDenied);
      await tester.tap(find.byKey(const ValueKey('aep-update')));
      await tester.pumpAndSettle();
      expect(find.byType(AdminEditProfileView), findsNothing);
      // GetX queues snackbars: the error follows "Profile updated".
      await _flushSnackbar(tester);
      expect(find.text(AppStrings.permissionDenied), findsOneWidget);
      await _flushSnackbar(tester);
    });
  });

  group('No overflow', () {
    for (final (name, size) in [
      ('375 x 812', figmaFrame),
      ('360 x 640', smallPhone),
    ]) {
      testWidgets('Profile tab + Edit Profile (keyboard open) at $name', (
        tester,
      ) async {
        useScreen(tester, size);
        await _admin();
        seedFakes();
        await _openEditProfile(tester);
        // Keyboard: 300 px of view insets.
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const ValueKey('aep-update')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('aep-update')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await _flushSnackbar(tester);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.byType(AdminProfileView), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Seed v2 (fake Firestore)', () {
    test('Bessie Cooper reviews: 4.5, "Trendy Threads", Jan 24, 2024', () {
      final bessie = SeedData.reviews(DateTime(2026))
          .where((r) => r.userId == 'seed_user_bessie')
          .toList();
      expect(bessie, hasLength(3));
      for (final r in bessie) {
        expect(r.id, startsWith('seed_review_bessie_'));
        expect(r.userName, 'Bessie Cooper');
        expect(r.rating, 4.5);
        expect(r.title, 'Trendy Threads');
        expect(r.text, SeedData.trendyText);
        expect(Formatters.monthDayYear(r.createdAt!), 'Jan 24, 2024');
      }
      expect(AppConstants.seedVersion, 2);
    });

    testWidgets('the Dashboard seed fills the signed-in admin\'s EMPTY '
        'fields; the Profile tab shows them', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin(filled: false);
      fakes.seed.upToDate = false;
      await _openProfileTab(tester);
      expect(fakes.seed.seedCalls, 1);
      final me = fakes.profile.current;
      expect(me.businessName, 'Zara Store');
      expect(me.email, 'albertflores@mail.com');
      expect(me.address, SeedData.address);
      expect(me.phone, FakeAuthService.user.phone);
      expect(find.text('Zara Store'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('profile-review-seed_review_bessie_1')),
        findsOneWidget,
      );
    });

    test('admin defaults fill only the EMPTY fields', () {
      expect(SeedData.adminFieldsToFill(null), SeedData.adminProfileDefaults);
      expect(
        SeedData.adminFieldsToFill({
          'businessName': 'My Shop',
          'email': ' ',
          'phone': '+923001234567',
        }),
        {'email': 'albertflores@mail.com', 'address': SeedData.address},
      );
      expect(
        SeedData.adminFieldsToFill({
          'businessName': 'a',
          'email': 'b@c.d',
          'address': 'x',
        }),
        isEmpty,
      );
    });
  });
}
