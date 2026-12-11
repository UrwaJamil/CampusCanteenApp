import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/app/routes/category_products_route.dart';
import 'package:smart_canteen/controllers/category_products_controller.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/product_model.dart';
import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/controllers/home_controller.dart';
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
    test('map with id + name, product only when given', () {
      expect(CategoryProductsRoute.argumentsFor('pizza', 'Pizza'), {
        'categoryId': 'pizza',
        'category': 'Pizza',
      });
      expect(
        CategoryProductsRoute.argumentsFor(
          'pizza',
          'Pizza',
          selectedProductId: 'seed_pizza_2',
        ),
        {
          'categoryId': 'pizza',
          'category': 'Pizza',
          'selectedProductId': 'seed_pizza_2',
        },
      );
    });

    test('parse: legacy String, map, anything else', () {
      expect(CategoryProductsRoute.parse('Pizza'), (
        categoryId: '',
        category: 'Pizza',
        selectedProductId: null,
      ));
      expect(
        CategoryProductsRoute.parse({
          'categoryId': 'burger',
          'category': 'Burger',
          'selectedProductId': 'x',
        }),
        (categoryId: 'burger', category: 'Burger', selectedProductId: 'x'),
      );
      expect(CategoryProductsRoute.parse(null), (
        categoryId: '',
        category: '',
        selectedProductId: null,
      ));
      expect(CategoryProductsRoute.parse(42), (
        categoryId: '',
        category: '',
        selectedProductId: null,
      ));
    });

    test('seeded popular products are the 4 pizzas', () {
      final products = SeedData.fullMenuProducts(DateTime(2026));
      final popular = HomeController.pickPopular(products);
      expect(popular, hasLength(4));
      for (final p in popular) {
        expect(p.categoryId, 'pizza');
        expect(p.categoryName, AppStrings.pizza);
      }
      expect(popular.map((p) => p.id), SeedData.pizzaIds);
    });

    test('ProductModel map round trip', () {
      const p = ProductModel(
        id: 'a',
        name: 'A',
        price: 1,
        categoryId: 'pizza',
        categoryName: 'Pizza',
        imageAsset: 'i',
        discount: 50,
        isAvailable: false,
      );
      final back = ProductModel.fromMap(p.toMap(), id: 'a');
      expect(back.categoryId, 'pizza');
      expect(back.categoryName, 'Pizza');
      expect(back.imageAsset, 'i');
      expect(back.imageBase64, isNull);
      expect(back.discount, 50);
      expect(back.isAvailable, isFalse);
      final empty = ProductModel.fromMap(const {});
      expect(empty.categoryId, '');
      expect(empty.discount, 0);
      expect(empty.isAvailable, isTrue);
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
