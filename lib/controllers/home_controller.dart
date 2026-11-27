import 'dart:async';

import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/routes/category_products_route.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/catalog_service.dart';
import '../services/profile_service.dart';
import '../utils/app_strings.dart';

/// Home (with bottom-nav tabs Home / Cart / Profile).
class HomeController extends GetxController {
  HomeController(this._authService, this._catalogService, this._profileService);

  final AuthService _authService;
  final CatalogService _catalogService;
  final ProfileService _profileService;

  // Bottom nav tab indexes
  static const int tabHome = 0;
  static const int tabCart = 1;
  static const int tabProfile = 2;

  final user = Rxn<UserModel>();
  final isLoading = true.obs;
  final bottomNavIndex = tabHome.obs;

  late final List<CategoryModel> categories = _catalogService.homeCategories();
  late final List<ProductModel> popularProducts = _catalogService
      .popularProducts();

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
      CategoryProductsRoute.open(category.name);

  /// Popular card tap → that product's category (same as the Categories
  /// card for "Pizza").
  void openProduct(ProductModel product) =>
      CategoryProductsRoute.open(product.category);

  /// Popular card "+" → same screen with the add-to-cart sheet already open
  /// on this product.
  void quickAdd(ProductModel product) => CategoryProductsRoute.open(
    product.category,
    selectedProductId: product.id,
  );

  @override
  void onClose() {
    _userSub?.cancel();
    super.onClose();
  }
}
