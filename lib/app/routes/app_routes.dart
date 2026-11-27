/// Named route constants. Add a constant here for every new screen.
/// The initial route is chosen in main.dart (home if signed in, else signIn).
class AppRoutes {
  AppRoutes._();

  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String home = '/home';
  static const String categories = '/categories';

  /// Argument: category name (String), e.g. "Pizza".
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
