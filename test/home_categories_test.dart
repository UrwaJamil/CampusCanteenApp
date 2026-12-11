import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/home_controller.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/views/categories/categories_view.dart';
import 'package:smart_canteen/views/home/home_view.dart';
import 'package:smart_canteen/views/sign_in/sign_in_view.dart';
import 'package:smart_canteen/widgets/category_card.dart';
import 'package:smart_canteen/widgets/category_item.dart';
import 'package:smart_canteen/widgets/product_card.dart';
import 'package:smart_canteen/widgets/search_field.dart';

import 'helpers/fakes.dart';

Future<void> _pump(WidgetTester tester, String route) async {
  await tester.pumpWidget(SmartCanteenApp(initialRoute: route));
  await tester.pumpAndSettle();
}

double _top(WidgetTester t, Finder f) => t.getTopLeft(f).dy;

Finder _imageIn(Finder parent) =>
    find.descendant(of: parent, matching: find.byType(Image));

void main() {
  tearDown(Get.reset);

  group('HomeController.greetingFor', () {
    test('time of day', () {
      expect(HomeController.greetingFor(8), AppStrings.goodMorning);
      expect(HomeController.greetingFor(13), AppStrings.goodAfternoon);
      expect(HomeController.greetingFor(19), AppStrings.goodEvening);
      expect(HomeController.greetingFor(2), AppStrings.goodEvening);
    });
  });

  testWidgets('Home matches Figma positions and shows the user header', (
    tester,
  ) async {
    useScreen(tester, figmaFrame);
    registerFakeAuth();
    await _pump(tester, AppRoutes.home);

    expect(find.byType(HomeView), findsOneWidget);

    // Header from Firestore (fake): name, city, greeting with first name.
    final name = tester.widget<Text>(find.text('Steve Harvey'));
    expect(name.style!.color, AppColors.accent);
    expect(find.text('Lahore'), findsOneWidget);
    expect(
      find.textContaining('Hey Steve, ', findRichText: true),
      findsOneWidget,
    );

    // Figma tops.
    expect(_top(tester, find.text(AppStrings.categories)), 173);
    final firstItem = find.byType(CategoryItem).first;
    expect(_top(tester, _imageIn(firstItem)), 214);
    expect(tester.getSize(_imageIn(firstItem)), const Size(58, 58));
    expect(tester.getTopLeft(firstItem).dx, 11);
    expect(_top(tester, find.text(AppStrings.pizza).first), 276);
    expect(_top(tester, find.text(AppStrings.mostPopular)), 335);
    expect(tester.getTopLeft(find.text(AppStrings.mostPopular)).dx, 26);

    // Product grid: 2 columns, left 18, gap 11.
    final cards = find.byType(ProductCard);
    final c0 = tester.getRect(cards.at(0));
    final c1 = tester.getRect(cards.at(1));
    expect(c0.left, 18);
    expect(c1.left - c0.right, 11);
    expect(c0.width, c1.width);
    final nameStyle = tester
        .widget<Text>(find.text(AppStrings.periPeriPizzaSmall).first)
        .style!;
    expect(nameStyle.fontFamily, AppTextStyles.productFontFamily);
    expect(find.text(AppStrings.price(500)), findsWidgets);

    // Product cards: bigpizza.png in the 138-high box (contain, radius 8).
    // Category items keep the small pizza.png.
    final productImage = _imageIn(cards.at(0)).first;
    final productImageWidget = tester.widget<Image>(productImage);
    expect(productImageWidget.image, const AssetImage(AppAssets.bigPizza));
    expect(productImageWidget.fit, BoxFit.contain);
    expect(tester.getSize(productImage).height, 138);
    expect(
      tester.widget<Image>(_imageIn(firstItem)).image,
      const AssetImage(AppAssets.pizza),
    );
  });

  testWidgets('Figma PNG icons: assets, sizes and tints', (tester) async {
    useScreen(tester, figmaFrame);
    registerFakeAuth();
    await _pump(tester, AppRoutes.home);

    AppIcon icon(String asset) => tester.widget<AppIcon>(
      find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset).first,
    );
    Size sizeOf(String asset) => tester.getSize(
      find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset).first,
    );

    // Bell: 24, no tint.
    expect(icon(AppAssets.iconNotification).color, isNull);
    expect(sizeOf(AppAssets.iconNotification), const Size(24, 24));

    // Plus inside the 28px add button: 14, no tint.
    expect(icon(AppAssets.iconPlus).color, isNull);
    expect(sizeOf(AppAssets.iconPlus), const Size(14, 14));

    // Bottom nav: 24, active Home yellow, others grey.
    expect(sizeOf(AppAssets.iconHome), const Size(24, 24));
    expect(icon(AppAssets.iconHome).color, AppColors.navActiveHome);
    expect(icon(AppAssets.iconCart).color, AppColors.navInactive);
    expect(icon(AppAssets.iconProfile).color, AppColors.navInactive);

    await tester.tap(find.text(AppStrings.navCart));
    await tester.pumpAndSettle();
    expect(icon(AppAssets.iconHome).color, AppColors.navInactive);
    expect(icon(AppAssets.iconCart).color, AppColors.navActiveCart);

    // Search: 20, no tint, 10px from the field's left edge.
    await tester.tap(find.text(AppStrings.navHome));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.seeAll));
    await tester.pumpAndSettle();
    expect(icon(AppAssets.iconSearch).color, isNull);
    expect(sizeOf(AppAssets.iconSearch), const Size(20, 20));
    final searchIconLeft = tester
        .getTopLeft(
          find.byWidgetPredicate(
            (w) => w is AppIcon && w.asset == AppAssets.iconSearch,
          ),
        )
        .dx;
    expect(searchIconLeft - tester.getTopLeft(find.byType(SearchField)).dx, 10);
  });

  testWidgets('"See All" opens Categories and back returns Home', (
    tester,
  ) async {
    useScreen(tester, figmaFrame);
    registerFakeAuth();
    await _pump(tester, AppRoutes.home);

    await tester.tap(find.text(AppStrings.seeAll));
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('Profile → Settings → Log Out signs out to Sign In', (
    tester,
  ) async {
    useScreen(tester, figmaFrame);
    final auth = registerFakeAuth();
    await _pump(tester, AppRoutes.home);

    await tester.tap(find.text(AppStrings.navProfile));
    await tester.pumpAndSettle();
    // Gear → Settings screen → "Log Out" row → confirm dialog.
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is AppIcon && w.asset == AppAssets.iconSetting,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.logOut));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(AppStrings.logOut),
      ),
    );
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(find.byType(SignInView), findsOneWidget);
  });

  testWidgets('Categories matches Figma positions', (tester) async {
    useScreen(tester, figmaFrame);
    registerFakeAuth();
    await _pump(tester, AppRoutes.categories);

    final search = find.byType(SearchField);
    expect(_top(tester, search), 112);
    expect(tester.getSize(search), const Size(339, 40));

    final cards = find.byType(CategoryCard);
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    final third = tester.getRect(cards.at(2));
    expect(first.topLeft, const Offset(18, 169));
    expect(first.size, const Size(157, 114));
    expect(second.left - first.right, 25);
    expect(third.top - first.bottom, 16);
    expect(_top(tester, _imageIn(cards.at(0))), 185);
    expect(
      tester.widget<Image>(_imageIn(cards.at(0))).image,
      const AssetImage(AppAssets.pizza),
    );
    expect(
      _top(
        tester,
        find.descendant(of: cards.at(0), matching: find.byType(Text)),
      ),
      247,
    );
  });

  testWidgets('Categories live search is case-insensitive', (tester) async {
    useScreen(tester, figmaFrame);
    registerFakeAuth();
    await _pump(tester, AppRoutes.categories);
    // The 7 seeded Firestore categories (no more Figma repeats).
    expect(find.byType(CategoryCard), findsNWidgets(7));

    await tester.enterText(find.byType(TextField), 'PIZ');
    await tester.pumpAndSettle();
    expect(find.byType(CategoryCard), findsNWidgets(1));

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.byType(CategoryCard), findsNothing);
    expect(find.text(AppStrings.noCategoryFound), findsOneWidget);
  });

  group('No overflow', () {
    for (final size in [figmaFrame, smallPhone]) {
      for (final route in [
        AppRoutes.signIn,
        AppRoutes.signUp,
        AppRoutes.home,
        AppRoutes.categories,
      ]) {
        testWidgets('$route at ${size.width.toInt()}x${size.height.toInt()}', (
          tester,
        ) async {
          useScreen(tester, size);
          registerFakeAuth();
          await _pump(tester, route);
          expect(tester.takeException(), isNull);

          // Scroll to the end of the main scrollable, if any.
          final scrollables = find.byType(Scrollable);
          if (scrollables.evaluate().isNotEmpty) {
            await tester.drag(scrollables.first, const Offset(0, -2000));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
