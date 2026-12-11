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
import 'package:smart_canteen/views/cart/cart_view.dart';
import 'package:smart_canteen/views/categories/categories_view.dart';
import 'package:smart_canteen/views/category_products/add_to_cart_sheet.dart';
import 'package:smart_canteen/views/category_products/category_products_view.dart';
import 'package:smart_canteen/views/home/home_content.dart';
import 'package:smart_canteen/views/order_summary/order_summary_view.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/back_square_button.dart';
import 'package:smart_canteen/widgets/cart_item_card.dart';
import 'package:smart_canteen/widgets/category_card.dart';
import 'package:smart_canteen/widgets/category_item.dart';
import 'package:smart_canteen/widgets/custom_bottom_nav_bar.dart';
import 'package:smart_canteen/widgets/custom_button.dart';
import 'package:smart_canteen/widgets/product_card.dart';
import 'package:smart_canteen/widgets/quantity_button.dart';
import 'package:smart_canteen/widgets/search_field.dart';

import 'helpers/fakes.dart';

Future<void> _pumpHome(WidgetTester tester) async {
  await tester.pumpWidget(const SmartCanteenApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
}

/// Home → tap the first category (Pizza) → Category Products.
Future<void> _openPizza(WidgetTester tester) async {
  await _pumpHome(tester);
  await tester.tap(find.byType(CategoryItem).first);
  await tester.pumpAndSettle();
}

Future<void> _openCart(WidgetTester tester) async {
  await _pumpHome(tester);
  await tester.tap(find.text(AppStrings.navCart));
  await tester.pumpAndSettle();
}

/// Lets a Get.snackbar show and hide so no timer is left pending.
Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Finder _qtyButton(Finder parent, String icon) => _in(
  parent,
  find.byWidgetPredicate((w) => w is QuantityButton && w.icon == icon),
);

Rect _rect(WidgetTester t, Finder f) => t.getRect(f);

void main() {
  tearDown(Get.reset);

  group('Category Products', () {
    testWidgets('opens from Home and Categories with the category name', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPizza(tester);
      expect(find.byType(CategoryProductsView), findsOneWidget);
      expect(find.text(AppStrings.pizza), findsOneWidget); // title

      await tester.tap(find.byType(BackSquareButton));
      await tester.pumpAndSettle();
      expect(find.byType(HomeContent), findsOneWidget);

      await tester.tap(find.text(AppStrings.seeAll));
      await tester.pumpAndSettle();
      expect(find.byType(CategoriesView), findsOneWidget);
      await tester.tap(find.byType(CategoryCard).at(1)); // Burger
      await tester.pumpAndSettle();
      expect(find.byType(CategoryProductsView), findsOneWidget);
      expect(find.text(AppStrings.zingerBurger), findsNWidgets(4));
    });

    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPizza(tester);

      // Top bar: 36 x 36 back button, title Poppins 500 16 centred.
      final back = _rect(tester, find.byType(BackSquareButton));
      expect(back.size, const Size(36, 36));
      expect(back.topLeft, const Offset(18, 56));
      final title = tester.widget<Text>(find.text(AppStrings.pizza));
      expect(title.style, AppTextStyles.sectionTitle);
      expect(tester.getCenter(find.text(AppStrings.pizza)).dx, 375 / 2);

      // Search: identical to Categories.
      expect(
        _rect(tester, find.byType(SearchField)),
        const Rect.fromLTWH(18, 112, 339, 40),
      );

      // Grid: 4 x Peri Peri Pizza Small, first row top 161.
      final cards = find.byType(ProductCard);
      expect(cards, findsNWidgets(4));
      final c0 = _rect(tester, cards.at(0));
      final c1 = _rect(tester, cards.at(1));
      final c2 = _rect(tester, cards.at(2));
      expect(c0.topLeft, const Offset(18, 161));
      expect(c0.size, const Size(165, 230));
      expect(c1.left - c0.right, 9);
      expect(c2.top - c0.bottom, 30);
      final image = _in(cards.at(0), find.byType(Image)).first;
      expect(tester.getSize(image), const Size(149, 138));
      expect(
        tester.widget<Image>(image).image,
        const AssetImage(AppAssets.bigPizza),
      );
      expect(find.text(AppStrings.periPeriPizzaSmall), findsNWidgets(4));

      // No bottom nav; sheet hidden below the screen.
      expect(find.text(AppStrings.navHome), findsNothing);
      expect(tester.getTopLeft(find.byType(AddToCartSheet)).dy, 812);
    });

    testWidgets('bottom sheet: Figma positions, quantity, add to cart', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPizza(tester);
      final cart = Get.find<CartController>();
      final before = cart.items.length;

      // Tap the first card's + button.
      await tester.tap(
        _in(
          find.byType(ProductCard).at(0),
          find.byWidgetPredicate(
            (w) => w is AppIcon && w.asset == AppAssets.iconPlus,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sheet = find.byType(AddToCartSheet);
      final s = _rect(tester, sheet);
      expect(s, const Rect.fromLTWH(0, 812 - 185, 375, 185));

      final total = find.text(AppStrings.price(500));
      expect(_in(sheet, total), findsOneWidget);
      expect(tester.getTopLeft(_in(sheet, total)).dx, 24);
      // Figma: price box left 24, top 655 (panel 627 + 28), 34 high;
      // Sen 400 28 / line height 1.0 centred in it.
      expect(s.top, 627);
      final totalBox = find.ancestor(
        of: _in(sheet, total),
        matching: find.byType(FittedBox),
      );
      final totalBoxRect = _rect(tester, totalBox);
      expect(totalBoxRect.left, 24);
      expect(totalBoxRect.top, 655);
      expect(totalBoxRect.height, 34);
      final totalRect = _rect(tester, _in(sheet, total));
      expect(totalRect.height, 28);
      expect(totalRect.center.dy, 655 + 34 / 2);
      final totalStyle = tester.widget<Text>(_in(sheet, total)).style!;
      expect(totalStyle, AppTextStyles.sheetTotal);
      expect(totalStyle.fontFamily, 'Sen');
      expect(totalStyle.fontWeight, FontWeight.w400);
      expect(totalStyle.fontVariations, const [FontVariation('wght', 400)]);
      expect(totalStyle.fontSize, 28);
      expect(totalStyle.height, 1.0);
      expect(totalStyle.color, AppColors.sheetTotal);

      final pill = _in(
        sheet,
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints?.maxWidth == 125 &&
              w.constraints?.maxHeight == 48,
        ),
      ).first;
      final p = _rect(tester, pill);
      expect(p.size, const Size(125, 48));
      expect(p.top - s.top, 20);
      expect(375 - p.right, 20);

      final minus = _qtyButton(sheet, AppAssets.iconMinus);
      final plus = _qtyButton(sheet, AppAssets.iconPlus);
      expect(tester.getSize(minus), const Size(24, 24));
      expect(tester.getSize(plus), const Size(24, 24));
      expect(
        tester.getSize(_in(plus, find.byType(AppIcon))),
        const Size(14, 14),
      );

      final button = _in(sheet, find.byType(CustomButton));
      final b = _rect(tester, button);
      expect(b, Rect.fromLTWH(24, s.top + 92, 327, 62));
      final buttonText = tester.widget<Text>(
        _in(button, find.text(AppStrings.addToCart)),
      );
      expect(buttonText.style, AppTextStyles.addToCart);
      expect(buttonText.style!.fontFamily, 'Sen');
      expect(buttonText.style!.fontWeight, FontWeight.w700);
      expect(buttonText.style!.fontVariations, const [
        FontVariation('wght', 700),
      ]);
      expect(buttonText.style!.fontSize, 14);
      expect(buttonText.style!.letterSpacing, 0.5);
      expect(buttonText.style!.color, AppColors.white);

      // Quantity: + twice, - three times (stops at 1), + once → 2.
      await tester.tap(plus);
      await tester.tap(plus);
      await tester.pump();
      expect(_in(sheet, find.text('3')), findsOneWidget);
      expect(_in(sheet, find.text(AppStrings.price(1500))), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(minus);
      }
      await tester.pump();
      expect(_in(sheet, find.text('1')), findsOneWidget);
      await tester.tap(plus);
      await tester.pump();
      expect(_in(sheet, find.text(AppStrings.price(1000))), findsOneWidget);

      await tester.tap(button);
      await tester.pump();
      expect(find.text(AppStrings.addedToCart), findsOneWidget);
      await _flushSnackbar(tester);

      expect(cart.items.length, before + 1);
      expect(cart.items.last.quantity, 2);
      expect(cart.items.last.image, AppAssets.bigPizza);
      // Sheet closed.
      expect(tester.getTopLeft(sheet).dy, 812);
    });

    testWidgets('live search filters products', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPizza(tester);
      await tester.enterText(find.byType(TextField), 'PERI');
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(4));
      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNothing);
      expect(find.text(AppStrings.noProductFound), findsOneWidget);
    });
  });

  group('Cart', () {
    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openCart(tester);
      expect(find.byType(CartView), findsOneWidget);

      // Top bar.
      final back = find.descendant(
        of: find.byType(CartView),
        matching: find.byType(BackSquareButton),
      );
      expect(_rect(tester, back), const Rect.fromLTWH(18, 56, 36, 36));
      expect(
        tester
            .getCenter(_in(find.byType(CartView), find.text(AppStrings.cart)))
            .dx,
        375 / 2,
      );

      // Two seeded cards.
      final cards = find.byType(CartItemCard);
      expect(cards, findsNWidgets(2));
      final c0 = _rect(tester, cards.at(0));
      final c1 = _rect(tester, cards.at(1));
      expect(c0, const Rect.fromLTWH(18, 108, 339, 98));
      expect(c1.top - c0.bottom, 16);

      final image = _in(cards.at(0), find.byType(Image)).first;
      expect(
        _rect(tester, image),
        Rect.fromLTWH(c0.left + 9, c0.top + 9, 80, 80),
      );
      expect(tester.widget<Image>(image).fit, BoxFit.cover);

      final name = _in(cards.at(0), find.text(AppStrings.noodleEx));
      expect(tester.getTopLeft(name), Offset(c0.left + 108, c0.top + 14));
      expect(tester.widget<Text>(name).style, AppTextStyles.cartItemName);

      final bin = _in(
        cards.at(0),
        find.byWidgetPredicate(
          (w) => w is AppIcon && w.asset == AppAssets.iconBin,
        ),
      );
      final binRect = _rect(tester, bin);
      expect(binRect.size, const Size(20, 20));
      expect(binRect.top - c0.top, 10);
      expect(c0.right - binRect.right, 10);

      final price = _in(cards.at(0), find.text(AppStrings.price(500)));
      expect(tester.getTopLeft(price).dx, c0.left + 108);
      expect(c0.bottom - tester.getBottomLeft(price).dy, 18);
      expect(tester.widget<Text>(price).style, AppTextStyles.cartItemPrice);

      final minus = _qtyButton(cards.at(0), AppAssets.iconMinus);
      final plus = _qtyButton(cards.at(0), AppAssets.iconPlus);
      final qty = _in(cards.at(0), find.text('3'));
      expect(tester.getSize(minus), const Size(20, 20));
      expect(tester.getSize(plus), const Size(20, 20));
      expect(tester.getTopLeft(qty).dx - _rect(tester, minus).right, 14);
      expect(_rect(tester, plus).left - tester.getTopRight(qty).dx, 14);
      expect(c0.right - _rect(tester, plus).right, 12);
      expect(c0.bottom - _rect(tester, plus).bottom, 12);

      // "Add More Food" 30 below the last card, centred.
      final addMore = find.text(AppStrings.addMoreFood);
      expect(tester.getTopLeft(addMore).dy - c1.bottom, 30);
      expect(tester.getCenter(addMore).dx, 375 / 2);
      expect(tester.widget<Text>(addMore).style, AppTextStyles.addMoreFood);

      // Proceed to Order: 46 high, 14 above the bottom nav (70 + 34 inset).
      final proceed = find.widgetWithText(
        CustomButton,
        AppStrings.proceedToOrder,
      );
      expect(
        _rect(tester, proceed),
        const Rect.fromLTWH(18, 812 - 34 - 70 - 14 - 46, 339, 46),
      );

      // Bottom nav: Cart active teal, others grey.
      AppIcon navIcon(String asset) => tester.widget<AppIcon>(
        find.byWidgetPredicate((w) => w is AppIcon && w.asset == asset),
      );
      expect(navIcon(AppAssets.iconCart).color, AppColors.navActiveCart);
      expect(navIcon(AppAssets.iconHome).color, AppColors.navInactive);
      expect(navIcon(AppAssets.iconProfile).color, AppColors.navInactive);
      final cartLabel = tester.widget<Text>(
        _in(find.byType(CustomBottomNavBar), find.text(AppStrings.navCart)),
      );
      expect(cartLabel.style!.color, AppColors.primary);
    });

    testWidgets('quantity, delete, empty state, order, navigation', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openCart(tester);
      final cart = Get.find<CartController>();
      final first = find.byType(CartItemCard).first;

      await tester.tap(_qtyButton(first, AppAssets.iconPlus));
      await tester.pump();
      expect(_in(first, find.text('4')), findsOneWidget);
      expect(cart.totalPrice, 3500);

      for (var i = 0; i < 5; i++) {
        await tester.tap(_qtyButton(first, AppAssets.iconMinus));
      }
      await tester.pump();
      expect(_in(first, find.text('1')), findsOneWidget);

      await tester.tap(
        find.widgetWithText(CustomButton, AppStrings.proceedToOrder),
      );
      // Proceed to Order now opens Order Summary; back returns to the cart.
      await tester.pumpAndSettle();
      expect(find.byType(OrderSummaryView), findsOneWidget);
      await tester.tap(
        _in(find.byType(OrderSummaryView), find.byType(BackSquareButton)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CartView), findsOneWidget);

      // Delete both → empty state, no Proceed button.
      for (var i = 0; i < 2; i++) {
        await tester.tap(
          find
              .byWidgetPredicate(
                (w) => w is AppIcon && w.asset == AppAssets.iconBin,
              )
              .first,
        );
        await tester.pump();
      }
      expect(cart.isEmpty, isTrue);
      expect(find.text(AppStrings.cartEmpty), findsOneWidget);
      expect(find.text(AppStrings.proceedToOrder), findsNothing);

      // Add More Food → Home tab.
      await tester.tap(find.text(AppStrings.addMoreFood));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppIcon>(
              find.byWidgetPredicate(
                (w) => w is AppIcon && w.asset == AppAssets.iconHome,
              ),
            )
            .color,
        AppColors.navActiveHome,
      );
    });

    testWidgets('back button switches to the Home tab', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openCart(tester);
      await tester.tap(
        _in(find.byType(CartView), find.byType(BackSquareButton)),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppIcon>(
              find.byWidgetPredicate(
                (w) => w is AppIcon && w.asset == AppAssets.iconHome,
              ),
            )
            .color,
        AppColors.navActiveHome,
      );
    });

    testWidgets('cart survives navigation (permanent controller)', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _openPizza(tester);
      await tester.tap(
        _in(
          find.byType(ProductCard).at(0),
          find.byWidgetPredicate(
            (w) => w is AppIcon && w.asset == AppAssets.iconPlus,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.addToCart));
      await _flushSnackbar(tester);
      await tester.tap(find.byType(BackSquareButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.navCart));
      await tester.pumpAndSettle();
      expect(find.byType(CartItemCard), findsNWidgets(3));
      expect(find.text(AppStrings.periPeriPizzaSmall), findsOneWidget);
    });
  });

  group('No overflow', () {
    for (final size in [figmaFrame, smallPhone]) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('Category Products with sheet open at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openPizza(tester);
        await tester.tap(
          _in(
            find.byType(ProductCard).at(0),
            find.byWidgetPredicate(
              (w) => w is AppIcon && w.asset == AppAssets.iconPlus,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.drag(find.byType(GridView), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Last card ends above the sheet.
        final sheetTop = tester.getTopLeft(find.byType(AddToCartSheet)).dy;
        expect(
          tester.getRect(find.byType(ProductCard).last).bottom,
          lessThanOrEqualTo(sheetTop),
        );
      });

      testWidgets('Cart at $label', (tester) async {
        useScreen(tester, size);
        registerFakeAuth();
        await _openCart(tester);
        // Add a few more lines so the list must scroll.
        final cart = Get.find<CartController>();
        for (var i = 0; i < 3; i++) {
          cart.addItem(
            ProductModel(
              id: 'extra-$i',
              name: AppStrings.periPeriPizzaSmall,
              price: 500,
              imageAsset: AppAssets.bigPizza,
            ),
          );
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          _in(find.byType(CartView), find.byType(Scrollable)).first,
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(AppStrings.addMoreFood), findsOneWidget);
      });
    }
  });
}
