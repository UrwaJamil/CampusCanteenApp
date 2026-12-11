/// Named route constants. Add a constant here for every new screen.
/// The initial route is chosen by `RoleRouter.initialRoute` (signed out →
/// signIn; signed in → adminShell for admins, else home).
class AppRoutes {
  AppRoutes._();

  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String home = '/home';

  /// Admins only (AdminMiddleware): bottom-nav shell (Dashboard,
  /// Categories, Orders, Profile) with the side drawer.
  static const String adminShell = '/admin';

  /// Admin products of one category (Figma "Categories / Pizza" admin).
  /// Argument: `CategoryProductsRoute.argumentsFor(categoryId, name)`.
  static const String adminCategoryProducts = '/admin/category-products';

  /// Figma "Add New Menu" / "Edit Menu". Argument: the ProductModel to edit,
  /// or `{'categoryId': id}` to add with that category preselected, or none.
  static const String adminMenuForm = '/admin/menu-form';

  /// Figma "Create a Deal" (argument = the DealModel to edit, or none).
  static const String adminDealForm = '/admin/deal-form';

  /// Admin placeholders (built in later prompts). Order Summary argument:
  /// the OrderModel ("View Order" on a Dashboard card).
  static const String adminOrderSummary = '/admin/order-summary';
  static const String adminDeals = '/admin/deals';
  static const String adminFeedbacks = '/admin/feedbacks';
  static const String adminSettings = '/admin/settings';

  /// Admin Edit Profile (Figma "Edit Profile" with Business Name).
  static const String adminEditProfile = '/admin/edit-profile';

  /// Figma "Notification" (Dashboard bell).
  static const String adminNotifications = '/admin/notifications';

  static const String categories = '/categories';

  /// Argument: {categoryId, category (name)[, selectedProductId]}; build /
  /// read it only with CategoryProductsRoute.
  static const String categoryProducts = '/category-products';

  /// Cart → Order Summary → Add Delivery Address (share OrderController).
  static const String orderSummary = '/order-summary';
  static const String addDeliveryAddress = '/add-delivery-address';

  /// Address → Payment Methods (OrderBinding) → Add Card; Pay & Confirm →
  /// Payment Successful (offAll).
  static const String paymentMethods = '/payment-methods';
  static const String addCard = '/add-card';
  static const String paymentSuccessful = '/payment-successful';

  /// Opened from the pencil on the Profile tab.
  static const String editProfile = '/edit-profile';

  /// Settings (gear on Profile) and its sub-screens.
  static const String settings = '/settings';
  static const String passwordManager = '/password-manager';
  static const String address = '/address';

  /// Argument: the AddressModel to edit (none = add).
  static const String addNewAddress = '/add-new-address';

  /// Argument: the OrderModel to track (Ongoing card on Profile).
  static const String trackOrder = '/track-order';
}
