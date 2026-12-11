import '../models/category_model.dart';
import '../models/deal_model.dart';
import '../models/order_model.dart';
import '../models/payment_models.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import '../utils/app_assets.dart';
import '../utils/app_strings.dart';

/// One seeded order and the sample customer who owns it
/// (`users/{userId}/orders/{order.docId}`).
typedef SeedOrder = ({String userId, OrderModel order});

/// A sample customer (a `users/{id}` doc without an Auth account).
typedef SeedCustomer = ({String id, String name, String phone, String email});

/// The Figma example data. It is NOT shown from memory: `SeedService`
/// writes it to Firestore (fixed ids, set with merge, so a repeated seed
/// never duplicates anything) and every screen reads it back from there.
///
/// Times are relative to the seed time ([now] arguments), so the admin
/// Day / Week / Month filters and "20 min ago" work right after seeding.
class SeedData {
  SeedData._();

  /// Every seeded doc id starts with this (except the legacy menu below,
  /// which keeps the ids it was first written with).
  static const String idPrefix = 'seed_';

  static const String address =
      '6Q68+7FM, Tullamulla, Saloora, Jammu and Kashmir, 191201';
  static const String instructions =
      'Please deliver the package to the following address: 6Q68+7FM, '
      'Tullamulla, Saloora, Jammu and Kashmir, 191201. Ensure that the '
      'recipient is available to receive the package and confirm delivery '
      'upon arrival.';

  // ───────── Legacy menu (written only into an EMPTY `categories`) ─────────

  /// (id, name, image or null). Kept with their original ids: databases
  /// seeded before already have them, and admins may have edited them.
  static const List<(String, String, String?)> legacyCategories = [
    ('pizza', AppStrings.pizza, AppAssets.pizza),
    ('burger', AppStrings.burger, AppAssets.burger),
    ('shawarma', AppStrings.shawarma, AppAssets.shwarma),
    ('rolls', AppStrings.rolls, AppAssets.rolls),
    ('drinks', AppStrings.drinks, null),
  ];

  /// Category id → (product name, price, image); 4 products each, ids
  /// `<name-slug>-0..3`. Pizza products are the seed_pizza_* docs instead.
  static const Map<String, (String, int, String)> legacyMenu = {
    'burger': (AppStrings.zingerBurger, 450, AppAssets.burger),
    'shawarma': (AppStrings.chickenShawarma, 350, AppAssets.shwarma),
    'rolls': (AppStrings.chickenRoll, 300, AppAssets.rolls),
  };
  static const int productsPerLegacyCategory = 4;

  /// The old pizza product ids, replaced by [pizzaIds]: the seed deletes
  /// them so Pizza keeps exactly 4 products.
  static const List<String> legacyPizzaIds = [
    'peri-peri-pizza-small-0',
    'peri-peri-pizza-small-1',
    'peri-peri-pizza-small-2',
    'peri-peri-pizza-small-3',
  ];

  static const String pizzaCategoryId = 'pizza';
  static const String burgerProductId = 'zinger-burger-0';

  static List<CategoryModel> legacyCategoryModels(DateTime base) => [
    for (var i = 0; i < legacyCategories.length; i++)
      CategoryModel(
        id: legacyCategories[i].$1,
        name: legacyCategories[i].$2,
        imageAsset: legacyCategories[i].$3,
        createdAt: base.add(Duration(milliseconds: i)),
      ),
  ];

  static List<ProductModel> legacyProductModels(DateTime base) {
    final list = <ProductModel>[];
    for (final (categoryId, categoryName, _) in legacyCategories) {
      final entry = legacyMenu[categoryId];
      if (entry == null) continue;
      final (name, price, image) = entry;
      final slug = name.toLowerCase().replaceAll(' ', '-');
      for (var i = 0; i < productsPerLegacyCategory; i++) {
        list.add(
          ProductModel(
            id: '$slug-$i',
            name: name,
            categoryId: categoryId,
            categoryName: categoryName,
            price: price,
            imageAsset: image,
            createdAt: base.add(Duration(milliseconds: list.length)),
          ),
        );
      }
    }
    return list;
  }

  // ───────── Seeded menu (always written, set with merge) ─────────

  static const String breakfastCategoryId = 'seed_breakfast';
  static const String noodlesCategoryId = 'seed_noodles';

  static const List<String> pizzaIds = [
    'seed_pizza_1',
    'seed_pizza_2',
    'seed_pizza_3',
    'seed_pizza_4',
  ];
  static const int pizzaPrice = 500;

  /// The pizzas are dated here (older than any other product) so they stay
  /// Home's "Most Popular" (= the 4 oldest available products).
  static final DateTime pizzaCreatedAt = DateTime(2020);

  /// (id, name, price): Breakfast products, no image (grey placeholder).
  static const List<(String, String, int)> breakfastItems = [
    ('seed_breakfast_1', 'Chicken Thai Biriyani', 600),
    ('seed_breakfast_2', 'Chicken Bhuna', 300),
    ('seed_breakfast_3', 'Vegetarian Poutine', 350),
    ('seed_breakfast_4', 'Turkey Bacon Strips', 450),
    ('seed_breakfast_5', 'Veggie Burrito', 400),
  ];

  static const String noodleExId = 'seed_noodle_ex';
  static const int noodlePrice = 500;

  /// Breakfast + Noodles, dated after the legacy categories so they come
  /// last in the category lists.
  static List<CategoryModel> categories(DateTime now) {
    final after = legacyCategories.length;
    return [
      CategoryModel(
        id: breakfastCategoryId,
        name: AppStrings.breakfast,
        createdAt: now.add(Duration(milliseconds: after)),
      ),
      CategoryModel(
        id: noodlesCategoryId,
        name: AppStrings.noodles,
        imageAsset: AppAssets.noodles,
        createdAt: now.add(Duration(milliseconds: after + 1)),
      ),
    ];
  }

  static List<ProductModel> products(DateTime now) {
    final after = legacyMenu.length * productsPerLegacyCategory;
    return [
      for (var i = 0; i < pizzaIds.length; i++)
        ProductModel(
          id: pizzaIds[i],
          name: AppStrings.periPeriPizzaSmall,
          categoryId: pizzaCategoryId,
          categoryName: AppStrings.pizza,
          price: pizzaPrice,
          imageAsset: AppAssets.bigPizza,
          createdAt: pizzaCreatedAt.add(Duration(milliseconds: i)),
        ),
      for (var i = 0; i < breakfastItems.length; i++)
        ProductModel(
          id: breakfastItems[i].$1,
          name: breakfastItems[i].$2,
          categoryId: breakfastCategoryId,
          categoryName: AppStrings.breakfast,
          price: breakfastItems[i].$3,
          createdAt: now.add(Duration(milliseconds: after + i)),
        ),
      ProductModel(
        id: noodleExId,
        name: AppStrings.noodleEx,
        categoryId: noodlesCategoryId,
        categoryName: AppStrings.noodles,
        price: noodlePrice,
        imageAsset: AppAssets.noodles,
        createdAt: now.add(
          Duration(milliseconds: after + breakfastItems.length),
        ),
      ),
    ];
  }

  /// The whole menu of a freshly seeded database (oldest first): what the
  /// test fakes start with.
  static List<CategoryModel> fullMenuCategories(DateTime base) => [
    ...legacyCategoryModels(base),
    ...categories(base),
  ];

  static List<ProductModel> fullMenuProducts(DateTime base) {
    final far = DateTime(9999);
    return [...legacyProductModels(base), ...products(base)]
      ..sort((a, b) => (a.createdAt ?? far).compareTo(b.createdAt ?? far));
  }

  // ───────── Deal ─────────

  static const String dealId = 'seed_deal_student';

  /// "Special Student Deal": Peri Peri Pizza Small + Zinger Burger,
  /// Rs 900 − 100, bigpizza.png, active.
  static DealModel deal(DateTime now) => DealModel(
    id: dealId,
    title: AppStrings.specialStudentDeal,
    productIds: [pizzaIds.first, burgerProductId],
    itemNames: const [AppStrings.periPeriPizzaSmall, AppStrings.zingerBurger],
    price: 900,
    discount: 100,
    imageAsset: AppAssets.bigPizza,
    createdAt: now,
  );

  // ───────── Sample customers (users/{id}, no Auth account) ─────────

  static const SeedCustomer albert = (
    id: 'seed_user_albert_flores',
    name: 'Albert Flores',
    phone: '+000 000 0000 00',
    email: 'albertflores@mail.com',
  );
  static const SeedCustomer steve = (
    id: 'seed_user_steve_harvey',
    name: 'Steve Harvey',
    phone: '+923000000001',
    email: '',
  );
  static const SeedCustomer tanbir = (
    id: 'seed_user_tanbir_ahmed',
    name: 'Tanbir Ahmed',
    phone: '+923000000002',
    email: '',
  );
  static const SeedCustomer salim = (
    id: 'seed_user_salim_smith',
    name: 'Salim Smith',
    phone: '+923000000003',
    email: '',
  );
  static const SeedCustomer royal = (
    id: 'seed_user_royal_bengol',
    name: 'Royal Bengol',
    phone: '+923000000004',
    email: '',
  );
  static const SeedCustomer pabel = (
    id: 'seed_user_pabel_vuiya',
    name: 'Pabel Vuiya',
    phone: '+923000000005',
    email: '',
  );

  /// Seed v2: author of the 3 "Trendy Threads" reviews (admin Profile).
  static const SeedCustomer bessie = (
    id: 'seed_user_bessie',
    name: 'Bessie Cooper',
    phone: '+923000000006',
    email: '',
  );

  static const List<SeedCustomer> customers = [
    albert,
    steve,
    tanbir,
    salim,
    royal,
    pabel,
    bessie,
  ];

  /// users/{id} map: role 'user', never an adminCode, `isSample: true`.
  /// The Figma address split so that the joined profile address is exactly
  /// [address].
  static Map<String, dynamic> customerDoc(SeedCustomer c, DateTime now) => {
    ...UserModel(
      uid: c.id,
      fullName: c.name,
      phone: c.phone,
      addressLine: '6Q68+7FM, Tullamulla',
      city: 'Saloora',
      state: 'Jammu and Kashmir',
      zipCode: '191201',
      country: '',
      email: c.email,
      createdAt: now,
    ).toMap(),
    'isSample': true,
  };

  // ───────── Orders ─────────

  static const int firstOrderId = 1947034;
  static String orderDocId(int orderId) => '${idPrefix}order_$orderId';

  static const OrderItem _noodles3 = OrderItem(
    name: AppStrings.noodleEx,
    price: noodlePrice,
    quantity: 3,
    image: AppAssets.noodles,
    productId: noodleExId,
  );

  static OrderItem _breakfast(int i) => OrderItem(
    name: breakfastItems[i].$2,
    price: breakfastItems[i].$3,
    quantity: 1,
    image: '',
    productId: breakfastItems[i].$1,
  );

  static const OrderItem _noodle1 = OrderItem(
    name: AppStrings.noodleEx,
    price: noodlePrice,
    quantity: 1,
    image: AppAssets.noodles,
    productId: noodleExId,
  );

  /// Admin Order Summary example: delivery charges Rs 1,500 (Figma).
  static const int summaryDeliveryCharges = 1500;

  /// The 17 seeded orders, order ids 1947034 … 1947050 in this order:
  /// Albert Flores 8 (4 ongoing, 4 history; 3 x Noodle Ex) · Steve Harvey
  /// (Order Summary example) · 5 Running Orders (Breakfast) · 2 Order
  /// Requests · Royal Bengol's cancelled order.
  static List<SeedOrder> orders(DateTime now) {
    Duration m(int minutes) => Duration(minutes: minutes);
    Duration d(int days, [int hours = 0]) => Duration(days: days, hours: hours);
    // (customer, status, created ago, status changed ago, items, delivery)
    final specs =
        <(SeedCustomer, String, Duration, Duration, List<OrderItem>, int)>[
          // Albert Flores (Figma "User profile"): Ongoing ...
          (albert, OrderStatus.newOrder, m(5), m(5), [_noodles3], 0),
          (albert, OrderStatus.newOrder, m(180), m(180), [_noodles3], 0),
          (albert, OrderStatus.processing, m(45), m(40), [_noodles3], 0),
          (albert, OrderStatus.processing, d(1), d(1) - m(5), [_noodles3], 0),
          // ... and History.
          (albert, OrderStatus.delivered, d(1, 4), d(1, 3), [_noodles3], 0),
          (albert, OrderStatus.delivered, d(2), d(2) - m(30), [_noodles3], 0),
          (albert, OrderStatus.delivered, d(4), d(4) - m(30), [_noodles3], 0),
          (albert, OrderStatus.delivered, d(6), d(6) - m(30), [_noodles3], 0),
          // Admin "Order Summary": three "Noodle Ex (3)" lines.
          (
            steve,
            OrderStatus.newOrder,
            m(10),
            m(10),
            [_noodles3, _noodles3, _noodles3],
            summaryDeliveryCharges,
          ),
          // Running Orders: one Breakfast item each.
          (tanbir, OrderStatus.processing, m(25), m(20), [_breakfast(0)], 0),
          (salim, OrderStatus.processing, m(35), m(30), [_breakfast(1)], 0),
          (pabel, OrderStatus.processing, m(50), m(45), [_breakfast(2)], 0),
          (
            steve,
            OrderStatus.processing,
            d(1),
            d(1) - m(10),
            [_breakfast(3)],
            0,
          ),
          (
            albert,
            OrderStatus.processing,
            d(2),
            d(2) - m(10),
            [_breakfast(4)],
            0,
          ),
          // Order requests ("Placed a new order").
          (tanbir, OrderStatus.newOrder, m(20), m(20), [_breakfast(0)], 0),
          (pabel, OrderStatus.newOrder, m(18), m(18), [_breakfast(4)], 0),
          // Royal Bengol: cancelled 20 minutes ago ("agreed to cancel").
          (royal, OrderStatus.cancelled, m(30), m(20), [_noodle1], 0),
        ];
    return [
      for (var i = 0; i < specs.length; i++)
        _order(firstOrderId + i, now, specs[i]),
    ];
  }

  static SeedOrder _order(
    int orderId,
    DateTime now,
    (SeedCustomer, String, Duration, Duration, List<OrderItem>, int) spec,
  ) {
    final (customer, status, createdAgo, statusAgo, items, delivery) = spec;
    final subtotal = items.fold(0, (acc, i) => acc + i.lineTotal);
    return (
      userId: customer.id,
      order: OrderModel(
        orderId: orderId,
        docId: orderDocId(orderId),
        items: items,
        itemsCount: items.fold(0, (acc, i) => acc + i.quantity),
        subtotal: subtotal,
        deliveryCharges: delivery,
        total: subtotal + delivery,
        address: address,
        instructions: instructions,
        paymentMethod: PaymentMethod.card.name,
        createdAt: now.subtract(createdAgo),
        statusUpdatedAt: now.subtract(statusAgo),
        status: status,
        userId: customer.id,
        customerName: customer.name,
        customerPhone: customer.phone,
      ),
    );
  }

  // ───────── Reviews (Figma "Review Screen") ─────────

  static final DateTime reviewDate = DateTime(2020, 12, 20, 12);
  static const String reviewLongText =
      'This Food so tasty & delicious. Breakfast so fast Delivered in my '
      'place. Chef is very friendly. I\'m really like chef for Home Food '
      'Order. Thanks.';
  static const String reviewMediumText =
      'This Food so tasty & delicious. Breakfast so fast Delivered in my '
      'place.';
  static const String reviewShortText = 'This Food so tasty & delicious.';
  static const String greatFoodTitle = 'Great Food and Service';
  static const String awesomeTitle = 'Awesome and Nice';

  /// Authors of the 4 "Awesome and Nice" reviews.
  static const List<SeedCustomer> awesomeReviewers = [
    albert,
    steve,
    tanbir,
    royal,
  ];

  static String reviewId(int i) => '${idPrefix}review_$i';

  /// 1: Salim Smith "Great Food and Service" (20/12/2020) · 2-5: "Awesome
  /// and Nice" (20/12/2020, a minute apart so the Figma order is kept) ·
  /// 6: Salim Smith 5 stars, 20 minutes ago (Notifications).
  static List<ReviewModel> reviews(DateTime now) => [
    ReviewModel(
      id: reviewId(1),
      userId: salim.id,
      userName: salim.name,
      title: greatFoodTitle,
      rating: 5,
      text: reviewLongText,
      createdAt: reviewDate,
    ),
    for (var i = 0; i < awesomeReviewers.length; i++)
      ReviewModel(
        id: reviewId(i + 2),
        userId: awesomeReviewers[i].id,
        userName: awesomeReviewers[i].name,
        title: awesomeTitle,
        rating: 4,
        text: i.isEven ? reviewMediumText : reviewShortText,
        createdAt: reviewDate.subtract(Duration(minutes: i + 1)),
      ),
    ReviewModel(
      id: reviewId(6),
      userId: salim.id,
      userName: salim.name,
      title: greatFoodTitle,
      rating: 5,
      text: reviewLongText,
      createdAt: now.subtract(const Duration(minutes: 20)),
    ),
    // Seed v2 (Figma "Supplier profile"): 3 x Bessie Cooper, 4.5 stars,
    // Jan 24, 2024 (a minute apart to keep the order).
    for (var i = 0; i < bessieReviewCount; i++)
      ReviewModel(
        id: bessieReviewId(i + 1),
        userId: bessie.id,
        userName: bessie.name,
        title: trendyTitle,
        rating: 4.5,
        text: trendyText,
        createdAt: bessieReviewDate.subtract(Duration(minutes: i)),
      ),
  ];

  static const int bessieReviewCount = 3;
  static String bessieReviewId(int i) => '${idPrefix}review_bessie_$i';
  static final DateTime bessieReviewDate = DateTime(2024, 1, 24, 12);
  static const String trendyTitle = 'Trendy Threads';
  static const String trendyText =
      'I recently visited Trendy Threads, and I must say, it was an amazing '
      'experience! The selection of clothes and accessories was impressive '
      'and the staff were very helpful.';

  // ───────── Admin profile defaults (seed v2) ─────────

  /// Written to the SEEDING admin's own users/{uid} only for the fields
  /// that are EMPTY there (never overwrites, never the phone). The store
  /// photo default is the asset zaraStore.png (not stored).
  static const Map<String, String> adminProfileDefaults = {
    'businessName': 'Zara Store',
    'email': 'albertflores@mail.com',
    'address': address,
  };

  /// The [adminProfileDefaults] whose field is missing or blank in the
  /// admin's [existing] doc data.
  static Map<String, String> adminFieldsToFill(
    Map<String, dynamic>? existing,
  ) => {
    for (final e in adminProfileDefaults.entries)
      if (((existing?[e.key] as String?) ?? '').trim().isEmpty) e.key: e.value,
  };
}
