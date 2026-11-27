import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/app/routes/category_products_route.dart';
import 'package:smart_canteen/controllers/category_products_controller.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/product_model.dart';
import 'package:smart_canteen/services/catalog_service.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/views/categories/categories_view.dart';
import 'package:smart_canteen/views/category_products/add_to_cart_sheet.dart';
import 'package:smart_canteen/views/category_products/category_products_view.dart';
import 'package:smart_canteen/views/home/home_content.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/category_card.dart';
import 'package:smart_canteen/widgets/product_card.dart';

import 'helpers/fakes.dart';

Future<void> _pumpHome(WidgetTester tester) async {
  await tester.pumpWidget(const SmartCanteenApp(initialRoute: AppRoutes.home));
  await tester.pumpAndSettle();
}

/// The first "Most Popular" card on Home.
Finder _popularCard() => find
    .descendant(
      of: find.byType(HomeContent),
      matching: find.byType(ProductCard),
    )
    .first;

Finder _plusIn(Finder card) => find.descendant(
  of: card,
  matching: find.byWidgetPredicate(
    (w) => w is AppIcon && w.asset == AppAssets.iconPlus,
  ),
);

double _sheetTop(WidgetTester tester) =>
    tester.getTopLeft(find.byType(AddToCartSheet)).dy;

void main() {
  tearDown(Get.reset);

  group('CategoryProductsRoute arguments', () {
    test('plain String without a product, map with one', () {
      expect(CategoryProductsRoute.argumentsFor('Pizza'), 'Pizza');
      expect(
        CategoryProductsRoute.argumentsFor(
          'Pizza',
          selectedProductId: 'peri-peri-pizza-small-1',
        ),
        {'category': 'Pizza', 'selectedProductId': 'peri-peri-pizza-small-1'},
      );
    });

    test('parse: String, map, anything else', () {
      expect(CategoryProductsRoute.parse('Pizza'), (
        category: 'Pizza',
        selectedProductId: null,
      ));
      expect(
        CategoryProductsRoute.parse({
          'category': 'Burger',
          'selectedProductId': 'x',
        }),
        (category: 'Burger', selectedProductId: 'x'),
      );
      expect(CategoryProductsRoute.parse({'category': 'Rolls'}), (
        category: 'Rolls',
        selectedProductId: null,
      ));
      expect(CategoryProductsRoute.parse(null), (
        category: '',
        selectedProductId: null,
      ));
      expect(CategoryProductsRoute.parse(42), (
        category: '',
        selectedProductId: null,
      ));
    });

    test('popular products: category "Pizza" and ids found in Pizza', () {
      final catalog = CatalogService();
      final pizzaIds = catalog.productsFor(AppStrings.pizza).map((p) => p.id);
      for (final p in catalog.popularProducts()) {
        expect(p.category, AppStrings.pizza);
        expect(pizzaIds, contains(p.id));
      }
      expect(
        catalog
            .productsFor('burger')
            .every((p) => p.category == AppStrings.burger),
        isTrue,
      );
    });

    test('ProductModel category map round trip', () {
      const p = ProductModel(
        id: 'a',
        name: 'A',
        price: 1,
        image: 'i',
        category: 'Pizza',
      );
      expect(ProductModel.fromMap(p.toMap()).category, 'Pizza');
      expect(ProductModel.fromMap(const {}).category, '');
    });
  });

  group('Home "Most Popular" cards', () {
    testWidgets('tap a card → Pizza Category Products, sheet closed', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _pumpHome(tester);
      // Tap the card body (its image), not the "+".
      await tester.tap(
        find.descendant(of: _popularCard(), matching: find.byType(Image)).first,
      );
      await tester.pumpAndSettle();

      expect(find.byType(CategoryProductsView), findsOneWidget);
      final c = Get.find<CategoryProductsController>();
      expect(c.categoryName, AppStrings.pizza);
      expect(c.preselectedProductId, isNull);
      expect(c.isSheetOpen, isFalse);
      expect(find.text(AppStrings.pizza), findsOneWidget); // title
      expect(_sheetTop(tester), greaterThanOrEqualTo(812));
    });

    testWidgets('"+" → same screen with the sheet open on that product', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _pumpHome(tester);
      final second = find
          .descendant(
            of: find.byType(HomeContent),
            matching: find.byType(ProductCard),
          )
          .at(1);
      final product = tester.widget<ProductCard>(second).product;
      await tester.tap(_plusIn(second));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryProductsView), findsOneWidget);
      final c = Get.find<CategoryProductsController>();
      expect(c.categoryName, AppStrings.pizza);
      expect(c.preselectedProductId, product.id);
      expect(c.selectedProduct.value?.id, product.id);
      expect(c.quantity.value, 1);
      // Sheet already up: price + ADD TO CART visible.
      expect(_sheetTop(tester), 812 - 185);
      expect(
        find.descendant(
          of: find.byType(AddToCartSheet),
          matching: find.text(AppStrings.price(product.price)),
        ),
        findsOneWidget,
      );
      expect(find.text(AppStrings.addToCart), findsOneWidget);
    });

    testWidgets('card has an InkWell ripple with radius 8', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _pumpHome(tester);
      final ink = tester.widget<InkWell>(
        find.descendant(of: _popularCard(), matching: find.byType(InkWell)),
      );
      expect(ink.borderRadius, BorderRadius.circular(8));
      expect(ink.onTap, isNotNull);
      // Same size as before (Figma card).
      expect(tester.getSize(_popularCard()).height, 230);
    });

    testWidgets('Categories "Pizza" card still opens with a plain String', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      await _pumpHome(tester);
      await tester.tap(find.text(AppStrings.seeAll));
      await tester.pumpAndSettle();
      expect(find.byType(CategoriesView), findsOneWidget);
      await tester.tap(find.byType(CategoryCard).first); // Pizza
      await tester.pumpAndSettle();
      final c = Get.find<CategoryProductsController>();
      expect(c.categoryName, AppStrings.pizza);
      expect(c.isSheetOpen, isFalse);
    });
  });
}
