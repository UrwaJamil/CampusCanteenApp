import 'dart:async';

import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/routes/category_products_route.dart';
import '../models/deal_model.dart';
import 'cart_controller.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/menu_service.dart';
import '../services/profile_service.dart';
import '../utils/app_snackbars.dart';
import '../utils/app_strings.dart';

/// Home (with bottom-nav tabs Home / Cart / Profile).
class HomeController extends GetxController {
  HomeController(
    this._authService,
    this._menuService,
    this._profileService,
    this._cart,
  );

  final AuthService _authService;
  final MenuService _menuService;
  final ProfileService _profileService;
  final CartController _cart;

  // Bottom nav tab indexes
  static const int tabHome = 0;
  static const int tabCart = 1;
  static const int tabProfile = 2;

  final user = Rxn<UserModel>();
  final isLoading = true.obs;
  final bottomNavIndex = tabHome.obs;

  /// Live from Firestore `categories` (oldest first).
  final categories = <CategoryModel>[].obs;

  /// Home "Most Popular": the first [popularCount] AVAILABLE products
  /// (oldest first; after the seed these are the 4 pizzas). There is no
  /// popularity data yet.
  final popularProducts = <ProductModel>[].obs;

  static const int popularCount = 4;

  /// Every Firestore deal (active or not).
  final deals = <DealModel>[].obs;
  StreamSubscription<List<DealModel>>? _dealsSub;

  /// Home "Deals": the ACTIVE Firestore deals. Empty = no section. Read
  /// inside Obx.
  List<DealModel> get visibleDeals => deals.where((d) => d.isActive).toList();

  /// Deal "+": one cart line "Deal: <title>" at the deal's final price.
  void addDealToCart(DealModel deal) {
    final name = AppStrings.dealCartName(deal.title);
    _cart.addItem(
      ProductModel(
        id: 'deal-${deal.id}',
        name: name,
        price: deal.finalPrice,
        imageAsset: deal.imageAsset,
        imageBase64: deal.imageBase64,
      ),
    );
    AppSnackbars.info(
      AppStrings.addedToCart,
      AppStrings.addedToCartMessage(1, name),
    );
  }

  StreamSubscription<List<CategoryModel>>? _categoriesSub;
  StreamSubscription<List<ProductModel>>? _productsSub;

  /// First [popularCount] available products.
  static List<ProductModel> pickPopular(List<ProductModel> products) =>
      products.where((p) => p.isAvailable).take(popularCount).toList();

  @override
  void onInit() {
    super.onInit();
    // Streams fail silently: the lists just stay empty.
    _categoriesSub = _menuService.watchCategories().listen(
      categories.assignAll,
      onError: (Object _) {},
    );
    _productsSub = _menuService.watchProducts().listen(
      (list) => popularProducts.assignAll(pickPopular(list)),
      onError: (Object _) {},
    );
    _dealsSub = _menuService.watchDeals().listen(
      deals.assignAll,
      onError: (Object _) {},
    );
  }

  String get fullName => user.value?.fullName ?? '';
  String get city => user.value?.city ?? '';
  String get photoBase64 => user.value?.photoBase64 ?? '';
  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  /// Greeting for the current time of day.
  String get greeting => greetingFor(DateTime.now().hour);

  /// 05–11 Morning, 12–16 Afternoon, otherwise Evening.
  static String greetingFor(int hour) {
    if (hour >= 5 && hour < 12) return AppStrings.goodMorning;
    if (hour >= 12 && hour < 17) return AppStrings.goodAfternoon;
    return AppStrings.goodEvening;
  }

  @override
  void onReady() {
    super.onReady();
    loadUser();
  }

  StreamSubscription<UserModel?>? _userSub;

  /// Follows users/{uid} live, so the header (name, city, photo) updates
  /// right after Edit Profile.
  void loadUser() {
    final uid = _authService.currentUid;
    if (uid == null) {
      Get.offAllNamed(AppRoutes.signIn);
      return;
    }
    isLoading.value = true;
    _userSub?.cancel();
    _userSub = _profileService.watchUser(uid).listen(
      (value) {
        user.value = value;
        isLoading.value = false;
      },
      // Header just stays empty; Home is still usable.
      onError: (Object _) => isLoading.value = false,
    );
  }

  void onNavTap(int index) => bottomNavIndex.value = index;

  void showHomeTab() => bottomNavIndex.value = tabHome;

  void showCartTab() => bottomNavIndex.value = tabCart;

  void openCategories() => Get.toNamed(AppRoutes.categories);

  void openCategoryProducts(CategoryModel category) =>
      CategoryProductsRoute.open(category.id, category.name);

  /// Popular card tap → that product's category (same as the Categories
  /// card for "Pizza").
  void openProduct(ProductModel product) =>
      CategoryProductsRoute.open(product.categoryId, product.categoryName);

  /// Popular card "+" → same screen with the add-to-cart sheet already open
  /// on this product.
  void quickAdd(ProductModel product) => CategoryProductsRoute.open(
    product.categoryId,
    product.categoryName,
    selectedProductId: product.id,
  );

  @override
  void onClose() {
    _userSub?.cancel();
    _categoriesSub?.cancel();
    _productsSub?.cancel();
    _dealsSub?.cancel();
    super.onClose();
  }
}
