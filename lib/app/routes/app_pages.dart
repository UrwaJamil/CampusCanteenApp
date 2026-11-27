import 'package:get/get.dart';

import '../../views/categories/categories_view.dart';
import '../../views/edit_profile/edit_profile_view.dart';
import '../../views/settings/add_new_address_view.dart';
import '../../views/settings/address_view.dart';
import '../../views/settings/password_manager_view.dart';
import '../../views/settings/settings_view.dart';
import '../../views/track_order/track_order_view.dart';
import '../../views/category_products/category_products_view.dart';
import '../../views/add_delivery_address/add_delivery_address_view.dart';
import '../../views/add_card/add_card_view.dart';
import '../../views/order_summary/order_summary_view.dart';
import '../../views/payment_methods/payment_methods_view.dart';
import '../../views/payment_successful/payment_successful_view.dart';
import '../../views/home/home_view.dart';
import '../../views/sign_in/sign_in_view.dart';
import '../../views/sign_up/sign_up_view.dart';
import '../bindings/categories_binding.dart';
import '../bindings/edit_profile_binding.dart';
import '../bindings/category_products_binding.dart';
import '../bindings/home_binding.dart';
import '../bindings/order_binding.dart';
import '../bindings/settings_binding.dart';
import '../bindings/track_order_binding.dart';
import 'app_routes.dart';

/// GetX page list. Each screen = GetPage(name, page, binding).
/// AuthService, AuthController and the permanent CartController come from
/// AppBinding, the app-wide `initialBinding` in main.dart, so the auth pages need no binding.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(name: AppRoutes.signIn, page: () => const SignInView()),
    GetPage(name: AppRoutes.signUp, page: () => const SignUpView()),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesView(),
      binding: CategoriesBinding(),
    ),
    GetPage(
      name: AppRoutes.categoryProducts,
      page: () => const CategoryProductsView(),
      binding: CategoryProductsBinding(),
    ),
    GetPage(
      name: AppRoutes.orderSummary,
      page: () => const OrderSummaryView(),
      binding: OrderBinding(),
    ),
    GetPage(
      name: AppRoutes.addDeliveryAddress,
      page: () => const AddDeliveryAddressView(),
      binding: OrderBinding(),
    ),
    // OrderController from the open Order Summary (or a new one).
    GetPage(
      name: AppRoutes.paymentMethods,
      page: () => const PaymentMethodsView(),
      binding: OrderBinding(),
    ),
    // PaymentController is permanent (AppBinding): no binding needed.
    GetPage(name: AppRoutes.addCard, page: () => const AddCardView()),
    GetPage(
      name: AppRoutes.paymentSuccessful,
      page: () => const PaymentSuccessfulView(),
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfileView(),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.passwordManager,
      page: () => const PasswordManagerView(),
      binding: PasswordManagerBinding(),
    ),
    GetPage(
      name: AppRoutes.address,
      page: () => const AddressView(),
      binding: AddressBinding(),
    ),
    GetPage(
      name: AppRoutes.addNewAddress,
      page: () => const AddNewAddressView(),
      binding: AddNewAddressBinding(),
    ),
    GetPage(
      name: AppRoutes.trackOrder,
      page: () => const TrackOrderView(),
      binding: TrackOrderBinding(),
    ),
  ];
}
