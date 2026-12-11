import 'package:get/get.dart';

import '../../views/add_new_menu/add_new_menu_view.dart';
import '../../views/admin_category_products/admin_category_products_view.dart';
import '../../views/admin_deals/deals_list_view.dart';
import '../../views/admin_notifications/admin_notifications_view.dart';
import '../../views/admin_order_summary/admin_order_summary_view.dart';
import '../../views/admin_edit_profile/admin_edit_profile_view.dart';
import '../../views/admin_reviews/admin_reviews_view.dart';
import '../../views/admin_shell/admin_shell_view.dart';
import '../../views/create_deal/create_deal_view.dart';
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
import '../bindings/add_new_menu_binding.dart';
import '../bindings/admin_category_products_binding.dart';
import '../bindings/admin_deals_binding.dart';
import '../bindings/admin_edit_profile_binding.dart';
import '../bindings/admin_feedback_bindings.dart';
import '../bindings/admin_order_summary_binding.dart';
import '../bindings/admin_shell_binding.dart';
import '../bindings/categories_binding.dart';
import '../bindings/edit_profile_binding.dart';
import '../bindings/category_products_binding.dart';
import '../bindings/home_binding.dart';
import '../bindings/order_binding.dart';
import '../bindings/settings_binding.dart';
import '../bindings/track_order_binding.dart';
import '../middlewares/role_middleware.dart';
import 'app_routes.dart';

/// GetX page list. Each screen = GetPage(name, page, binding).
/// AuthService, AuthController and the permanent CartController come from
/// AppBinding, the app-wide `initialBinding` in main.dart, so the auth pages need no binding.
///
/// Role guards: the admin shell has [AdminMiddleware]; user-only pages
/// (Home with its Cart tab, shopping, checkout, Track Order) have
/// [UserOnlyMiddleware], which sends admins to the admin shell.
class AppPages {
  AppPages._();

  static final List<GetMiddleware> _userOnly = [UserOnlyMiddleware()];
  static final List<GetMiddleware> _adminOnly = [AdminMiddleware()];

  static final List<GetPage<dynamic>> pages = [
    GetPage(name: AppRoutes.signIn, page: () => const SignInView()),
    GetPage(name: AppRoutes.signUp, page: () => const SignUpView()),
    GetPage(
      name: AppRoutes.adminShell,
      page: () => const AdminShellView(),
      binding: AdminShellBinding(),
      middlewares: _adminOnly,
    ),
    GetPage(
      name: AppRoutes.adminCategoryProducts,
      page: () => const AdminCategoryProductsView(),
      binding: AdminCategoryProductsBinding(),
      middlewares: _adminOnly,
    ),
    GetPage(
      name: AppRoutes.adminMenuForm,
      page: () => const AddNewMenuView(),
      binding: AddNewMenuBinding(),
      middlewares: _adminOnly,
    ),
    GetPage(
      name: AppRoutes.adminOrderSummary,
      page: () => const AdminOrderSummaryView(),
      binding: AdminOrderSummaryBinding(),
      middlewares: _adminOnly,
    ),
    GetPage(
      name: AppRoutes.adminDeals,
      page: () => const DealsListView(),
      binding: AdminDealsBinding(),
      middlewares: _adminOnly,
    ),
    GetPage(
      name: AppRoutes.adminDealForm,
      page: () => const CreateDealView(),
      binding: DealFormBinding(),
      middlewares: _adminOnly,
    ),
    GetPage(
      name: AppRoutes.adminNotifications,
      page: () => const AdminNotificationsView(),
      binding: AdminNotificationsBinding(),
      middlewares: _adminOnly,
    ),
    // Drawer "Feedbacks" = Figma "Review Screen".
    GetPage(
      name: AppRoutes.adminFeedbacks,
      page: () => const AdminReviewsView(),
      binding: AdminReviewsBinding(),
      middlewares: _adminOnly,
    ),
    // Admin Profile tab pencil → admin Edit Profile (Business Name).
    GetPage(
      name: AppRoutes.adminEditProfile,
      page: () => const AdminEditProfileView(),
      binding: AdminEditProfileBinding(),
      middlewares: _adminOnly,
    ),
    // Drawer "Setting" = the user Settings layout in admin mode (Change
    // Password, Delete Account, Log Out).
    GetPage(
      name: AppRoutes.adminSettings,
      page: () => const SettingsView(admin: true),
      binding: SettingsBinding(),
      middlewares: _adminOnly,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesView(),
      binding: CategoriesBinding(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.categoryProducts,
      page: () => const CategoryProductsView(),
      binding: CategoryProductsBinding(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.orderSummary,
      page: () => const OrderSummaryView(),
      binding: OrderBinding(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.addDeliveryAddress,
      page: () => const AddDeliveryAddressView(),
      binding: OrderBinding(),
      middlewares: _userOnly,
    ),
    // OrderController from the open Order Summary (or a new one).
    GetPage(
      name: AppRoutes.paymentMethods,
      page: () => const PaymentMethodsView(),
      binding: OrderBinding(),
      middlewares: _userOnly,
    ),
    // PaymentController is permanent (AppBinding): no binding needed.
    GetPage(
      name: AppRoutes.addCard,
      page: () => const AddCardView(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.paymentSuccessful,
      page: () => const PaymentSuccessfulView(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.editProfile,
      // Shared by users and admins (admins: no address block).
      page: () => const EditProfileView(),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      // Payment methods, addresses, Delete Account: user-only.
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.passwordManager,
      // Shared by users and admins.
      page: () => const PasswordManagerView(),
      binding: PasswordManagerBinding(),
    ),
    GetPage(
      name: AppRoutes.address,
      page: () => const AddressView(),
      binding: AddressBinding(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.addNewAddress,
      page: () => const AddNewAddressView(),
      binding: AddNewAddressBinding(),
      middlewares: _userOnly,
    ),
    GetPage(
      name: AppRoutes.trackOrder,
      page: () => const TrackOrderView(),
      binding: TrackOrderBinding(),
      middlewares: _userOnly,
    ),
  ];
}
