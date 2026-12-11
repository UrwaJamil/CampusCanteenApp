/// All user-facing text. Never hardcode a string inside a view.
class AppStrings {
  AppStrings._();

  static const String appName = 'Smart Canteen';

  // Auth: titles and buttons
  static const String signIn = 'Sign In';
  static const String signUp = 'Sign Up';

  // Auth: links and footers
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = "Don't have an account?";
  static const String signUpLink = 'Sign up';
  static const String alreadyHaveAccount = 'Already have an account?';
  static const String signInLink = 'Sign In';

  // Field labels / hints
  static const String phoneLabel = 'Phone Number';
  static const String phoneHint = '+923000 0000000';
  static const String passwordLabel = 'Password';
  static const String passwordHint = '****************';
  static const String fullNameLabel = 'Full Name';
  static const String fullNameHint = 'Steve Harvey';
  static const String addressLabel = 'Address';
  static const String addressHint = 'Address Line 1';

  // Sign Up account type + admin
  static const String accountTypeUser = 'User';
  static const String accountTypeAdmin = 'Admin';
  static const String adminCodeLabel = 'Admin Access Code';
  static const String adminCodeHint = 'Enter admin code';
  static const String invalidAdminCode = 'Invalid admin access code';

  // Half-width field hints (Sign Up)
  static const String cityHint = 'City';
  static const String stateHint = 'State';
  static const String zipCodeHint = 'Zip Code';
  static const String countryHint = 'Country';

  // Validation
  static String fieldRequired(String fieldName) => '$fieldName is required';
  static const String invalidPhone =
      'Enter a valid number (03XXXXXXXXX or +923XXXXXXXXX)';
  static const String passwordTooShort =
      'Password must be at least 6 characters';

  // Auth errors (FirebaseAuthException codes → friendly text)
  static const String phoneAlreadyRegistered =
      'This phone number is already registered';
  static const String incorrectCredentials =
      'Incorrect phone number or password';
  static const String weakPassword =
      'Password is too weak. Use at least 6 characters';
  static const String networkError = 'No internet connection. Please try again';
  static const String tooManyRequests =
      'Too many attempts. Please try again later';
  static const String genericError = 'Something went wrong. Please try again';
  static const String profileLoadError = 'Could not load your profile';

  // Snackbar titles
  static const String errorTitle = 'Error';
  static const String infoTitle = 'Info';
  static const String comingSoon = 'Coming soon';

  static const String logout = 'Logout';

  // Home
  static const String hey = 'Hey';

  /// "Hey Steve, " (or "Hey, " while the name is loading).
  static String heyName(String firstName) =>
      firstName.isEmpty ? '$hey, ' : '$hey $firstName, ';
  static const String goodMorning = 'Good Morning!';
  static const String goodAfternoon = 'Good Afternoon!';
  static const String goodEvening = 'Good Evening!';
  static const String categories = 'Categories';
  static const String seeAll = 'See All';
  static const String mostPopular = 'Most Popular';
  static const String currency = 'Rs';
  static String price(int amount) => '$currency $amount';

  // Bottom navigation
  static const String navHome = 'Home';
  static const String navCart = 'Cart';
  static const String navProfile = 'Profile';
  // Categories
  static const String searchHint = 'Search Your Favorite here';
  static const String noCategoryFound = 'No category found';

  // Category Products (+ add-to-cart sheet)
  static const String noProductFound = 'No product found';
  static const String addToCart = 'ADD TO CART';
  static const String addedToCart = 'Added to cart';
  static String addedToCartMessage(int quantity, String name) =>
      '$quantity x $name';
  static const String decreaseQuantity = 'Decrease quantity';
  static const String increaseQuantity = 'Increase quantity';
  static const String removeItem = 'Remove item';

  // Cart
  static const String cart = 'Cart';
  static const String cartEmpty = 'Your cart is empty';
  static const String addMoreFood = 'Add More Food';
  static const String proceedToOrder = 'Proceed to Order';

  // Order Summary
  static const String orderSummary = 'Order Summary';
  static const String orderIdLabel = 'Order ID ';
  static String orderIdValue(int id) => '#$id';
  static String orderItemLabel(String name, int quantity) =>
      '$name ($quantity)';
  static const String deliveryCharges = 'Delivery Charges';
  static const String total = 'Total';
  static const String continueText = 'Continue';

  // Add Delivery Address
  static const String addDeliveryAddress = 'Add Delivery Address';
  static const String deliveryInstructions = 'Delivery Instructions';
  static const String addressRequired = 'Please enter a delivery address';
  static String deliveryInstructionsFor(String address) =>
      'Please deliver the package to the following address: $address. '
      'Ensure that the recipient is available to receive the package and '
      'confirm delivery upon arrival.';

  // Payment Methods
  static const String paymentMethods = 'Payment Methods';
  static const String creditDebitCard = 'Credit & Debit Card';
  static const String addCard = 'Add Card';
  static String savedCardLabel(String last4) => 'Card **** $last4';
  static const String change = 'Change';
  static const String morePaymentOptions = 'More Payment Options';
  static const String paypal = 'Paypal';
  static const String cardMethod = 'Card';
  static const String applePay = 'Apple Pay';
  static const String googlePay = 'Google Pay';
  static const String payAndConfirm = 'Pay & Confirm';
  static const String selectPaymentMethod = 'Select a payment method';
  static const String selectPaymentMethodMessage =
      'Choose your card or another payment option.';

  // Add Card
  static const String close = 'Close';
  static const String cardHolderName = 'Card Holder Name';
  static const String enterName = 'Enter Name';
  static const String cardNumber = 'Card Number';
  static const String cardNumberHint = '1253 ____ ____ ____';
  static const String expireDate = 'Expire Date';
  static const String expiryHint = 'mm/yyyy';
  static const String cvv = 'CVV';
  static const String cvvHint = '***';
  static const String addNewCard = 'Add New Card';
  static const String invalidCardNumber = 'Enter a 16-digit card number';
  static const String invalidExpiry = 'Use mm/yyyy';
  static const String invalidExpiryMonth = 'Month must be 01-12';
  static const String cardExpired = 'This card has expired';
  static const String invalidCvv = 'Enter 3 or 4 digits';

  // Payment Successful
  static const String congratulations = 'Congratulations!';
  static const String paymentSuccessMessage =
      'You successfully made a payment,\nenjoy our service!';
  static const String backToHome = 'Back To Home';

  // Profile
  static const String profile = 'Profile';
  static const String settings = 'Settings';
  static const String editProfileAction = 'Edit profile';
  static const String ongoing = 'Ongoing';
  static const String history = 'History';
  static const String orderIdLabelCard = 'Order ID ';
  static const String expectedDelivery = 'Expected Delivery:';
  static String deliveryMins(int mins) => '$mins Mins';
  static const String items = 'Items';
  static const String totalAmount = 'Total Amount:';
  static const String reOrder = 'Re-Order';
  static const String noOngoingOrders = 'No ongoing orders';
  static const String noPastOrders = 'No past orders';
  static const String itemsAddedToCart = 'Items added to cart';
  static String reOrderMessage(String orderId) => 'From order $orderId';

  // Edit Profile
  static const String editProfile = 'Edit Profile';
  static const String emailLabel = 'Email';
  static const String emailHint = 'example@gmail.com';
  static const String invalidEmail = 'Enter a valid email';
  static const String phoneCantChange = "Phone number can't be changed";
  static const String update = 'Update';
  static const String profileUpdated = 'Profile updated';
  static const String profileUpdatedMessage = 'Your changes have been saved.';
  static const String changePhoto = 'Change profile photo';
  static const String chooseFromGallery = 'Choose from gallery';
  static const String removePhoto = 'Remove photo';
  static const String photoTooLarge = 'Photo is too large';
  static const String photoTooLargeMessage =
      'Please choose a smaller photo (max 500 KB).';
  static const String photoPickFailed = 'Could not open the gallery';

  // Settings
  static const String paymentMethod = 'Payment Method';
  static const String changePassword = 'Change Password';
  static const String address = 'Address';
  static const String deleteAccount = 'Delete Account';
  static const String logOut = 'Log Out';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String ok = 'OK';
  static const String deleteAccountTitle = 'Delete account?';
  static const String deleteAccountMessage =
      'This removes your profile, orders and addresses permanently.';
  static const String logOutTitle = 'Log out?';
  static const String logOutMessage = 'You will need to sign in again.';
  static const String confirmPasswordTitle = 'Confirm your password';
  static const String confirmPasswordMessage =
      'For your security, enter your password to delete the account.';
  static const String confirm = 'Confirm';
  static const String accountDeleted = 'Account deleted';
  static const String accountDeletedMessage =
      'Your profile, orders and addresses were removed.';
  static const String accountNotDeleted =
      'Your data was removed, but the account could not be deleted. '
      'Sign in again and retry.';
  static const String incorrectPassword = 'Incorrect password';

  // Payment Methods (settings mode)
  static const String proceedToPayment = 'Proceed to Payment';
  static const String defaultPaymentSaved = 'Default payment method saved';
  static String defaultPaymentSavedMessage(String method) =>
      '$method will be preselected at checkout.';

  // Password Manager
  static const String newPasswordTitle = 'New Password';
  static const String currentPassword = 'Current Password';
  static const String newPassword = 'New Password';
  static const String confirmNewPassword = 'Confirm New Password';
  static const String updatePassword = 'Update Password';
  static const String passwordsDontMatch = 'Passwords do not match';
  static const String newPasswordSameAsCurrent =
      'New password must be different from the current one';
  static const String currentPasswordIncorrect =
      'Current password is incorrect';
  static const String passwordUpdated = 'Password updated';
  static const String passwordUpdatedMessage =
      'Use your new password next time you sign in.';
  static const String forgotPasswordTitle = 'Forgot Password';
  static const String contactAdminMessage =
      'Please contact the canteen admin to reset your password.';

  // Address
  static const String noSavedAddresses = 'No saved addresses';
  static const String addNewAddress = 'Add New Address';
  static const String editAddress = 'Edit Address';
  static const String deleteAddressTitle = 'Delete address?';
  static const String deleteAddressMessage =
      'This address will be removed from your account.';
  static const String editAddressAction = 'Edit address';
  static const String deleteAddressAction = 'Delete address';
  static const String homeAddressType = 'HOME';
  static const String typeLabel = 'Type';
  static const String typeHint = 'e.g. Work';
  static const String cityLabel = 'City';
  static const String save = 'Save';
  static const String addressSaved = 'Address saved';
  static const String addressSavedMessage = 'Your address list is up to date.';
  static const String addressDeleted = 'Address deleted';

  // Track Order
  static const String trackOrder = 'Track Order';
  static const String recenterMap = 'Recenter map';
  static const String callCourier = 'Call courier';
  static const String courier = 'Courier';
  static String remainingMins(int mins) => '$mins min';
  static const String arriving = 'Arriving';
  static const String estimatedDeliveryTime = 'ESTIMATED DELIVERY TIME';
  static const String stepReceived = 'Your order has been received';
  static const String stepPreparing = 'The restaurant is preparing your food';
  static const String stepPickedUp =
      'Your order has been picked up for delivery';
  static const String stepArriving = 'Order arriving soon!';
  static String itemLineQty(int qty) => '${qty}x';
  static String orderedAt(String dateTime) => 'Ordered At $dateTime';
  static const List<String> monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const String am = 'am';
  static const String pm = 'pm';
  static const String locationTitle = 'Location';
  static const String locationUnavailable =
      'Could not get your location. Showing the canteen.';
  static const String locationDeniedTitle = 'Location permission needed';
  static const String locationDeniedMessage =
      'Allow location access in Settings to see the delivery on the map.';
  static const String openSettings = 'Open settings';
  static const String locationOffTitle = 'Location is off';
  static const String locationOffMessage =
      'Turn on location services to see where your order is going.';
  static const String turnOn = 'Turn on';
  static const String routeTitle = 'Route';
  static const String routeUnavailable =
      'Road route unavailable, showing a straight line.';
  static const String noInternetRoute =
      'No internet connection. Showing a straight line.';
  static const String callFailed = 'Could not start the call';
  // Seeded menu (written to Firestore by SeedService)
  static const String pizza = 'Pizza';
  static const String burger = 'Burger';
  static const String shawarma = 'Shawarma';
  static const String rolls = 'Rolls';
  static const String drinks = 'Drinks';
  static const String periPeriPizzaSmall = 'Peri Peri Pizza Small';
  static const String zingerBurger = 'Zinger Burger';
  static const String chickenShawarma = 'Chicken Shawarma';
  static const String chickenRoll = 'Chicken Roll';
  static const String noodleEx = 'Noodle Ex';
  static const String breakfast = 'Breakfast';
  static const String noodles = 'Noodles';

  // Order status
  static const String cancelled = 'Cancelled';
  static const String amUpper = 'AM';
  static const String pmUpper = 'PM';

  // ───────── Admin ─────────
  static const String dashboard = 'Dashboard';
  static const String orders = 'Orders';
  static const String deals = 'Deals';
  static const String riders = 'Riders';
  static const String feedbacks = 'Feedbacks';
  static const String setting = 'Setting';
  static const String totalReceivedOrders = 'Total Received\nOrders';
  static const String totalCompletedOrders = 'Total Completed\nOrders';
  static const String newOrders = 'New Orders';
  static const String noNewOrders = 'No new orders';
  static const String viewOrder = 'View Order';
  static const String orderSummaryTitle = 'Order Summary';
  static const String cancelOrderTitle = 'Cancel order?';
  static String cancelOrderMessage(int orderId) =>
      'Order #$orderId will be marked as cancelled.';
  static const String cancelOrder = 'Cancel Order';
  static const String indexNeeded = 'Database index needed - see console';

  // Admin Categories / menu
  static const String addingNewCategory = 'Adding New Category';
  static const String renameCategory = 'Rename Category'; // assumed
  static const String categoryNameHint = 'Category Name';
  static const String categoryName = 'Category name';
  static const String categoryExists = 'This category already exists';
  static const String categoryAdded = 'Category added';
  static const String categoryRenamed = 'Category renamed';
  static const String categoryDeleted = 'Category deleted';
  static const String rename = 'Rename';
  static const String removeItemsFirst = 'Remove its items first';
  static const String deleteCategoryTitle = 'Delete category?';
  static String deleteCategoryMessage(String name) =>
      '"$name" will be deleted.';
  static const String noItemsYet = 'No items yet. Tap + to add one.';
  static const String addCategory = 'Add category';
  static const String addItem = 'Add item';
  static const String editItem = 'Edit item';
  static const String addNewMenu = 'Add New Menu';
  static const String editMenu = 'Edit Menu';
  static const String menuSubtitle =
      'Add Details of the Menu Listing as much as you can';
  static const String uploadPhoto = 'Upload Photo';
  static const String titleLabel = 'Title';
  static const String productNameHint = 'Product Name';
  static const String categoryLabel = 'Category';
  static const String selectOne = 'Select One';
  static const String setPrice = 'Set Price';
  static const String priceHint = 'Rs 00.00';
  static const String discountLabel = 'Discount';
  static const String add = 'Add';
  static const String deleteItem = 'Delete Item';
  static const String itemAdded = 'Item added';
  static const String itemUpdated = 'Item updated';
  static const String itemDeleted = 'Item deleted';
  static const String deleteItemTitle = 'Delete item?';
  static String deleteItemMessage(String name) =>
      '"$name" will be removed from the menu.';
  static const String categoryRequired = 'Please select a category';
  static const String priceMustBePositive = 'Price must be more than 0';
  static const String discountTooHigh = 'Discount must be less than the price';
  static const String menuPhotoTooLargeMessage =
      'Please choose a smaller photo (max 700 KB).';
  static String categoryHasItems(String name, int count) =>
      '"$name" still has $count ${count == 1 ? 'item' : 'items'}.';
  static const String permissionDenied = "You don't have permission";
  static const String orderCancelled = 'Order cancelled';

  // Seeded sample data (SeedService)
  static const String specialStudentDeal = 'Special Student Deal';
  static const String seedingBanner = 'Setting up sample data...';
  static const String seedFailed = 'Sample data could not be saved';

  // Admin Orders / Order Summary
  static const String day = 'Day';
  static const String week = 'Week';
  static const String month = 'Month';
  static const String statusNew = 'New';
  static const String statusProcess = 'Process';
  static const String statusDelivered = 'Delivered';
  // Admin Order Summary "Order Status" dropdown (Figma).
  static const String orderStatusLabel = 'Order Status';
  static const String markNewTitle = 'Mark as new?'; // assumed
  static String markNewMessage(int id) =>
      'Order #$id will be marked as new.'; // assumed
  static const String markNew = 'Mark as New'; // assumed
  static const String orderMarkedNew = 'Order marked as new'; // assumed
  static const String expectedDeliveryLabel = 'Expected Delivery:';
  static const String quantityLabel = 'Quantity:';
  static const String totalAmountLabel = 'Total Amount:';
  static const String viewDetails = 'View Details';
  static const String noOrdersInPeriod = 'No orders in this period';
  static const String accept = 'Accept';
  static const String acceptOrderTitle = 'Accept order?';
  static String acceptOrderMessage(int id) =>
      'Order #$id will be marked as processing.';
  static const String orderAccepted = 'Order accepted';
  static const String markAsDelivered = 'Mark as Delivered';
  static const String deliverOrderTitle = 'Mark as delivered?';
  static String deliverOrderMessage(int id) =>
      'Order #$id will be marked as delivered.';
  static const String orderDelivered = 'Order delivered';

  // Deals
  static const String addDeal = 'Add deal';
  static const String editDeal = 'Edit deal';
  static const String noDealsYet = 'No deals yet. Tap + to add one.';
  static const String createADeal = 'Create a Deal';
  static const String editDealTitle = 'Edit Deal'; // assumed
  static const String dealTitleHint = 'Special Student Deal';
  static const String selectItems = 'Select Items';
  static const String selectAtLeastTwo = 'Select at least 2 items';
  static const String searchItemsHint = 'Search items'; // assumed
  static const String done = 'Done';
  static const String create = 'Create';
  static const String deleteDeal = 'Delete Deal';
  static const String dealCreated = 'Deal created';
  static const String dealUpdated = 'Deal updated';
  static const String dealDeleted = 'Deal deleted';
  static const String deleteDealTitle = 'Delete deal?';
  static String deleteDealMessage(String title) => '"$title" will be removed.';
  static String dealCartName(String title) => 'Deal: $title';

  // Dashboard small stats / Running Orders sheet
  static const String runningOrdersLabel = 'RUNNING ORDERS';
  static const String orderRequestLabel = 'ORDER REQUEST';
  static String runningOrdersTitle(int n) => '$n Running Orders';
  static String orderRequestsTitle(int n) => '$n Order Requests';
  static String moreItems(String name, int more) => '$name +$more more';
  static String orderIdShort(int id) => 'ID: $id';
  static String categoryTag(String category) => '#$category';
  static const String noRunningOrders = 'No running orders'; // assumed
  static const String noOrderRequests = 'No order requests'; // assumed

  // Notifications
  static const String notifications = 'Notifications';
  static String messagesTab(int n) => 'Messages ($n)';
  // Figma "Notification" texts.
  static const String placedNewOrder = 'Placed a new order';
  static const String cancelledAnOrder = 'agreed to cancel';

  /// [rating] as "5" / "4.5" (Formatters.ratingShort).
  static String leftReview(String rating) => 'left a $rating star review';
  static const String customerFallback = 'Customer'; // assumed
  static const String noNotifications = 'No notifications yet'; // assumed
  static const String justNow = 'Just now'; // assumed
  static String minutesAgo(int n) => '$n min ago';
  static String hoursAgo(int n) => '$n hr ago'; // assumed
  static String daysAgo(int n) => n == 1 ? '1 day ago' : '$n days ago';

  // Reviews
  static const String reviews = 'Reviews';
  static const String noReviewsYet = 'No reviews yet';
  static const String deleteReview = 'Delete review';
  static const String deleteReviewTitle = 'Delete review?'; // assumed
  static String deleteReviewMessage(String title) =>
      '"$title" will be removed.'; // assumed
  static const String reviewDeleted = 'Review deleted';
  static const String moreOptions = 'More options';

  // Admin Profile (Figma "Supplier profile") / admin Edit Profile
  static const String businessNameLabel = 'Business Name';
  static const String businessNameHint = 'Steve Harvey';
  static const String adminPhoneHint = '+000 000 0000 000';
  static const String reviewOrderPrefix = 'Order ';
  static String quoted(String text) => '“$text”';
  static const String openDirections = 'Directions'; // semantics, assumed
  static const String directionsFailed =
      'Could not open Google Maps'; // assumed
  static const String editProfilePhoto = 'Change store photo'; // semantics
}
