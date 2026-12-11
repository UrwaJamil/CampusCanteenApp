import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_canteen/app/routes/app_routes.dart';
import 'package:smart_canteen/controllers/cart_controller.dart';
import 'package:smart_canteen/main.dart';
import 'package:smart_canteen/models/cart_item_model.dart';
import 'package:smart_canteen/models/product_model.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/services/photo_service.dart';
import 'package:smart_canteen/utils/app_assets.dart';
import 'package:smart_canteen/utils/app_colors.dart';
import 'package:smart_canteen/utils/app_constants.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/utils/app_text_styles.dart';
import 'package:smart_canteen/utils/firestore_writes.dart';
import 'package:smart_canteen/utils/validators.dart';
import 'package:smart_canteen/views/add_new_menu/add_new_menu_view.dart';
import 'package:smart_canteen/views/admin_categories/admin_categories_view.dart';
import 'package:smart_canteen/views/admin_category_products/admin_category_products_view.dart';
import 'package:smart_canteen/views/admin_dashboard/admin_dashboard_view.dart';
import 'package:smart_canteen/widgets/action_sheet.dart';
import 'package:smart_canteen/widgets/admin_category_card.dart';
import 'package:smart_canteen/widgets/app_icon.dart';
import 'package:smart_canteen/widgets/app_image.dart';
import 'package:smart_canteen/widgets/category_item.dart';
import 'package:smart_canteen/widgets/category_name_dialog.dart';
import 'package:smart_canteen/widgets/custom_bottom_nav_bar.dart';
import 'package:smart_canteen/widgets/menu_photo_box.dart';
import 'package:smart_canteen/widgets/product_card.dart';
import 'package:smart_canteen/widgets/search_field.dart';

import 'helpers/fakes.dart';

/// 1 x 1 transparent PNG (decodable by MemoryImage).
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

/// Signed-in admin with the role cached (as after Sign In).
Future<void> _admin() async {
  final auth = registerFakeAuth();
  auth.profile = auth.profile.copyWith(role: UserModel.roleAdmin);
  await auth.loadRole(FakeAuthService.user.uid);
}

Future<void> _flushSnackbar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

/// Admin shell → Categories tab.
Future<void> _openCategoriesTab(WidgetTester tester) async {
  await tester.pumpWidget(
    const SmartCanteenApp(initialRoute: AppRoutes.adminShell),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(CustomBottomNavBar),
      matching: find.text(AppStrings.categories),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(AdminCategoriesView), findsOneWidget);
}

Finder _card(String id) => find.byKey(ValueKey('admin-category-$id'));

/// Categories tab → Pizza → admin products.
Future<void> _openPizzaProducts(WidgetTester tester) async {
  await _openCategoriesTab(tester);
  await tester.tap(_card('pizza'));
  await tester.pumpAndSettle();
  expect(find.byType(AdminCategoryProductsView), findsOneWidget);
}

Future<void> _openAddMenu(WidgetTester tester) async {
  await _openPizzaProducts(tester);
  await tester.tap(find.byKey(const ValueKey('admin-add-item')));
  await tester.pumpAndSettle();
  expect(find.byType(AddNewMenuView), findsOneWidget);
}

Finder _editButtonOf(String productId) => find.descendant(
  of: find.byKey(ValueKey('admin-product-$productId')),
  matching: find.byWidgetPredicate(
    (w) => w is AppIcon && w.asset == AppAssets.iconGreenEdit,
  ),
);

Future<void> _openEditMenu(WidgetTester tester, String productId) async {
  await _openPizzaProducts(tester);
  await tester.tap(_editButtonOf(productId));
  await tester.pumpAndSettle();
  expect(find.byType(AddNewMenuView), findsOneWidget);
}

Finder _menuInput(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);

Future<void> _enterCategoryName(WidgetTester tester, String name) =>
    tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('category-name-field')),
        matching: find.byType(TextFormField),
      ),
      name,
    );

Future<void> _tapDialogSave(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CategoryNameDialog),
      matching: find.text(AppStrings.save),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapSheetRow(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(ActionSheet), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

const _pizza0 = 'seed_pizza_1';

void main() {
  tearDown(Get.reset);

  // ───────── Validation + discount maths (pure) ─────────

  group('Validators.categoryName', () {
    const names = ['Pizza', 'Burger', ' Rolls '];

    test('empty / blank → required', () {
      final required = AppStrings.fieldRequired(AppStrings.categoryName);
      expect(Validators.categoryName(null, names), required);
      expect(Validators.categoryName('', names), required);
      expect(Validators.categoryName('   ', names), required);
    });

    test('duplicates are case-insensitive and trimmed', () {
      expect(
        Validators.categoryName('pizza', names),
        AppStrings.categoryExists,
      );
      expect(
        Validators.categoryName(' BURGER ', names),
        AppStrings.categoryExists,
      );
      expect(
        Validators.categoryName('rolls', names),
        AppStrings.categoryExists,
      );
      expect(Validators.categoryName('Desserts', names), isNull);
      expect(Validators.categoryName('Pizzas', names), isNull);
    });

    test('rename may keep or re-case its own name, not take another', () {
      expect(
        Validators.categoryName('Pizza', names, currentName: 'Pizza'),
        isNull,
      );
      expect(
        Validators.categoryName('PIZZA', names, currentName: 'Pizza'),
        isNull,
      );
      expect(
        Validators.categoryName('burger', names, currentName: 'Pizza'),
        AppStrings.categoryExists,
      );
    });
  });

  group('Validators menu price / discount', () {
    test('price: required, digits, > 0', () {
      expect(
        Validators.menuPrice(''),
        AppStrings.fieldRequired(AppStrings.setPrice),
      );
      expect(Validators.menuPrice('0'), AppStrings.priceMustBePositive);
      expect(Validators.menuPrice('abc'), AppStrings.priceMustBePositive);
      expect(Validators.menuPrice('500'), isNull);
    });

    test('discount: optional, must be less than the price', () {
      expect(Validators.menuDiscount('', '500'), isNull);
      expect(Validators.menuDiscount(null, '500'), isNull);
      expect(Validators.menuDiscount('0', '500'), isNull);
      expect(Validators.menuDiscount('499', '500'), isNull);
      expect(Validators.menuDiscount('500', '500'), AppStrings.discountTooHigh);
      expect(Validators.menuDiscount('900', '500'), AppStrings.discountTooHigh);
      // An invalid price is reported by the price field only.
      expect(Validators.menuDiscount('100', ''), isNull);
    });
  });

  group('Discount maths', () {
    ProductModel p(int price, int discount) =>
        ProductModel(id: 'x', name: 'X', price: price, discount: discount);

    test('finalPrice = price - discount, never below 0', () {
      expect(p(500, 0).finalPrice, 500);
      expect(p(500, 0).hasDiscount, isFalse);
      expect(p(500, 100).finalPrice, 400);
      expect(p(500, 100).hasDiscount, isTrue);
      expect(p(500, 499).finalPrice, 1);
      expect(p(500, 700).finalPrice, 0);
      expect(p(500, -50).finalPrice, 500);
      expect(p(500, -50).hasDiscount, isFalse);
    });

    test('cart and order totals use the final price', () {
      final product = p(500, 120);
      expect(CartItem.fromProduct(product).price, 380);
      final cart = CartController();
      cart.addItem(product, 3);
      expect(cart.totalPrice, 1140);
      expect(cart.items.single.lineTotal, 1140);
    });

    test('discount round-trips through Firestore maps', () {
      final map = p(500, 50).toMap()..remove('createdAt');
      expect(ProductModel.fromMap(map, id: 'x').discount, 50);
      expect(ProductModel.fromMap(map, id: 'x').finalPrice, 450);
    });

    test('menu photo limit is 700 KB of base64', () {
      // 600 KB of bytes → 800 KB of base64.
      expect(
        PhotoService.encode(
          Uint8List(600 * 1024),
          maxLength: AppConstants.menuPhotoMaxBase64Length,
        ),
        isNull,
      );
      expect(
        PhotoService.encode(
          Uint8List(500 * 1024),
          maxLength: AppConstants.menuPhotoMaxBase64Length,
        ),
        isNotNull,
      );
    });
  });

  // ───────── Admin Categories tab ─────────

  group('Admin Categories tab', () {
    testWidgets('matches Figma positions', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openCategoriesTab(tester);

      final back = tester.getRect(
        find.descendant(
          of: find.byType(AdminCategoriesView),
          matching: find.bySemanticsLabel('Back'),
        ),
      );
      expect(back, const Rect.fromLTWH(18, 56, 40, 40));
      final plus = tester.getRect(
        find.byKey(const ValueKey('admin-add-category')),
      );
      expect(plus, const Rect.fromLTWH(317, 56, 40, 40));
      final plusIcon = tester.widget<AppIcon>(
        find.descendant(
          of: find.byKey(const ValueKey('admin-add-category')),
          matching: find.byType(AppIcon),
        ),
      );
      expect(plusIcon.asset, AppAssets.iconGreenPlus);
      expect(plusIcon.size, 18);

      final title = find.descendant(
        of: find.byType(AdminCategoriesView),
        matching: find.text(AppStrings.categories),
      );
      expect(tester.getCenter(title).dx, 187.5);
      expect(tester.getCenter(title).dy, 76);
      final titleStyle = tester.widget<Text>(title).style!;
      expect(titleStyle.fontWeight, FontWeight.w500);
      expect(titleStyle.fontSize, 16);

      final search = tester.getRect(
        find.descendant(
          of: find.byType(AdminCategoriesView),
          matching: find.byType(SearchField),
        ),
      );
      expect(search, const Rect.fromLTWH(18, 112, 339, 40));

      expect(
        tester.getRect(_card('pizza')),
        const Rect.fromLTWH(18, 169, 157, 114),
      );
      expect(tester.getRect(_card('burger')).left, 200);
      expect(tester.getRect(_card('shawarma')).top, 169 + 114 + 16);

      // Card: #EEF6F6, r4; name 400 10, count + "Items" 400 14, gap 8.
      final material = tester.widget<Material>(
        find
            .descendant(of: _card('pizza'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, AppColors.adminCategoryCard);
      expect(material.color, const Color(0xFFEEF6F6));
      final name = find.descendant(
        of: _card('pizza'),
        matching: find.text('Pizza'),
      );
      final count = find.descendant(
        of: _card('pizza'),
        matching: find.text('4'),
      );
      final items = find.descendant(
        of: _card('pizza'),
        matching: find.text(AppStrings.items),
      );
      expect(tester.widget<Text>(name).style, AppTextStyles.adminCategoryName);
      expect(AppTextStyles.adminCategoryName.fontSize, 10);
      expect(tester.widget<Text>(count).style!.fontSize, 14);
      expect(tester.widget<Text>(items).style!.fontSize, 14);
      expect(tester.getTopLeft(count).dy - tester.getBottomLeft(name).dy, 8);
      expect(tester.getTopLeft(items).dy, tester.getBottomLeft(count).dy);
      // Drinks has no products.
      expect(
        find.descendant(of: _card('drinks'), matching: find.text('0')),
        findsOneWidget,
      );
    });

    testWidgets('back → Dashboard tab; search filters live', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openCategoriesTab(tester);

      await tester.enterText(
        find.descendant(
          of: find.byType(AdminCategoriesView),
          matching: find.byType(TextField),
        ),
        'BUR',
      );
      await tester.pump();
      expect(find.byType(AdminCategoryCard), findsOneWidget);
      expect(_card('burger'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AdminCategoriesView),
          matching: find.bySemanticsLabel('Back'),
        ),
      );
      await tester.pumpAndSettle();
      final stack = tester.widget<IndexedStack>(find.byType(IndexedStack));
      expect(stack.index, 0);
      expect(find.byType(AdminDashboardView).hitTestable(), findsOneWidget);
    });

    testWidgets('Adding New Category dialog: layout, validation, save', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openCategoriesTab(tester);
      await tester.tap(find.byKey(const ValueKey('admin-add-category')));
      await tester.pumpAndSettle();

      final dialog = find.byType(CategoryNameDialog);
      expect(dialog, findsOneWidget);
      final box = tester.getRect(
        find.descendant(of: dialog, matching: find.byType(Form)),
      );
      // 300 wide incl. padding 24 → form 252 wide.
      expect(box.width, 300 - 48);
      final title = find.text(AppStrings.addingNewCategory);
      expect(
        tester.widget<Text>(title).style,
        AppTextStyles.categoryDialogTitle,
      );
      final field = tester.getRect(
        find.descendant(
          of: find.byKey(const ValueKey('category-name-field')),
          matching: find.byType(TextFormField),
        ),
      );
      expect(field.height, 48);
      expect(field.top - tester.getBottomLeft(title).dy, 24);
      final save = find.descendant(
        of: dialog,
        matching: find.byType(ElevatedButton),
      );
      expect(tester.getSize(save).height, 40);
      expect(tester.getTopLeft(save).dy - field.bottom, 24);
      expect(find.text(AppStrings.categoryNameHint), findsOneWidget);

      // Empty → required; duplicate (any case) → exists.
      await _tapDialogSave(tester);
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.categoryName)),
        findsOneWidget,
      );
      await _enterCategoryName(tester, '  pIzZa ');
      await _tapDialogSave(tester);
      expect(find.text(AppStrings.categoryExists), findsOneWidget);
      expect(fakes.menu.categories.length, 7);

      await _enterCategoryName(tester, '  Desserts ');
      await _tapDialogSave(tester);
      expect(dialog, findsNothing);
      expect(find.text(AppStrings.categoryAdded), findsOneWidget);
      expect(fakes.menu.categories.last.name, 'Desserts');
      final id = fakes.menu.categories.last.id;
      expect(
        find.descendant(of: _card(id), matching: find.text('0')),
        findsOneWidget,
      );
      await _flushSnackbar(tester);
    });
    testWidgets(
      'a write the server never acknowledges: dialog closes + snackbar',
      (tester) async {
        useScreen(tester, figmaFrame);
        await _admin();
        // Uncompleted gate = the server acknowledgement never arrives
        // (like Firestore offline / stuck): the change is local only.
        fakes.menu.writeGate = Completer<void>();
        await _openCategoriesTab(tester);
        await tester.tap(find.byKey(const ValueKey('admin-add-category')));
        await tester.pumpAndSettle();
        await _enterCategoryName(tester, 'Desserts');
        await _tapDialogSave(tester);

        expect(find.byType(CategoryNameDialog), findsNothing);
        expect(find.text(AppStrings.categoryAdded), findsOneWidget);
        expect(fakes.menu.writesStarted, 1);
        // Shown from the local change, behind where the dialog was.
        final id = fakes.menu.categories.last.id;
        expect(_card(id), findsOneWidget);
        await _flushSnackbar(tester);
      },
    );

    testWidgets('a write the server rejects still reports the real error', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openCategoriesTab(tester);
      fakes.menu.failNext = const AuthFailure(AppStrings.permissionDenied);
      await tester.tap(find.byKey(const ValueKey('admin-add-category')));
      await tester.pumpAndSettle();
      await _enterCategoryName(tester, 'Desserts');
      await _tapDialogSave(tester);

      // Closed + confirmed at once; the rejection follows (queued snackbar).
      expect(find.byType(CategoryNameDialog), findsNothing);
      expect(find.text(AppStrings.categoryAdded), findsOneWidget);
      await _flushSnackbar(tester);
      expect(find.text(AppStrings.permissionDenied), findsOneWidget);
      expect(fakes.menu.categories.any((c) => c.name == 'Desserts'), isFalse);
      await _flushSnackbar(tester);
    });

    test('write errors map to user text (permission-denied)', () {
      expect(
        FirestoreWrites.messageFor(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
        "You don't have permission",
      );
      expect(
        FirestoreWrites.messageFor(const AuthFailure('No internet')),
        'No internet',
      );
      expect(
        FirestoreWrites.messageFor(StateError('x')),
        AppStrings.genericError,
      );
    });

    testWidgets('Add New Menu closes without waiting for the server', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      fakes.menu.writeGate = Completer<void>();
      await _openAddMenu(tester);
      await tester.enterText(_menuInput('menu-title-field'), 'Veg Pizza');
      await tester.enterText(_menuInput('menu-price-field'), '600');
      await tester.tap(find.byKey(const ValueKey('menu-save-button')));
      await tester.pumpAndSettle();
      expect(find.byType(AddNewMenuView), findsNothing);
      expect(find.byType(AdminCategoryProductsView), findsOneWidget);
      expect(find.text(AppStrings.itemAdded), findsOneWidget);
      expect(fakes.menu.productWrites.single.name, 'Veg Pizza');
      await _flushSnackbar(tester);
    });

    testWidgets(
      'long-press → Delete: blocked with items, confirmed when empty',
      (tester) async {
        useScreen(tester, figmaFrame);
        await _admin();
        await _openCategoriesTab(tester);

        await tester.longPress(_card('pizza'));
        await tester.pumpAndSettle();
        expect(find.byType(ActionSheet), findsOneWidget);
        expect(find.text(AppStrings.rename), findsOneWidget);
        await _tapSheetRow(tester, AppStrings.delete);
        expect(find.text(AppStrings.removeItemsFirst), findsOneWidget);
        expect(find.text(AppStrings.deleteCategoryTitle), findsNothing);
        await _flushSnackbar(tester);
        expect(fakes.menu.categories.length, 7);

        // Drinks (0 items): confirm dialog; Cancel keeps it.
        await tester.longPress(_card('drinks'));
        await tester.pumpAndSettle();
        await _tapSheetRow(tester, AppStrings.delete);
        expect(find.text(AppStrings.deleteCategoryTitle), findsOneWidget);
        await tester.tap(find.text(AppStrings.cancel));
        await tester.pumpAndSettle();
        expect(_card('drinks'), findsOneWidget);

        await tester.longPress(_card('drinks'));
        await tester.pumpAndSettle();
        await _tapSheetRow(tester, AppStrings.delete);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(AppStrings.delete),
          ),
        );
        await tester.pumpAndSettle();
        expect(_card('drinks'), findsNothing);
        expect(
          fakes.menu.categories.map((c) => c.id),
          isNot(contains('drinks')),
        );
        expect(find.text(AppStrings.categoryDeleted), findsOneWidget);
        await _flushSnackbar(tester);
      },
    );

    testWidgets('long-press → Rename: prefilled, renames products too', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openCategoriesTab(tester);

      await tester.longPress(_card('burger'));
      await tester.pumpAndSettle();
      await _tapSheetRow(tester, AppStrings.rename);
      expect(find.text(AppStrings.renameCategory), findsOneWidget);
      final input = tester.widget<TextFormField>(
        find.descendant(
          of: find.byKey(const ValueKey('category-name-field')),
          matching: find.byType(TextFormField),
        ),
      );
      expect(input.controller!.text, 'Burger');

      // Another category's name is refused.
      await _enterCategoryName(tester, 'rolls');
      await _tapDialogSave(tester);
      expect(find.text(AppStrings.categoryExists), findsOneWidget);

      await _enterCategoryName(tester, 'Burgers');
      await _tapDialogSave(tester);
      expect(find.byType(CategoryNameDialog), findsNothing);
      expect(
        find.descendant(of: _card('burger'), matching: find.text('Burgers')),
        findsOneWidget,
      );
      final burgers = fakes.menu.products.where(
        (p) => p.categoryId == 'burger',
      );
      expect(burgers, hasLength(4));
      expect(burgers.every((p) => p.categoryName == 'Burgers'), isTrue);
      expect(find.text(AppStrings.categoryRenamed), findsOneWidget);
      await _flushSnackbar(tester);
    });
  });

  // ───────── Admin category products ─────────

  group('Admin category products', () {
    testWidgets('title, + button, edit circles, no add buttons, no sheet', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openPizzaProducts(tester);

      final title = find.descendant(
        of: find.byType(AdminCategoryProductsView),
        matching: find.text('Pizza'),
      );
      expect(tester.getCenter(title), const Offset(187.5, 76));
      expect(
        tester.getRect(find.byKey(const ValueKey('admin-add-item'))),
        const Rect.fromLTWH(317, 56, 40, 40),
      );
      expect(
        tester.getRect(find.byType(SearchField)),
        const Rect.fromLTWH(18, 112, 339, 40),
      );
      final first = find.byKey(const ValueKey('admin-product-$_pizza0'));
      expect(tester.getTopLeft(first), const Offset(18, 161));
      expect(tester.getSize(first).width, 165);
      expect(find.byType(ProductCard), findsNWidgets(4));

      // Edit circle: 28, #CDE9E9, greenEdit 14; never the teal plus.
      final icon = tester.widget<AppIcon>(_editButtonOf(_pizza0));
      expect(icon.size, 14);
      final circle = find
          .ancestor(
            of: _editButtonOf(_pizza0),
            matching: find.byType(Container),
          )
          .first;
      expect(tester.getSize(circle), const Size(28, 28));
      expect(
        (tester.widget<Container>(circle).decoration! as BoxDecoration).color,
        const Color(0xFFCDE9E9),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is AppIcon && w.asset == AppAssets.iconPlus,
        ),
        findsNothing,
      );
    });

    testWidgets('an empty category shows the empty text', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openCategoriesTab(tester);
      await tester.tap(_card('drinks'));
      await tester.pumpAndSettle();
      final empty = find.text(AppStrings.noItemsYet);
      expect(empty, findsOneWidget);
      expect(tester.widget<Text>(empty).style, AppTextStyles.emptyState);
      expect(AppStrings.noItemsYet, 'No items yet. Tap + to add one.');
    });

    testWidgets('unavailable products stay visible to the admin', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      final p = fakes.menu.products.firstWhere((p) => p.id == _pizza0);
      fakes.menu.setProduct(p.copyWith(isAvailable: false));
      await _openPizzaProducts(tester);
      expect(find.byType(ProductCard), findsNWidgets(4));
    });
  });

  // ───────── Add New Menu / Edit Menu ─────────

  group('Add New Menu', () {
    testWidgets('matches Figma positions (category preselected)', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openAddMenu(tester);

      final view = find.byType(AddNewMenuView);
      final back = tester.getRect(
        find.descendant(of: view, matching: find.bySemanticsLabel('Back')),
      );
      expect(back, const Rect.fromLTWH(23, 56, 40, 40));
      final title = find.text(AppStrings.addNewMenu);
      expect(tester.getCenter(title), const Offset(187.5, 76));

      final subtitle = find.text(AppStrings.menuSubtitle);
      expect(tester.getTopLeft(subtitle).dy, 104);
      expect(tester.getSize(subtitle).width, lessThanOrEqualTo(180));
      expect(tester.getCenter(subtitle).dx, 187.5);
      expect(tester.getSize(subtitle).height, 30); // 2 lines of 15

      final photo = tester.getRect(
        find.byKey(const ValueKey('menu-photo-box')),
      );
      expect(photo.left, 22);
      expect(photo.width, 375 - 44);
      expect(photo.height, 160);
      expect(photo.top - tester.getBottomLeft(subtitle).dy, 24);
      expect(find.text(AppStrings.uploadPhoto), findsOneWidget);

      // Fields: 22 from the sides, 48 high, label 6 above, groups 14 apart.
      final titleInput = tester.getRect(_menuInput('menu-title-field'));
      expect(titleInput.left, 22);
      expect(titleInput.width, 331);
      expect(titleInput.height, 48);
      final titleLabel = find.text(AppStrings.titleLabel);
      expect(tester.widget<Text>(titleLabel).style, AppTextStyles.menuLabel);
      expect(titleInput.top - tester.getBottomLeft(titleLabel).dy, 6);
      expect(tester.getTopLeft(titleLabel).dx, 22 + 6);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('menu-title-field'))).dy -
            photo.bottom,
        14,
      );
      final category = find.byKey(const ValueKey('menu-category-field'));
      expect(tester.getTopLeft(category).dy - titleInput.bottom, 14);
      expect(find.text('Pizza'), findsOneWidget); // preselected
      final price = tester.getRect(_menuInput('menu-price-field'));
      expect(price.height, 48);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('menu-price-field'))).dy -
            tester.getBottomLeft(category).dy,
        14,
      );
      expect(find.text(AppStrings.priceHint), findsNWidgets(2));

      final add = tester.getRect(
        find.byKey(const ValueKey('menu-save-button')),
      );
      expect(add, const Rect.fromLTWH(16, 714, 343, 46));
      expect(find.text(AppStrings.add), findsOneWidget);
      expect(find.text(AppStrings.deleteItem), findsNothing);
    });

    testWidgets('validation: required fields, category, price, discount', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.adminShell),
      );
      await tester.pumpAndSettle();
      Get.toNamed(AppRoutes.adminMenuForm); // no category preselected
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('menu-save-button')));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.titleLabel)),
        findsOneWidget,
      );
      expect(find.text(AppStrings.categoryRequired), findsOneWidget);
      expect(
        find.text(AppStrings.fieldRequired(AppStrings.setPrice)),
        findsOneWidget,
      );

      await tester.enterText(_menuInput('menu-title-field'), 'Veg Pizza');
      await tester.enterText(_menuInput('menu-price-field'), '0');
      await tester.tap(find.byKey(const ValueKey('menu-save-button')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.priceMustBePositive), findsOneWidget);

      // Digits only.
      await tester.enterText(_menuInput('menu-price-field'), '4a5.0');
      expect(
        tester
            .widget<TextFormField>(_menuInput('menu-price-field'))
            .controller!
            .text,
        '450',
      );
      await tester.enterText(_menuInput('menu-discount-field'), '450');
      await tester.tap(find.byKey(const ValueKey('menu-save-button')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.discountTooHigh), findsOneWidget);
      expect(fakes.menu.productWrites, isEmpty);

      // Picking a category clears its error.
      await tester.tap(find.byKey(const ValueKey('menu-category-field')));
      await tester.pumpAndSettle();
      await _tapSheetRow(tester, 'Burger');
      expect(find.text(AppStrings.categoryRequired), findsNothing);
      expect(find.text('Burger'), findsOneWidget);
    });

    testWidgets('add with photo + discount → saved, back, snackbar, card', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openAddMenu(tester);

      fakes.photos.next = _png;
      await tester.tap(find.byKey(const ValueKey('menu-photo-box')));
      await tester.pumpAndSettle();
      expect(fakes.photos.lastMaxWidth, 600);
      expect(fakes.photos.lastMaxHeight, isNull);
      expect(fakes.photos.lastQuality, 70);
      expect(find.byKey(const ValueKey('menu-photo-change')), findsOneWidget);
      expect(find.text(AppStrings.uploadPhoto), findsNothing);
      final image = tester.widget<AppImage>(
        find.descendant(
          of: find.byType(MenuPhotoBox),
          matching: find.byType(AppImage),
        ),
      );
      expect(image.imageBase64, base64Encode(_png));
      expect(image.fit, BoxFit.cover);

      await tester.enterText(_menuInput('menu-title-field'), '  Veg Pizza ');
      await tester.enterText(_menuInput('menu-price-field'), '600');
      await tester.enterText(_menuInput('menu-discount-field'), '50');
      await tester.tap(find.byKey(const ValueKey('menu-save-button')));
      await tester.pumpAndSettle();

      final saved = fakes.menu.productWrites.single;
      expect(saved.name, 'Veg Pizza');
      expect(saved.categoryId, 'pizza');
      expect(saved.categoryName, 'Pizza');
      expect(saved.price, 600);
      expect(saved.discount, 50);
      expect(saved.imageBase64, base64Encode(_png));
      expect(saved.isAvailable, isTrue);

      expect(find.byType(AddNewMenuView), findsNothing);
      expect(find.byType(AdminCategoryProductsView), findsOneWidget);
      expect(find.text(AppStrings.itemAdded), findsOneWidget);
      await _flushSnackbar(tester);
      await tester.drag(find.byType(GridView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Veg Pizza'), findsOneWidget);
      expect(find.text('Rs 550'), findsOneWidget);
    });

    testWidgets('a photo over 700 KB is refused with a snackbar', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openAddMenu(tester);
      fakes.photos.next = Uint8List(600 * 1024);
      await tester.tap(find.byKey(const ValueKey('menu-photo-box')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.photoTooLarge), findsOneWidget);
      expect(find.text(AppStrings.uploadPhoto), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('edit: prefilled, Update saves, title "Edit Menu"', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openEditMenu(tester, _pizza0);

      expect(find.text(AppStrings.editMenu), findsOneWidget);
      expect(find.text(AppStrings.update), findsOneWidget);
      String text(String key) =>
          tester.widget<TextFormField>(_menuInput(key)).controller!.text;
      expect(text('menu-title-field'), 'Peri Peri Pizza Small');
      expect(text('menu-price-field'), '500');
      expect(text('menu-discount-field'), '');
      // Seeded asset shown in the photo box.
      expect(find.byKey(const ValueKey('menu-photo-change')), findsOneWidget);

      // Bar: Update at 714 − 44 (Delete Item row 40 + gap 4 below it).
      final update = tester.getRect(
        find.byKey(const ValueKey('menu-save-button')),
      );
      expect(update.top, 714 - 44);
      final delete = find.text(AppStrings.deleteItem);
      expect(tester.widget<Text>(delete).style, AppTextStyles.deleteItem);
      expect(AppTextStyles.deleteItem.color, const Color(0xFFF04C3B));
      expect(AppTextStyles.deleteItem.fontSize, 14);

      await tester.enterText(_menuInput('menu-price-field'), '520');
      await tester.enterText(_menuInput('menu-discount-field'), '20');
      await tester.tap(find.byKey(const ValueKey('menu-save-button')));
      await tester.pumpAndSettle();
      final saved = fakes.menu.productWrites.single;
      expect(saved.id, _pizza0);
      expect(saved.price, 520);
      expect(saved.discount, 20);
      expect(saved.imageAsset, AppAssets.bigPizza);
      expect(find.text(AppStrings.itemUpdated), findsOneWidget);
      expect(find.byType(AdminCategoryProductsView), findsOneWidget);
      await _flushSnackbar(tester);
    });

    testWidgets('edit: Delete Item asks, then deletes', (tester) async {
      useScreen(tester, figmaFrame);
      await _admin();
      await _openEditMenu(tester, _pizza0);

      await tester.tap(find.byKey(const ValueKey('menu-delete-button')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.deleteItemTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.cancel));
      await tester.pumpAndSettle();
      expect(fakes.menu.products.any((p) => p.id == _pizza0), isTrue);

      await tester.tap(find.byKey(const ValueKey('menu-delete-button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(AppStrings.delete),
        ),
      );
      await tester.pumpAndSettle();
      expect(fakes.menu.products.any((p) => p.id == _pizza0), isFalse);
      expect(find.byType(AdminCategoryProductsView), findsOneWidget);
      expect(find.byType(ProductCard), findsNWidgets(3));
      expect(find.text(AppStrings.itemDeleted), findsOneWidget);
      await _flushSnackbar(tester);
    });
  });

  // ───────── No overflow ─────────

  group('No overflow', () {
    for (final (label, size) in [
      ('375x812', figmaFrame),
      ('360x640', smallPhone),
    ]) {
      testWidgets('admin Categories + products at $label', (tester) async {
        useScreen(tester, size);
        await _admin();
        await _openPizzaProducts(tester);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(GridView), const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Add / Edit Menu with keyboard + errors at $label', (
        tester,
      ) async {
        useScreen(tester, size);
        await _admin();
        await _openEditMenu(tester, _pizza0);
        await tester.enterText(_menuInput('menu-title-field'), '');
        await tester.enterText(_menuInput('menu-discount-field'), '900');
        await tester.tap(find.byKey(const ValueKey('menu-save-button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // The last field can be scrolled above the keyboard.
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -800),
        );
        await tester.pumpAndSettle();
        final keyboardTop = size.height * 0.6;
        expect(
          tester.getBottomLeft(_menuInput('menu-discount-field')).dy,
          lessThanOrEqualTo(keyboardTop),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  // ───────── User side: discounts + availability ─────────

  group('User side discounts', () {
    testWidgets('card shows final + struck old price; cart uses final', (
      tester,
    ) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      final p = fakes.menu.products.firstWhere((p) => p.id == _pizza0);
      fakes.menu.setProduct(p.copyWith(discount: 100));
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CategoryItem).first);
      await tester.pumpAndSettle();

      final card = find.byType(ProductCard).first;
      final finalPrice = find.descendant(
        of: card,
        matching: find.byKey(const ValueKey('product-final-price')),
      );
      final oldPrice = find.descendant(
        of: card,
        matching: find.byKey(const ValueKey('product-old-price')),
      );
      expect(tester.widget<Text>(finalPrice).data, 'Rs 400');
      expect(tester.widget<Text>(finalPrice).style, AppTextStyles.productPrice);
      expect(tester.widget<Text>(oldPrice).data, 'Rs 500');
      final oldStyle = tester.widget<Text>(oldPrice).style!;
      expect(oldStyle.decoration, TextDecoration.lineThrough);
      expect(oldStyle.fontSize, 11);
      expect(oldStyle.color, const Color(0xFF9AA0A6));
      expect(oldStyle.fontFamily, AppTextStyles.fontFamily);
      expect(
        tester.getTopLeft(oldPrice).dx,
        greaterThan(tester.getTopRight(finalPrice).dx),
      );
      // Undiscounted cards: no old price.
      expect(find.byKey(const ValueKey('product-old-price')), findsOneWidget);

      // Sheet total and cart use the final price.
      await tester.tap(
        find.descendant(
          of: card,
          matching: find.byWidgetPredicate(
            (w) => w is AppIcon && w.asset == AppAssets.iconPlus,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Rs 400'), findsWidgets);
      await tester.tap(find.text(AppStrings.addToCart));
      await tester.pumpAndSettle();
      final cart = Get.find<CartController>();
      final line = cart.items.firstWhere((i) => i.id == _pizza0);
      expect(line.price, 400);
      await _flushSnackbar(tester);
    });

    testWidgets('unavailable products are hidden from users', (tester) async {
      useScreen(tester, figmaFrame);
      registerFakeAuth();
      final p = fakes.menu.products.firstWhere((p) => p.id == _pizza0);
      fakes.menu.setProduct(p.copyWith(isAvailable: false));
      await tester.pumpWidget(
        const SmartCanteenApp(initialRoute: AppRoutes.home),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CategoryItem).first);
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(3));
    });
  });
}
