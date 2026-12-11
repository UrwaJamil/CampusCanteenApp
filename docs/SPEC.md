# Smart Canteen (user app): Spec

_Maintained by Claude. Updated at the end of every task. Last update: 2026-12-12 (task 31: "Re-seed sample data" button removed from admin Settings (not in the Figma; `AdminSettingsController` / `AdminSettingsBinding` / `ReseedButton` deleted); SeedService + automatic first-run seeding kept; task 30: Riders removed, admin Settings, Order Status dropdown; task 29: admin Profile tab (Figma "Supplier profile": store photo with zaraStore.png fallback, business name, average rating, email / phone / address, Google Maps directions, reviews list) replaces the "Coming soon" placeholder; admin Edit Profile (`AdminEditProfileView`, Business Name / Email / read-only Phone / multi-line Address / store photo, saved with Update); `users/{uid}.businessName` + `address`; `ReviewModel.rating` is a double (old ints still read, half stars); drawer header shows businessName + the store photo; Profile nav item active #F5B800; seed v2 (Bessie Cooper's 3 "Trendy Threads" reviews, the seeding admin's EMPTY profile fields); task 28: the Figma example data is REAL Firestore data: `SeedService` + `SeedData` (menu incl. Breakfast / Noodles / seed_pizza_1..4, "Special Student Deal", 6 sample customers `users/seed_user_*`, 17 orders, 6 reviews; fixed `seed_` ids, set merge, idempotent), automatic once per `AppConstants.seedVersion` when an admin opens the Dashboard (`meta/seed`, non-blocking "Setting up sample data..." banner), "Re-seed sample data" in the admin Setting placeholder; every in-memory sample and sample fallback deleted (Profile, Track Order, Dashboard 1200 / 1100 / 20 / 05, Orders, Order Summary, Deals, Home deal, Notifications, Reviews, `SampleChip`, `isSample`); orders addressed by doc id (`OrderModel.docId` / `docKey`); Notifications use the Figma texts "Placed a new order" / "agreed to cancel"; fake_cloud_firestore dev dependency; task 27: admin Dashboard RUNNING ORDERS / ORDER REQUEST cards + Running Orders / Order Requests bottom sheet (Done / Accept / Cancel), Notifications screen (Dashboard bell, red unseen dot, `lastSeenNotificationsAt` via shared_preferences), Reviews screen (drawer "Feedbacks", delete review), `reviews` collection + `ReviewModel`, processing → cancelled allowed; task 26: matched Figma only: admin Order Summary has no status buttons / badge / customer line (controller methods kept, unwired), sample orders have three "Noodle Ex (3)" lines, admin Profile tab reverted to a "Coming soon" placeholder (no Figma frame; `AdminProfileView` deleted); task 25: Edit Profile hides the address block for admins and saves without waiting for the server, drawer header shows the admin's photo, Settings / Address / Add New Address are user-only, role-guard tests both ways; task 24: admin Orders tab (Day | Week | Month, status badges), admin Order Summary (customer line, address, instructions, Accept / Cancel / Mark as Delivered), Deals list + Create a Deal / Edit Deal (item picker, active switch), user Home "Deals" section (adds "Deal: title" to the cart), Figma sample data for the admin side (`AppConstants.showSampleData`, renamed from `showSampleData`), orders store `customerName` / `customerPhone`; task 23: admin writes never block the UI on the Firestore server acknowledgement: `FirestoreWrites.fireAndReport` (close → success snackbar; errors still reported, permission-denied → "You don't have permission"), local doc ids, rename without a read, debug "synced to server" log; fixes the "Adding New Category" dialog spinning forever; task 22: admin Categories flow: Categories tab (search, counts, add / rename / delete category), "Adding New Category" dialog, admin category products (edit circles, + → Add New Menu), Add New Menu / Edit Menu (photo upload, category picker, price / discount, Delete Item), discounts applied on the user side (final price + struck old price, cart / order totals); task 21: ADMIN side: admin shell (bottom nav + side drawer), Admin Dashboard (live order counts, new order cards with Cancel / View Order), menu moved to Firestore (`MenuService`, one-time seed, `AppImage`), order `status` replaces the 20-minute rule (Profile split, Track Order steps, "Cancelled" label); task 20: user / admin roles: Sign Up "User" | "Admin" toggle (`SegmentedToggle`, `AnimatedFormSection`), admin access code checked only by the Firestore rules, half-created accounts deleted on a failed profile write, role-based routing after Sign In / Sign Up / app start (`RoleRouter`), `AdminMiddleware` / `UserOnlyMiddleware`, TEMPORARY `AdminShellView`, `UserModel.role`; task 19: Home "Most Popular" cards open Category Products (tap) / with the sheet preselected ("+"), ProductModel.category, CategoryProductsRoute, card ripple; task 18: TrackOrderView with a real map (flutter_map + CARTO tiles, OSRM road route, live / simulated courier, draggable sheet), delivery location saved at Pay & Confirm, RouteService / LocationService / LauncherService; task 17: SettingsView, Payment Methods settings mode + default method, PasswordManagerView, AddressView, AddNewAddressView, AddressService, account deletion / password change in AuthService; task 16: Profile sample orders (`AppConstants.showSampleData`, lib/data/sample_orders.dart), settings icon 20 x 20 in a 40 x 40 tap area; task 15: ProfileView (Ongoing / History) + EditProfileView, ProfileController / EditProfileController, orders saved to users/{uid}/orders, profile photo as base64, ProfileService / OrderService / PhotoService, image_picker; task 14: Add Card alignment fix (symmetric 40 padding, label above field via CustomTextField, 6 / 16 / 24 rhythm), CustomTextField label params + gapPadding 0 (text exactly 14 from the border); task 13: PaymentMethodsView, AddCardView, PaymentSuccessfulView, PaymentController (permanent), BottomActionPanel, Address → Payment → Success flow; task 12: OrderSummaryView + AddDeliveryAddressView, OrderController / OrderBinding, Cart → Summary → Address → place order; task 11: Lato registered + Add Delivery Address box text tokens; task 10: Sen variable font for the add-to-cart sheet price + ADD TO CART, exact price position; task 9: Home Most Popular cards use bigpizza.png; task 8: CategoryProductsView "Categories / Pizza" with add-to-cart sheet, CartView "Cart", CartController, per-tab nav colours)._

## 1. Architecture
- Flutter (SDK ^3.13, Flutter 3.47), state management **GetX** (`get ^4.7.3`).
- **MVC + Bindings**: View (`GetView<Controller>`) → Controller (`GetxController`, Rx state) → Service (Firebase) → Model.
- Named routes: `AppRoutes` constants + `AppPages.pages` (`GetPage` list), used by `GetMaterialApp` in `main.dart`.
- **Startup** (`main.dart`): `WidgetsFlutterBinding.ensureInitialized()` → `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` → `Get.put(AuthService)` → initial route = `RoleRouter.initialRoute` (signed out → `signIn`; signed in → `loadRole` → `adminShell` for admins, else `home`). `SmartCanteenApp(initialRoute:)` takes the route as a parameter so tests can pump it without Firebase.
- **Dependency injection**: `AppBinding` is the app-wide `initialBinding`. It runs `AuthBinding` (`lazyPut`, `fenix: true`, for `AuthService` and `AuthController`) and registers **`CartController` and `PaymentController` once with `Get.put(..., permanent: true)`**, so the cart, the saved card and the selected payment method survive navigation. `SignInView` and `SignUpView` share one `AuthController`. `HomeBinding` registers `MenuService`, `ProfileService`, `OrderService` (`fenix`) + `HomeController` + `ProfileController` (Profile tab; gets the permanent `CartController` and an `onShowCartTab` callback that switches HomeView to the Cart tab); `EditProfileBinding` registers `ProfileService`, `PhotoService` + `EditProfileController`; `SettingsBinding` (`ProfileService` + `SettingsController`), `PasswordManagerBinding` (`PasswordManagerController`), `AddressBinding` / `AddNewAddressBinding` (`AddressService` + `AddressController` / `AddNewAddressController`), all in `app/bindings/settings_binding.dart`; `OrderBinding` also registers `OrderService`; `CategoriesBinding` registers `MenuService` + `CategoriesController`; `CategoryProductsBinding` registers `MenuService` + `CategoryProductsController` (gets the permanent `CartController`). `OrderBinding` is attached to `/order-summary`, `/add-delivery-address` and `/payment-methods`: it `lazyPut`s one `OrderController(CartController, AuthService, PaymentController, OrderService)`, created when Order Summary opens; the later screens find the same instance (same order id, same text controllers). `/add-card` and `/payment-successful` need no binding (they use the permanent `PaymentController`). It is disposed when Order Summary leaves the stack. GetX `lazyPut` never replaces an existing registration, so tests can pre-register fakes. `Get.reset()` in test `tearDown` also clears the permanent cart.
- **Data**: the menu is in Firestore (`categories`, `products`, `deals`) behind `MenuService` (live streams; admin writes; one-time seed). User controllers subscribe in `onInit` and cancel in `onClose`; there are no hardcoded menu lists in controllers any more. `HomeController` and `ProfileController` follow the signed-in user's doc LIVE via `ProfileService.watchUser(AuthService.currentUid)` (so name / city / photo update right after Edit Profile). `OrderController` still prefills the delivery address once via `AuthService.getUserData`.
- **Firestore services** (all reach Firebase through getters, so building them never touches Firebase): `ProfileService` (users/{uid}: `watchUser`, `updateProfile` (editable fields only, never phone), `updatePhoto`), `OrderService` (users/{uid}/orders: `saveOrder` (15 s timeout → "No internet connection"), `watchOrders` newest first), `PhotoService` (`image_picker` gallery pick, base64 `encode` with the 500 KB limit / `decode`), `AddressService` (users/{uid}/addresses: `watchAddresses` oldest first, `seedFromProfileIfNeeded`, `addAddress`, `updateAddress`, `deleteAddress`). `ProfileService` also has `updateDefaultPaymentMethod` and `deleteAllUserData` (orders + addresses in batches of 400, then the user doc). `AuthService` has the account operations: `needsRecentLogin` (last sign-in older than 5 min), `reauthenticate(password)`, `changePassword(current, new)`, `deleteCurrentUser()` (throws `RecentLoginRequired`); all reauthenticate with `EmailAuthProvider.credential(email: currentUser.email, …)`: the Auth user's email IS the hidden pseudo email. Errors become `AuthFailure(AuthService.messageFor(code))` (wrong password → "Current password is incorrect" / "Incorrect password").
- **Order status**: stored in the order (`status` new / processing / delivered / cancelled + `statusUpdatedAt`); set to new by the user app, changed only by admins. Ongoing / History and the Track Order timeline follow it (no time rule). Track Order still uses `package:clock` for the minutes inside "processing" and the remaining minutes.
- **Track Order services** (no platform / network call happens at construction): `RouteService` (OSRM road route, 10 s timeout, `RouteFailure(offline | server)`, `parseOsrm` static), `LocationService` (geolocator: services on? → permission (asks once) → position, 10 s timeout; returns `LocationResult(ok | serviceDisabled | denied | deniedForever | error)`), `LauncherService` (url_launcher `tel:`). `TrackOrderBinding` registers them + `OrderService` + `TrackOrderController`; `OrderBinding` also registers `LocationService` (Pay & Confirm saves the delivery location).
- **Permissions**: Android `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` and a `<queries>` `DIAL` / `tel` intent (AndroidManifest.xml); iOS `NSLocationWhenInUseUsageDescription` (+ `NSPhotoLibraryUsageDescription`) in Info.plist.
- **Cart**: in memory only (`CartController.items`, `RxList<CartItem>`). **TEMPORARY seed:** `AppBinding` starts the cart with `DemoCart.items()` (`lib/data/demo_cart.dart`, 2 x "Noodle Ex", Rs 500, qty 3, ids `noodle-ex-1` / `noodle-ex-2`) so the Cart screen matches Figma. Remove the seed (pass nothing) once real ordering exists. Not persisted to Firestore yet.
- `AuthService` reads `FirebaseAuth.instance` / `FirebaseFirestore.instance` through getters, so building it never touches Firebase (keeps widget tests Firebase-free).
- Theme: `AppTheme.light` (`fontFamily: 'Poppins'`, teal primary, white background).
- Fonts: Poppins bundled in `assets/fonts/` (Regular 400, Medium 500, SemiBold 600, Bold 700), registered as family `Poppins` in pubspec. `Prompt-Medium.ttf` registered as family `Prompt` (500), used for product name + price only. `Sen-Variable.ttf` (Google Fonts variable font, wght axis 400–800) registered as family `Sen` with a single asset entry (no `weight:`); every Sen style sets both `fontWeight` and `fontVariations: [FontVariation('wght', n)]`. Sen is used only for the add-to-cart sheet price (400) and ADD TO CART (700). `Lato-Regular.ttf` registered as family `Lato` (400 only), for the text inside the Add Delivery Address boxes only. No runtime font download, so the app works offline.

### Packages
| Package | Version | Use |
|---|---|---|
| get | ^4.7.3 | State, DI, routing |
| firebase_core | ^5.2.0 | Firebase init (`lib/firebase_options.dart` from flutterfire) |
| firebase_auth | ^7.1.0 | Phone+password login via pseudo email |
| cloud_firestore | ^7.2.0 | `users/{uid}` (profile + base64 photo), `users/{uid}/orders` |
| flutter_svg | ^2.4.0 | SVG icons (when added) |
| image_picker | ^1.2.4 | Profile photo from the gallery (Android: no extra permission; iOS: `NSPhotoLibraryUsageDescription` in `ios/Runner/Info.plist`) |
| clock | ^1.1.3 | `clock.now()` for order status (fakeable in tests) |
| flutter_map | ^8.3.2 | Track Order map (CARTO light raster tiles, polylines, markers, RichAttributionWidget) |
| latlong2 | ^0.10.1 | `LatLng`, distances (route interpolation) |
| geolocator | ^14.1.2 | device location + permission (Pay & Confirm, Track Order) |
| http | ^1.6.0 | OSRM route request |
| url_launcher | ^6.3.3 | call the courier (`tel:`) |
| shared_preferences | ^2.5.5 | admin `lastSeenNotificationsAt` (Notifications red dot), device-local only |

## 2. Folders
```
lib/
  main.dart                       Firebase init, initial route, GetMaterialApp
  firebase_options.dart           generated by flutterfire (do not edit)
  app/routes/app_routes.dart      route name constants
  app/routes/app_pages.dart       GetPage list
  app/routes/category_products_route.dart  CategoryProductsRoute: the one helper that opens Category Products and parses its argument (String or {category, selectedProductId})
  app/routes/role_router.dart     RoleRouter: homeFor(role) (admin → /admin, else /home), initialRoute(auth) for app start
  app/middlewares/role_middleware.dart  AdminMiddleware (admin shell), UserOnlyMiddleware (user routes)
  app/bindings/admin_shell_binding.dart  MenuService + OrderService + AdminShellController + AdminDashboardController
  controllers/admin_shell_controller.dart  tab index, openFromDrawer(route), logOut (confirm)
  controllers/admin_dashboard_controller.dart  live counts + new orders (collectionGroup) + Running / Request counts and sheet rows (all real), seedSampleData (one-time seed + banner state), cancelOrder, viewOrder, index-error handling
  views/admin_shell/admin_shell_view.dart  AdminShellView: outer Scaffold (bottom nav) + inner Scaffold (drawer) + IndexedStack of 4 tabs (Profile = AdminProfileView)
  views/admin_shell/admin_drawer.dart  AdminDrawer (gradient side drawer)
  views/admin_dashboard/admin_dashboard_view.dart  AdminDashboardView (Figma "Home")
  controllers/admin_categories_controller.dart  Categories tab: live categories + counts, search, add / rename (CategoryNameDialog), delete (only empty)
  controllers/admin_category_products_controller.dart  admin products of one category, search, openAdd / openEdit
  controllers/add_new_menu_controller.dart  Add New Menu / Edit Menu: photo, category picker, validation, save / delete
  app/bindings/admin_category_products_binding.dart, add_new_menu_binding.dart  MenuService (+ PhotoService) + controller
  views/admin_categories/admin_categories_view.dart  AdminCategoriesView (Figma "Categories" admin, shell tab)
  views/admin_category_products/admin_category_products_view.dart  AdminCategoryProductsView (Figma "Categories / Pizza" admin)
  views/add_new_menu/add_new_menu_view.dart  AddNewMenuView (Figma "Add New Menu" / Edit Menu)
  widgets/square_icon_button.dart  SquareIconButton (admin 40 x 40 r8 icon button: menu, greenplus)
  widgets/admin_category_card.dart  AdminCategoryCard
  widgets/category_name_dialog.dart  CategoryNameDialog ("Adding New Category" / Rename)
  widgets/menu_photo_box.dart     MenuPhotoBox (dashed Upload Photo box / picked image + Change chip)
  widgets/select_field.dart       SelectField (dropdown-look field opening a picker)
  utils/app_snackbars.dart        AppSnackbars.info / error (bottom snackbars)
  utils/firestore_writes.dart     FirestoreWrites.fireAndReport (THE admin write pattern) + messageFor
  services/write_sync_log.dart    debugLogWriteSync (debug: "synced to server" / "still pending" after 15 s)
  test/admin_menu_test.dart       category validation, discount maths, admin Categories / dialog / products / Add + Edit Menu flows and Figma positions, user discounts, no overflow
  views/admin_placeholder/admin_placeholder_view.dart  AdminPlaceholderView (back + title + "Coming soon" + optional footer): kept for future placeholder screens, currently unused
  views/admin_dashboard/orders_sheet.dart  OrdersSheet (Running Orders / Order Requests bottom sheet)
  views/admin_notifications/admin_notifications_view.dart  AdminNotificationsView (Figma "Notification")
  views/admin_reviews/admin_reviews_view.dart  AdminReviewsView (Figma "Review Screen", drawer "Feedbacks")
  controllers/admin_notifications_controller.dart  orders + reviews streams → AdminNotification list, markSeen on open
  controllers/admin_reviews_controller.dart  reviews stream (Firestore only), delete review
  app/bindings/admin_feedback_bindings.dart  AdminNotificationsBinding, AdminReviewsBinding
  models/review_model.dart        ReviewModel (reviews/{id})
  models/admin_notification.dart  AdminNotification + build(orders, reviews, now) (newest first, max 50)
  services/review_service.dart    ReviewService (watchReviews, deleteReview)
  services/notification_seen_service.dart  NotificationSeenService (lastSeenNotificationsAt in shared_preferences)
  widgets/small_stat_card.dart    SmallStatCard (RUNNING ORDERS / ORDER REQUEST)
  widgets/thumb_image.dart        ThumbImage (AppImage clipped, or the grey #98A8B8 Figma placeholder)
  test/admin_activity_test.dart   relative time, notification building, small stats, Running Orders sheet actions, Notifications, Reviews, Figma positions, no overflow
  views/admin_orders/admin_orders_view.dart  AdminOrdersView (Figma "Orders", shell Orders tab)
  views/admin_order_summary/admin_order_summary_view.dart  AdminOrderSummaryView (Figma "Order Summary" admin)
  views/admin_deals/deals_list_view.dart  DealsListView (admin Deals)
  views/create_deal/create_deal_view.dart  CreateDealView (Figma "Create a Deal" / Edit Deal)
  controllers/admin_orders_controller.dart  OrderPeriod + filterByPeriod
  controllers/admin_order_summary_controller.dart  live order, customer line, Accept / Cancel / Deliver
  controllers/admin_order_actions.dart  AdminOrderActions: allowed transitions + confirm + write (Dashboard + Order Summary)
  controllers/admin_deals_controller.dart, deal_form_controller.dart  Deals list (switch) / Create-Edit Deal
  app/bindings/admin_order_summary_binding.dart, admin_deals_binding.dart (AdminDealsBinding + DealFormBinding)
  services/seed_service.dart      SeedService: writes SeedData to Firestore (meta/seed version check, fixed seed_ ids, set merge, idempotent; injectable FirebaseFirestore for tests)
  data/seed_data.dart             SeedData: the Figma example data (legacy + seeded menu, deal, 6 sample customers, 17 orders, 6 reviews), dated relative to the seed time
  controllers/admin_profile_controller.dart  admin Profile tab: live users/{uid} + reviews, ratingText (average), directions, edit, reviews
  views/admin_profile/admin_profile_view.dart  AdminProfileView (Figma "Supplier profile")
  controllers/admin_edit_profile_controller.dart  admin Edit Profile: prefill, pickPhoto (saved on Update), save() (updateAdminProfile, not awaited)
  views/admin_edit_profile/admin_edit_profile_view.dart  AdminEditProfileView (Figma "Edit Profile" with Business Name)
  app/bindings/admin_edit_profile_binding.dart  ProfileService + PhotoService + AdminEditProfileController
  test/admin_profile_test.dart    rating average / double ratings, formatters, directions URL, Profile tab + Edit Profile Figma positions, read-only phone, validation, non-blocking Update, seed v2 defaults, no overflow
  test/seed_service_test.dart     SeedService on fake_cloud_firestore: counts, meta/seed, idempotency, fixed ids, Figma values, existing menu, re-seed, real users untouched
  test/no_sample_fallback_test.dart  fails if in-memory sample fallback code comes back into lib/
  utils/menu_photo_picker.dart    MenuPhotoPicker.pick (menu + deal photos: 600 wide, JPEG 70, 700 KB)
  test/admin_orders_deals_test.dart  status transitions, period filters, seeded data (seedFakes), deal pricing, Orders / Order Summary / Deals / Create a Deal / Home deals flows, Figma positions, no overflow
  test/admin_account_test.dart   admin Edit Profile without the address block, drawer photo, role guards both ways, no overflow
  widgets/app_image.dart          AppImage (base64 → asset → grey fastfood box)
  widgets/stat_card.dart          StatCard (Dashboard counts)
  widgets/admin_order_card.dart   AdminOrderCard (new order + Cancel / View Order)
  widgets/coming_soon_body.dart   ComingSoonBody (placeholder tabs / screens; optional footer)
  services/menu_service.dart      MenuService: categories / products / deals streams, admin CRUD (seeding moved to SeedService)
  data/demo_cart.dart             DemoCart.items(): TEMPORARY cart seed
  models/deal_model.dart          DealModel
  utils/firestore_errors.dart     FirestoreErrors.indexLink (console link of a "requires an index" error)
  widgets/segmented_toggle.dart   SegmentedToggle (Sign Up "User" | "Admin")
  widgets/animated_form_section.dart  AnimatedFormSection (AnimatedSize that is safe inside AuthScaffold's IntrinsicHeight)
  app/bindings/app_binding.dart   initialBinding: AuthBinding + permanent CartController (seeded)
  app/bindings/auth_binding.dart  AuthService + AuthController
  app/bindings/home_binding.dart  MenuService + HomeController
  app/bindings/categories_binding.dart  MenuService + CategoriesController
  app/bindings/category_products_binding.dart  MenuService + CategoryProductsController
  models/user_model.dart          UserModel (toMap / fromMap)
  models/category_model.dart      CategoryModel (id, name, image)
  models/product_model.dart       ProductModel (id, name, price, image)
  models/cart_item_model.dart     CartItem (id, name, price, image, quantity; immutable, copyWith, toMap / fromMap)
  services/auth_service.dart      AuthService + AuthFailure
  services/profile_service.dart   users/{uid}: watchUser, updateProfile, updatePhoto
  services/order_service.dart     users/{uid}/orders: saveOrder, watchOrders
  services/photo_service.dart     image_picker gallery pick + base64 encode (500 KB limit) / decode
  models/order_model.dart         OrderModel + OrderItem + OrderStatus (toMap / fromMap, fromCart, status, isOngoing, split by status)
  controllers/profile_controller.dart  live user + orders → ongoing / history by status, tabIndex, reOrder, openSettings (→ Settings screen), openEditProfile
  controllers/edit_profile_controller.dart  prefilled fields, saveProfile (validate + update), pickPhoto / choosePhotoFromGallery / removePhoto
  app/bindings/edit_profile_binding.dart  ProfileService + PhotoService + EditProfileController
  utils/formatters.dart           Formatters.rupees ("Rs 1,500"), Formatters.date ("dd-MM-yyyy")
  utils/tracking.dart             Tracking: stepFor(status, statusUpdatedAt, now), remainingMins, courierFraction, orderedAtText, pointAlong (pure, unit-tested)
  services/route_service.dart     OSRM road route + parseOsrm
  services/location_service.dart  geolocator wrapper (LocationResult)
  services/launcher_service.dart  url_launcher tel:
  controllers/track_order_controller.dart  map data, courier (live / simulated), ETA, timeline, camera fit, call
  app/bindings/track_order_binding.dart  services + TrackOrderController
  views/track_order/track_order_view.dart  TrackOrderView (map + draggable sheet)
  widgets/map_markers.dart        CanteenMarker, DeliveryMarker (pulsing), CourierMarker
  models/address_model.dart       AddressModel (type uppercase, displayText, fromUser, toFields / toMap / fromMap)
  services/address_service.dart   users/{uid}/addresses: watch, seed HOME once, add, update, delete
  controllers/settings_controller.dart  Settings rows, Log Out, Delete Account (reauth flow)
  controllers/password_manager_controller.dart  change password, Forgot Password dialog
  controllers/address_controller.dart  live address list, seed HOME, edit, delete
  controllers/add_new_address_controller.dart  add / edit form (argument = AddressModel)
  app/bindings/settings_binding.dart  Settings, PasswordManager, Address, AddNewAddress bindings
  views/settings/settings_view.dart, password_manager_view.dart, address_view.dart, add_new_address_view.dart
  widgets/settings_row.dart, address_card.dart, app_dialogs.dart (confirm / info / password), bottom_button_bar.dart
  controllers/auth_controller.dart  Sign In + Sign Up logic (account type toggle, admin code field, role-based navigation)
  controllers/home_controller.dart  live header user (incl. photo), greeting, lists, bottom-nav index, showHomeTab / showCartTab, open categories / category products
  controllers/categories_controller.dart  grid items, live search, openCategory
  controllers/category_products_controller.dart  products for Get.arguments, live search, sheet (selectedProduct, quantity, total, addToCart)
  controllers/cart_controller.dart  RxList<CartItem>, add/merge, increment, decrement (min 1), remove, clear, totals, proceedToOrder
  controllers/order_controller.dart  order id, summary lines + total, formatRs, address / instructions (prefill + sync), continueToPayment, payAndConfirm, placeOrder (clears cart)
  controllers/payment_controller.dart  PERMANENT: selected method, saved card (last 4 only), Add Card form + save/clear, backToHome
  models/payment_models.dart      PaymentMethod enum, SavedCard (holderName, last4, expiry; no toMap)
  app/bindings/order_binding.dart  OrderController (Order Summary, Add Delivery Address, Payment Methods)
  views/sign_in/sign_in_view.dart SignInView
  views/sign_up/sign_up_view.dart SignUpView
  views/home/home_view.dart       HomeView: IndexedStack of tabs (HomeContent, CartView, Profile) + CustomBottomNavBar
  views/home/home_content.dart    Home tab (header, categories, Most Popular grid)
  views/profile/profile_view.dart ProfileView ("User profile", Profile tab of HomeView)
  views/edit_profile/edit_profile_view.dart  EditProfileView ("Edit Profile")
  views/categories/categories_view.dart     CategoriesView
  views/category_products/category_products_view.dart  CategoryProductsView ("Categories / Pizza")
  views/category_products/add_to_cart_sheet.dart       AddToCartSheet (sliding bottom panel)
  views/cart/cart_view.dart       CartView ("Cart", shown as the Cart tab)
  views/order_summary/order_summary_view.dart  OrderSummaryView ("Order Summary")
  views/add_delivery_address/add_delivery_address_view.dart  AddDeliveryAddressView ("Add Delivery Address")
  views/payment_methods/payment_methods_view.dart  PaymentMethodsView ("Payment methods")
  views/add_card/add_card_view.dart  AddCardView ("Add Card")
  views/payment_successful/payment_successful_view.dart  PaymentSuccessfulView ("Payment Successfull")
  widgets/                        reusable widgets (see §5)
  utils/                          colors, text styles, sizes, assets, icons, strings, constants (AppConstants: deliveryCharges, order id range), validators (incl. card), input_formatters (card number / expiry / CVV), theme
assets/images/                    logo, pizza / burger / shwarma / rolls (category items), bigpizza (every ProductCard: Home Most Popular + Category Products), noodles (cart), congratulations (Payment Successful, 222 x 208) .png (no user_avatar.png yet)
assets/icons/                     Figma PNG exports: apple, bin, card, cart, google, home, minus, notification, paypal, pencil, plus, profile, search, setting (see §3 Icons)
assets/fonts/                     Poppins-Regular/Medium/SemiBold/Bold.ttf, Prompt-Medium.ttf, Sen-Variable.ttf (variable, wght 400–800), Lato-Regular.ttf
test/flutter_test_config.dart     loads Poppins, Prompt, Roboto for realistic text metrics in tests
test/helpers/fakes.dart           FakeAuthService + in-memory FakeProfileService / FakeOrderService / FakePhotoService, FakeMenuService (seeded menu; `registerFakeAuth(emptyMenu: true)` for seed tests), FakeOrderService admin methods (watchAllOrders, updateStatus, watchAllError), registerFakeAuth() (registers all fakes; also in `fakes`), finishOngoingOrders(), useScreen(), sizes figmaFrame (375 x 812), largePhone (411 x 891), smallPhone (360 x 640)
test/profile_logic_test.dart      ongoing / history split (boundary, pending createdAt, custom mins, order kept), order mapping (fromCart, toMap keys, no card data, fromMap round trip, OrderController.buildOrder), formatters, optional email, 500 KB photo limit, UserModel email / photo
test/settings_logic_test.dart     password validators, AddressModel mapping (fromUser, displayText, uppercase type, toMap / fromMap), default payment method (parse, preselect rules), UserModel defaultPaymentMethod
test/home_navigation_test.dart    CategoryProductsRoute arguments (build / parse), ProductModel.category, popular ids in Pizza, Home card tap / "+" (sheet preselected), ripple r8, Categories still plain String
test/track_logic_test.dart        stepFor / remainingMins / elapsed, courier fraction, orderedAt formatting, pointAlong (by length, clamps), OSRM URL + JSON parsing + HTTP failures (MockClient), order delivery / courier fields
test/track_flow_test.dart         entry (Ongoing opens, History doesn't), Figma positions collapsed + expanded, timeline states / colours, courier bar + call, real order (saved delivery point, live courier, 30 s refresh), Pay & Confirm saves / omits the location, OSRM offline / server fallback, permission dialogs, no overflow at both sizes
test/settings_flow_test.dart      Figma positions (Settings, Payment settings mode, Password Manager, Address, Add New Address), Log Out, Delete Account (recent / old login, wrong password, requires-recent-login retry), default method saved + preselected, password change (validation, wrong current, success), Forgot dialog, address seed / delete / edit / add, no overflow at both sizes (keyboard + errors)
test/profile_flow_test.dart       Figma positions (Profile header / tabs / cards, Edit Profile), ongoing → history after 2 min, Re-Order, back, Pay & Confirm saves the order + shows as Ongoing, save failure keeps the cart, Edit Profile prefill / validation / save (Profile + Home update), photo choose (spinner) / remove / too large, Home photo, no overflow at both sizes
test/widget_test.dart             Figma positions (Sign In/Up), validation, keyboard overflow, navigation
test/home_categories_test.dart    Figma positions (Home/Categories), search, nav, logout, no-overflow at 375x812 + 360x640 for 4 screens
test/cart_category_products_test.dart  Figma positions (Category Products, sheet, Cart), sheet quantity + add to cart, cart actions, navigation, cart persistence, no-overflow at both sizes
test/order_controller_test.dart   formatRs, order id, total (live with cart), formatAddress, address + instructions prefill and sync, empty-address validation
test/order_flow_test.dart         Figma positions (Order Summary, Add Delivery Address), flow Cart → Summary → Address → Payment Methods, error, back keeps order id, empty-cart snackbar, no overflow at both sizes (many items; keyboard open)
test/payment_logic_test.dart      card formatters (number, expiry, CVV), card validators (incl. expiry month / past), PaymentController security (only last 4 kept, form wiped, masked toString), selection
test/payment_flow_test.dart       Figma positions (Payment Methods, Add Card, Payment Successful), Add Card alignment at 375 x 812 / 411 x 891 / 360 x 640 (equal 40 margins, label 8 in + 6 above, 16 rhythm, hint centred + 14 in, title 20 after the button), no-selection snackbar, selection UI, add card → saved + selected, Change, close wipes form, pay → success, Back To Home + system back → Home, no overflow at both sizes (saved card; keyboard + errors; success scrolled)
test/fonts_test.dart              FontManifest has Sen (1 variable asset) + Lato 400; Sen wght variations; delivery box text style
test/cart_controller_test.dart    CartController add/merge, increment, decrement (min 1), remove, totals, seed
test/auth_logic_test.dart         phone → pseudo email, validators
docs/SPEC.md                      this file
```

## 3. Design tokens (Figma Dev Mode, frame 375 x 812)
### Colors (`AppColors`)
| Token | Value | Use |
|---|---|---|
| `primary` | #008C8C | buttons, links, focused field border |
| `accent` | #F5B800 | Home user name, active Home tab tint (`navActive`, `navActiveHome`) |
| `navActiveCart` / `navActiveProfile` | #008C8C | active Cart / Profile tab tint (Figma Cart frame) |
| `sheetBackground` | #EEF2F6 | add-to-cart sheet panel |
| `sheetTotal` | #181C2E | sheet total price |
| `quantityButtonOnPrimary` | #FFFFFF at 25% | − / + circles inside the teal quantity pill |
| `cartCardBorder` | #E5E5E5 | cart item card border |
| `cartPrice` | #1E4FA3 | cart item unit price |
| `deliveryBoxText` | #1D1D1D | text inside the Add Delivery Address boxes |
| `bottomPanel` | #F3F3F3 | fixed bottom panel (Order Summary, Add Delivery Address) |
| `orderRowBorder` | #E5E5E5 (= `cartCardBorder`) | Order Summary row border |
| `paymentBorder` | #F0F0F0 | Payment Methods card row / options group border (teal when the card is selected) |
| `paymentDivider` | #EEEEEE | dividers between the options group rows |
| `paymentText` | #6B6B6B | payment option text |
| `paymentShadow` | #000000 at 5% | card row / group shadow (blur 8, offset 0,2) |
| `closeButtonBackground` / `closeIcon` | #EEEEEE / #000000 | Add Card close button |
| `successTitle` / `successSubtitle` | #181C2E / #A0A5BA | Payment Successful texts |
| `profileListBackground` | #F5F5F5 | Profile order list area |
| `tabDivider` | #EEEEEE | line under the Ongoing / History tabs |
| `orderCardShadow` | #000000 at 6% | Profile order card shadow (blur 8, offset 0,2) |
| `avatarSavingOverlay` | #000000 at 40% (assumed) | veil + spinner over the avatar while the photo saves |
| `settingsDivider` / `passwordFieldBorder` | #E0E0E0 | Settings row dividers / Password Manager field border |
| `trackDark` / `trackGrey` / `trackItemName` | #181C2E / #A0A5BA / #646982 | Track Order texts, back button |
| `routeOrange` / `routeYellow` | #FF7622 / #FFC529 | route (4px on 7px), courier, call button, timeline done / delivery marker |
| `canteenPin` | #F04C3B | canteen marker |
| `stepPendingLine` / `sheetHandle` / `courierBarBorder` | #C4C4C4 / #E8E8E8 / #F0F0F0 | timeline line, sheet handle, courier bar border |
| `sheetShadow` / `callShadow` | black 8% / #FF7622 35% | sheet shadow (blur 20, 0,-4) / call button shadow (blur 16, 0,6) |
| `mapButtonShadow` / `courierShadow` | black 15% / black 20% (assumed) | recenter button / courier marker |
| `addressCard` / `addressText` | #EBEBEB / #6B6B6B | Address card fill / address text |
| `background` / `white` | #FFFFFF | screen background, field fill, button text |
| `title` / `text` | #090909 | titles, typed text, footer text |
| `label` | #8E8E8E | field labels |
| `hint` | #9AA0A6 | hint text, password eye icon, city, inactive bottom-nav item (`navInactive`), empty states |
| `fieldBorder` | #9AA0A6 | field border (enabled) |
| `error` | #D32F2F | validation errors, error snackbar (not in Figma) |
| `productName` | #292526 | product card name |
| `chevron` | #A0A5BA | "See All" chevron |
| `backButtonBorder` | #E0E0E0 | Categories back button border |
| `categoryCard` | #EBEBEB | Categories grid card |
| `shadow` | #000000 at 8% | product card + bottom nav shadow (blur 10, offset 0,±2) |
| `avatarBackground` | #E0E0E0 (assumed) | avatar fallback circle |

### Icons
Exported Figma PNGs in `assets/icons/` (constants `AppAssets.icon*`), rendered with the `AppIcon(asset, size, {color})` widget (`Image.asset`, contain, high filter quality; `color` tints with `BlendMode.srcIn` only when given).
| File | Constant | Used in | Size | Tint |
|---|---|---|---|---|
| notification.png | `iconNotification` | Home header bell (black bell + yellow dot built in) | 24 x 24 | none |
| home.png | `iconHome` | Bottom nav: Home | 24 x 24 | #F5B800 active / #9AA0A6 inactive |
| cart.png | `iconCart` | Bottom nav: Cart | 24 x 24 | #008C8C active / #9AA0A6 inactive |
| profile.png | `iconProfile` | Bottom nav: Profile | 24 x 24 | #008C8C active / #9AA0A6 inactive |
| plus.png | `iconPlus` | White glyph only (13 x 12 px, no circle). Product card add button (in 28 #008C8C circle); sheet pill + (in 24 white-25% circle); cart + (in 20 #008C8C circle, assumed) | 14 / 14 / 10 | none (already white) |
| minus.png | `iconMinus` | White glyph only (10 x 2 px). Sheet pill − (24 white-25% circle), cart − (20 #008C8C circle, assumed) | 14 / 10 | none |
| bin.png | `iconBin` | Cart item delete, 10 from card top/right (red glyph, 9 x 10 px source upscaled) | 20 x 20 | none |
| search.png | `iconSearch` | Categories search prefix, 10 from the left, 8 to the hint (teal circle built in) | 20 x 20 | none |
| card.png | `iconCard` | Payment Methods card row (yellow card), 13 from the left | 20 x 20 | none |
| paypal.png / apple.png / google.png | `iconPaypal` / `iconApple` / `iconGoogle` | Payment Methods options group (brand colours; apple black), 12 from the left | 20 x 20 | none |

Still Material (`AppIcons`, no PNG yet):
| Icon | Material | Used in |
|---|---|---|
| eye-slash / eye | `visibility_off_outlined` / `visibility_outlined` | Sign In / Sign Up password fields (20, #9AA0A6) |
| chevron right | `chevron_right` | Home "See All" (18, #A0A5BA) |
| back arrow | `arrow_back_ios_new` | Back button on Categories / Category Products / Cart (16, #008C8C) |
| avatar fallback | `person` | `UserAvatar` when the user has no photo (Home 46, Profile 92, Edit Profile 95; icon 60% of the circle, #9AA0A6 on #E0E0E0) |
| camera | `camera_alt` | Edit Profile avatar badge (14, #008C8C, in a 22 white circle) |
| logout / gallery / remove | `logout` / `photo_library_outlined` / `delete_outline` | Action sheet rows (Settings, photo options) |
| close | `close` | Add Card close button (18, black, in a 42 #EEEEEE circle) |
| check circle | `check_circle` | Payment Methods selected option (18, #008C8C, 12 from the right) |

PNG: pencil.png (`iconPencil`, Profile edit, 20 x 20, no tint) and setting.png (`iconSetting`, Profile settings, 20 x 20 in a 40 x 40 tap area, no tint).

Track Order PNGs (fixed colours, never tinted): stepdone.png / stepactive.png / steppending.png (`iconStepDone` / `iconStepActive` / `iconStepPending`, timeline 16), whitebackward.png `iconBackWhite` (16, in the dark back circle), whitephone.png `iconPhoneWhite` (18, call button). Images: restuarantImage.png `restaurantThumb` (spelling kept), RobertImage.png `courierPhoto`. Material: `location_on` (canteen pin, white 26), `my_location` (recenter, 20 #181C2E).

Settings PNGs (fixed colours, never tinted): blackfile.png `iconPaymentFile`, blacklock.png `iconLock`, location.png `iconLocation`, blackbin.png `iconDeleteAccount` (Settings rows, 20 x 20) · blackforward.png `iconForwardBlack` (Settings chevron 16) · yellowforward.png `iconForwardYellow` (Payment Methods settings-mode chevron 16) · blueedit.png `iconEditBlue` + red bin.png `iconBin` (Address card, 16) · viewpassword.png `iconViewPassword` (Password Manager eye-slash 18, shown while hidden; the Material open eye is shown once visible). Log Out uses Material `Icons.logout` (20, #090909), no PNG.

### Components (`AppSizes`)
| Item | Value |
|---|---|
| Screen padding H | 39. Fields/buttons fill the padded width (297 on 375; Figma 298, 1px accepted). Wider phones keep the padding and fields stretch. |
| Text field | 48 high, radius 8, border 1px #9AA0A6 (focused 1px #008C8C), white fill, text/hint padding 14 left/right, 15 top/bottom (18px line → 48, hint vertically centred). `OutlineInputBorder(gapPadding: 0)`: Material 3 otherwise adds the 4px gapPadding to the left inset (text would start at 18). Fixed 2026-11-26, so Sign In / Sign Up text moved 4px left to the documented 14. |
| Field label | 18px box, 9px left inset (label x 48, field x 39), 5px gap to field |
| Password icon | eye-slash, 20px, #9AA0A6, 14px from the field's right edge |
| Half fields | two `Expanded` in a Row, 16 gap (141 each at 298) |
| Button | default 48 high, radius 8, fill/border #008C8C, horizontal padding 32 (text centred vertically). Proceed to Order 46 / r4; ADD TO CART 62 / r12 |
| Top bar (`BackTitleBar`) | back button 36 x 36, r8, 1px #E0E0E0, Figma top 56 (assumed); title Poppins 500 16 centred. Order screens: 40 x 40 (`orderBackButtonSize`) |
| Bottom panel (`BottomActionPanel`) | full width, #F3F3F3, top radius 16, one button 16 from the sides, 48 high, r4, `continueButton`; height from the physical screen bottom. Default 118 with the button 20 below the panel top (Figma 714): Payment Methods, Add Card, Payment Successful. Add Delivery Address 119 / 20 (713); Order Summary 150 / 51 (713) with the Total row as `header` at 19 |
| Footer | 16px box, centred; bottom edge 63 above the physical screen bottom (`footerBottomSpacing`, includes 34px home indicator) |

### Text styles (`AppTextStyles`, all `const`)
Poppins is bundled with weights 400/500/600/700 only, so never use w100–w300. Flutter `height` = line height ÷ font size.
| Style | Use | Font | Weight | Size / line height | Color |
|---|---|---|---|---|---|
| `screenTitle` | "Sign In" / "Sign Up", centred, box 36 | Poppins | 500 | 24 / 36 (h 1.5) | #090909 |
| `fieldLabel` | label above field | Poppins | 400 | 12 / 18 (h 1.5) | #8E8E8E |
| `fieldHint` | hint, vertically centred | Poppins | 400 | 12 / 18 (h 1.5) | #9AA0A6 |
| `fieldInput` | typed text | Poppins | 400 | 12 / 18 (h 1.5) | #090909 |
| `button` | button text | Poppins | 400 | 16 / 24 (h 1.5) | #FFFFFF |
| `link` | "Forgot Password?", underlined #008C8C | Poppins | 400 | 12 / 18 (h 1.5) | #008C8C |
| `footerText` | "Don't have an account?" | Roboto* | 400 | 14 / 14 (h 1.0) | #090909 |
| `footerLink` | "Sign up" / "Sign In", underlined #008C8C | Roboto* | 400 | 14 / 14 (h 1.0) | #008C8C |
| `fieldError` | validation error (not in Figma) | Poppins | 400 | 11 | #D32F2F |
| `userName` | Home header full name | Poppins | 500 | 16 / 24 | #F5B800 |
| `userCity` | Home header city | Poppins | 400 | 12 / 18 | #9AA0A6 |
| `greeting` | "Hey Steve, " | Poppins | 400 | 14 / 21 | #090909 |
| `greetingBold` | "Good Afternoon!" | Poppins | 600 | 14 / 21 | #090909 |
| `sectionTitle` | "Categories" header, Categories screen title | Poppins | 500 | 16 / 24 | #090909 |
| `sectionTitleTight` | "Most Popular" | Poppins | 500 | 16 / 16 (h 1.0) | #090909 |
| `seeAll` | "See All" | Poppins | 400 | 14 / 21 | #090909 |
| `categoryLabel` | category name, centred, box 76 x 21 | Poppins | 400 | 14 / 21 | #090909 |
| `productName` | product card name, max 2 lines, box 36 | **Prompt** | 500 | 12 / 18 (h 1.5) | #292526 |
| `productPrice` | "Rs 500" | **Prompt** | 500 | 16 / 16 (h 1.0) | #008C8C |
| `navLabel` | bottom-nav label (color per state) | Poppins | 400 | 10 | #F5B800 active / #9AA0A6 inactive |
| `searchHint` | "Search Your Favorite here" | Poppins | 400 | 10 / 15 | #9AA0A6 |
| `searchInput` | typed search text (assumed) | Poppins | 400 | 12 / 18 | #090909 |
| `emptyState` | "No category found", "No product found", "Your cart is empty" | Poppins | 400 | 14 / 21 | #9AA0A6 |
| `sheetTotal` | sheet total "Rs 500", in a 34-high box | **Sen**\*\* (wght 400) | 400 | 28 / 28 (h 1.0) | #181C2E |
| `sheetQuantity` | quantity in the teal pill | Poppins | 600 | 14 / 21 | #FFFFFF |
| `addToCart` | "ADD TO CART", letter spacing 0.5 | **Sen**\*\* (wght 700) | 700 | 14 / 21 | #FFFFFF |
| `cartItemName` | cart item name | Poppins | 500 | 15 / 22.5 | #090909 |
| `cartItemPrice` | cart unit price "Rs 500" | Poppins | 600 | 10 / 15 | #1E4FA3 |
| `cartQuantity` | cart item quantity | Poppins | 500 | 16 / 24 | #090909 |
| `addMoreFood` | "Add More Food", no underline | Poppins | 500 | 14 / 21 | #008C8C |
| `proceedButton` | "Proceed to Order" | Poppins | 500 | 16 / 24 | #FFFFFF |
| `deliveryBoxText` | text inside both Add Delivery Address boxes (address + Delivery Instructions; Delivery Instructions uses `TextAlign.justify`); inset 9 left / 10 top (`deliveryBoxPaddingLeft` / `deliveryBoxPaddingTop`), 9 right / 10 bottom (assumed) | **Lato** | 400 | 12 / 16.8 (h 1.4), letter spacing 0.12 | #1D1D1D |
| `orderIdLabel` / `orderIdValue` | "Order ID " + "#1947034" (one RichText) | Poppins | 400 | 12 / 18 | #090909 / #F5B800 |
| `orderItemName` | Order Summary row label | Poppins | 400 | 14 / 21 | #090909 |
| `orderItemAmount` | Order Summary row amount | Poppins | 600 | 11 / 16.5 | #9AA0A6 |
| `orderTotal` | panel "Total" + amount | Poppins | 600 | 18 / 27 | #008C8C |
| `continueButton` (= `proceedButton`) | "Continue" | Poppins | 500 | 16 / 24 | #FFFFFF |
| `appBarTitleLeft` | "Add Delivery Address" app-bar title, left-aligned | Poppins | 400 | 16 / 24 | #090909 |
| `deliveryLabel` (= `cardFieldLabel`) | "Add Delivery Address" / "Delivery Instructions" box labels; Add Card field labels | Poppins | 400 | 12 / 18 | #9AA0A6 |
| `paymentHeading` | "Credit & Debit Card" / "More Payment Options" | Poppins | 400 | 16 / 24 | #090909 |
| `paymentOption` / `paymentOptionSelected` | option text ("Add Card", "Card **** 1234", "Paypal", ...) / selected group row | Poppins | 400 | 12 / 18 | #6B6B6B / #008C8C |
| `changeLink` (= `paymentOptionSelected`) | "Change" on the saved card, no underline | Poppins | 400 | 12 / 18 | #008C8C |
| `successTitle` | "Congratulations!" | **Sen** (wght 700) | 700 | 22 / 33 (h 1.5, assumed) | #181C2E |
| `successSubtitle` | "You successfully made a payment,\nenjoy our service!" | **Sen** (wght 400) | 400 | 13 / 19.5 (h 1.5) | #A0A5BA |
| `profileName` | Profile header name | Poppins | 500 | 16 / 24 | #008C8C |
| `profileDetail` | Profile email, phone | **Lato** | 400 | 11 / 16.5 (h 1.5, assumed) | #090909 |
| `profileAddress` | Profile address (max 2 lines) | **Lato** | 400 | 10 / 15 (h 1.5, assumed) | #9AA0A6 |
| `tabActive` / `tabInactive` | "Ongoing" / "History" | Poppins | 500 | 12 / 18 | #008C8C / #9AA0A6 |
| `orderCardIdLabel` / `orderCardIdValue` | "Order ID " + "#1947034" | Poppins | 400 | 14 / 21 | #090909 / #F5B800 |
| `orderCardMeta` | date, "Expected Delivery:", "Items", "Total Amount:" | Poppins | 400 | 11 / 16.5 | #9AA0A6 |
| `orderCardValue` | "20 Mins", item count, "Rs 3,100" | Poppins | 500 | 11 / 16.5 | #090909 |
| `reorderButton` | "Re-Order" | Poppins | 600 | 11 / 16.5 | #FFFFFF |
| `sheetAction` / `sheetActionDestructive` | action sheet rows (assumed) | Poppins | 500 | 14 / 21 | #090909 / #D32F2F |
| `readOnlyInput` | Edit Profile phone (read-only) | Poppins | 400 | 12 / 18 | #9AA0A6 |
| `helperText` | "Phone number can't be changed" | Poppins | 400 | 10 / 12 (h 1.2, assumed) | #9AA0A6 |
| `updateButton` (= `proceedButton`) | "Update" | Poppins | 500 | 16 / 24 | #FFFFFF |
| `stButton` | "Proceed to Payment", "Update Password", "Add New Address", "Save" | Poppins | 500 | 14 / 21 | #FFFFFF |
| `settingsRow` | Settings row labels | Poppins | 500 | 12 / 18 | #090909 |
| `passwordLabel` | Password Manager labels | Poppins | 400 | 12 / 12 (h 1.0) | #090909 |
| `forgotSmall` | "Forgot Password?" (Password Manager), underlined | Poppins | 400 | 10 / 15 | #008C8C |
| `addressType` | "HOME" / "WORK" | Poppins | 500 | 10 / 15 | #090909 |
| `addressText` | address card text (max 3 lines) | Poppins | 400 | 10 / 15 (h 1.5) | #6B6B6B |
| `addressFieldLabel` | Add New Address labels | Poppins | 400 | 10 / 12 (h 1.2, assumed) | #9AA0A6 |
| `dialogTitle` / `dialogBody` / `dialogAction(Destructive)` | AppDialogs (assumed) | Poppins | 500 / 400 / 500 | 16 / 12 / 14 | #090909 / #090909 / #008C8C (red) |
| `trackTitle` | "Track Order" | **Sen** (wght 400) | 400 | 17 | #181C2E |
| `trackCanteen` / `trackOrdered` | canteen name / "Ordered At …" | **Sen** 400 | 400 | 18 / 14 | #181C2E / #A0A5BA |
| `trackItemQty` + `trackItemName` | "2x" + " Burger" | **Sen** 700 / 400 | 700 / 400 | 13 | #181C2E / #646982 |
| `trackRemaining` / `trackEtaLabel` | "18 min" / "ESTIMATED DELIVERY TIME" (spacing 0.5) | **Sen** 700 / 400 | 700 / 400 | 30 / 14 | #181C2E / #A0A5BA |
| `trackStepDone` / `trackStepPending` | timeline texts | **Sen** 400 | 400 | 13 | #FF7622 / #A0A5BA |
| `trackCourierName` / `trackCourierRole` | "Robert F." / "Courier" | **Sen** 700 / 400 | 700 / 400 | 18 / 14 | #181C2E / #A0A5BA |

All Track Order text is Sen (variable font: every style sets fontWeight + the matching `wght` FontVariation); line heights are the font default (assumed).

\* Figma uses Helvetica, which Android doesn't have. `AppTextStyles.footerFontFamily = 'Roboto'` is the Android system sans; iOS falls back to its system sans.

\*\* Sen is a variable font (`assets/fonts/Sen-Variable.ttf`, family `Sen`, `AppTextStyles.senFontFamily`). The weight comes from `fontVariations: [FontVariation('wght', 400 | 700)]`; `fontWeight` is set to the same value so fallback fonts and semantics match.

### Layout: Sign In (Figma tops are absolute and include the 44px status bar; in SafeArea use top − 44)
| Element | Figma top | Size | Gap before (AppSizes) |
|---|---|---|---|
| Title | 60 | 81 x 36 | 16 from SafeArea (`authTitleTop`) |
| Logo (logo.png), centred | 139 | 117 x 106 | 43 (`signInTitleToLogo`) |
| "Phone Number" label | 304 | 18 | 59 (`signInLogoToPhone`) |
| Phone field | 327 | 48 | 5 (`labelToFieldGap`) |
| "Password" label | 380 | 18 | 5 (`signInFieldToLabel`) |
| Password field | 403 | 48 | 5 |
| "Forgot Password?" (right-aligned to field) | 459 | 18 | 8 (`signInFieldToForgot`) |
| Sign In button | 507 | 48 | 30 (`signInForgotToButton`) |
| Footer "Don't have an account? Sign up" | 733 | 16 | Spacer (min 24); 63 to frame bottom |

### Layout: Sign Up
Account-type toggle (added in task 20, not in the Figma frame): `SegmentedToggle` 12 under the title (`signUpTitleToToggle`, assumed; top 108), full padded width, 40 high, border 1 #E0E0E0 (`AppColors.toggleBorder`), radius 8, padding 3 (from the outer edge), two segments "User" | "Admin". Selected = #008C8C pill radius 6, `toggleSelected` (Poppins 500 14 white); unselected = `toggleUnselected` (Poppins 400 14 #090909). The pill slides and the text style changes in 200 ms (`accountToggleDuration`). Default "User". 16 below (`signUpToggleToFirstLabel`). Everything from Full Name down is therefore 25 lower than the Figma tops below (`signUpToggleShift`); the footer stays at 733 on 375 x 812.

- **User** (default): exactly the table below (Full Name, Phone, Address, City/State, Zip/Country, Password).
- **Admin**: Full Name, Phone Number, Password (14 below Phone), then 14 + "Admin Access Code" (`CustomTextField`, obscured with the eye toggle, hint "Enter admin code", required). The address block is hidden. Both blocks switch inside an `AnimatedFormSection` (AnimatedSize 200 ms). Hidden fields leave the tree, so their validators don't run.
- Button "Sign Up" and the footer are the same in both modes.

| Element | Figma top | Gap before (AppSizes) |
|---|---|---|
| Title | 60 | 16 (`authTitleTop`) |
| "Full Name" label / field (hint `Steve Harvey`) | 139 / 162 | 43 (`signUpTitleToFirstLabel`) / 5 |
| "Phone Number" label / field (hint `+923000 0000000`) | 224 / 247 | 14 (`signUpFieldToLabel`) / 5 |
| "Address" label / field (hint `Address Line 1`) | 309 / 332 | 14 / 5 |
| City \| State row (hints only) | 388 | 8 (`signUpFieldToRow`) |
| Zip Code \| Country row | 444 | 8 (`signUpRowToRow`) |
| "Password" label / field (hint `****************`) | 507 / 530 | 15 (`signUpRowToPasswordLabel`) / 5 |
| Sign Up button | 634 | 56 (`signUpPasswordToButton`) |
| Footer "Already have an account? Sign In" | 733 | Spacer (min 24) |

### Layout: Home (screen padding 18)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Header row: avatar · name / city · bell | 54 (assumed) | avatar 46 circle; bell = notification.png 24 x 24 (dot included, no tint) | 10 from SafeArea (`homeHeaderTop`, assumed) |
| Avatar → name gap | | 12 (assumed, `avatarToName`) | |
| Greeting "Hey Steve, Good Afternoon!" (RichText) | 116 (assumed) | box 21 | 16 (`homeAvatarToGreeting`, assumed) |
| Categories header "Categories" · "See All" + chevron 18 #A0A5BA | 173, x 18 | 340 x 24 (fills padded width) | 36 (`homeGreetingToCategories`) |
| Category list (horizontal, scrollable) | images 214, labels 276 | item 76 wide; image 58 x 58; 4 gap; label 76 x 21 | 17 (`homeCategoriesHeaderToList`) |
| List padding / spacing | first item x 11 | 16 between items | |
| "Most Popular" | 335, x 26 | 16 high | 38 (`homeListToMostPopular`) |
| Popular grid (2 columns) | 367 (assumed) | card ~164 x 230; column gap 11, row gap 11 (assumed) | 16 (`homeMostPopularToGrid`, assumed) |
| Product card | | padding 8; image bigpizza.png, 138 high (fill width: 148 on Home with its 11 gap, 149 on Category Products with its 9 gap; contain, r8); 8 gap (assumed); name box 36; 4 gap (assumed); price row 28 (add button 28 circle #008C8C with plus.png 14 x 14) | |
| Bottom nav (fixed) | screen bottom | 70 high + home-indicator inset; home/cart/profile.png 24, 4 gap (assumed), label 10; top shadow | |

The whole Home tab scrolls (one `CustomScrollView`); the bottom nav stays fixed. Tapping "See All" opens Categories; tapping a category opens Category Products for it. Tapping a Most Popular card (anywhere, InkWell ripple radius 8) opens Category Products for `product.category` ("Pizza"), exactly like the Categories "Pizza" card; its "+" opens the same screen with the add-to-cart sheet already open on that product.

### Layout: Categories (screen padding 18)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar (`BackTitleBar`): back button (left) + "Categories" (centred) | 56 (assumed) | back 36 x 36, r8, 1px #E0E0E0, white, arrow_back_ios_new 16 #008C8C | 12 from SafeArea (`catTopBarTop`, assumed) |
| Search field | 112, x 18 | 339 x 40 (fills padded width), 1px #008C8C, r4; prefix search.png 20 x 20 (circle included), 10 from left, 8 to hint (assumed) | 20 (`catTopBarToSearch`) |
| Grid (2 columns) | first card 169, x 18 | card 157 x 114, #EBEBEB, r4, no shadow; column gap 25, row gap 16 | 17 (`catSearchToGrid`) |
| Card content | image 185, label 247 | image 58 x 58 at 16 from card top, centred; 4 gap; label 76 x 21 | |
| Empty search | centred | "No category found" (`emptyState`) | |

Search filters live, case-insensitive, on category name. Tapping a card opens Category Products with that category name.

### Layout: Category Products ("Categories / Pizza", screen padding 18, no bottom nav)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar: back (`Get.back()`) + category name (centred) | 56 (assumed) | same as Categories | 12 (`catTopBarTop`) |
| Search field | 112, x 18 | same as Categories, hint "Search Your Favorite here" | 20 (`catTopBarToSearch`) |
| Product grid (2 columns, `ProductCard`) | first row 161, x 18 | card 165 x 230 (`productCardHeight`); image 149 x 138 bigpizza.png; column gap 9, row gap 30 | 9 (`cpSearchToGrid`) |
| Grid bottom padding | | 18 (sheet closed) / 203 = 185 + 18 (sheet open) | |
| Empty search | centred | "No product found" (`emptyState`) | |

Add-to-cart sheet (`AddToCartSheet`; slides up with `AnimatedSlide`, 250 ms easeOutCubic, when a card's + is tapped; `IgnorePointer` while hidden). Positions are from the panel top:
| Element | Position | Size / style |
|---|---|---|
| Panel | full width, bottom of the physical screen (Figma top 627) | 185 high, #EEF2F6, top radius 24, no shadow |
| Total "Rs ‹price x qty›" | left 24, top 28 (Figma top 655 − panel top 627, `sheetTotalTop`) | Figma box 46 x 34: height 34 is fixed (`sheetTotalBoxHeight`), width follows the text (46 fits the Figma "$32" placeholder; "Rs 500" is wider). The 28px text (line height 1.0) is centred vertically in the box; `sheetTotal`; scales down if very long |
| Quantity pill | top 20, right 20 | 125 x 48, fully rounded, #008C8C, 12 inner padding (assumed); − and + = 24 circles of white 25% with white 14 x 14 glyphs; qty `sheetQuantity` centred; minus stops at 1 |
| ADD TO CART | top 92, left/right 24 | 62 high, r12, #008C8C, `addToCart` → `CategoryProductsController.addToCart()` |

`addToCart()` → `CartController.addItem(product, qty)` (merges the same product id), `Get.snackbar("Added to cart", "‹qty› x ‹name›")`, then clears `selectedProduct` (sheet slides down). Quantity resets to 1 each time a product is selected.

### Layout: Cart ("Cart", Cart tab of HomeView, screen padding 18)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar: back (→ Home tab) + "Cart" | 56 (assumed) | same as Categories | 12 (`catTopBarTop`) |
| Cart item cards (`CartItemCard`, ListView) | first 108, x 18 | 339 x 98, white, 1px #E5E5E5, r6, no shadow; 16 between cards | 16 (`cartTopBarToList`) |
| ↳ image | (9, 9) in card | 80 x 80, r6, cover | |
| ↳ name | (108, 14) in card | `cartItemName`, 1 line, ellipsis | |
| ↳ delete (bin.png) | 10 from top / right | 20 x 20 → `remove(id)` | |
| ↳ unit price "Rs 500" | x 108, bottom 18 | `cartItemPrice` (price x 1, not the line total) | |
| ↳ quantity row | buttons 12 from bottom / right | − 20 · 14 · qty `cartQuantity` · 14 · + 20 (row is 24 high, so it sits 10 from the bottom: `cartQtyRowBottom`) | |
| "Add More Food" | 30 below the last card, centred | `addMoreFood` → Home tab | 30 (`cartListToAddMore`) |
| "Proceed to Order" (fixed) | bottom 14 above the nav bar (Figma top 648) | 339 x 46, r4, `proceedButton` → `CartController.proceedToOrder()` → Order Summary (empty cart → "Your cart is empty" snackbar) | |
| Empty cart | centred | "Your cart is empty" (`emptyState`) + 8 (assumed) + "Add More Food"; no Proceed button | |
| Bottom nav | | Cart active #008C8C | |

### Layout: Order Summary ("Order Summary", no bottom nav)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar: back (`Get.back()`) + "Order Summary" (`sectionTitle`, centred on screen) | 52, x 25 | back 40 x 40, r8, 1px #E0E0E0; bar padded 25 on both sides | 8 from SafeArea (`osTopBarTop`) |
| "Order ID " + "#‹7 digits›" (RichText) | 115, x 27 | 18 high | 23 (`osTopBarToOrderId`) |
| Rows (`OrderSummaryRow`, ListView): one per cart item, then "Delivery Charges" | first 142, x 18 | 339 x 46, white, 1px #E5E5E5, r4; 8 between rows; label 12 from the left, amount 10 from the right, both vertically centred; bottom padding 18 (assumed) | 9 (`osOrderIdToList`) |
| ↳ label / amount | | "‹name› (‹qty›)" `orderItemName` · `formatRs(price x qty)` `orderItemAmount`; last row "Delivery Charges" · `formatRs(100)` | |
| Bottom panel (`BottomActionPanel`, height 150, buttonTop 51, Total row as header) | 662 (= 812 − 150) | full width x 150, #F3F3F3, top r16 | |
| ↳ "Total" · `formatRs(total)` | panel + 19 (681), x 16 / right 16 | `orderTotal`, row 27 high | 19 (`osPanelTotalTop`) |
| ↳ Continue → Add Delivery Address | 713 (panel + 51), x 16 | 343 x 48 (fills width − 32), r4, `continueButton` | 5 (`osPanelTotalToButton`) |

The rows scroll above the panel when there are many items; amounts and the total update live with the cart.

### Layout: Add Delivery Address ("Add Delivery Address", no bottom nav)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar: back (`Get.back()`) + title, LEFT-aligned 11 after the button, vertically centred | 60, x 24 | back 40 x 40; title `appBarTitleLeft` at x 75 | 16 from SafeArea (`adTopBarTop`) |
| Label "Add Delivery Address" | 149, x 46 | `deliveryLabel`, 18 high (7 inside the box edge) | 49 (`adTopBarToLabel`) |
| Address box (`BoxTextField`) | 171, x 39 | 297 x 80 (fills the 39-padded width; Figma 298); 1px #9AA0A6, focused #008C8C, error red, r8; `deliveryBoxText`; 3 lines visible, longer text scrolls inside | 4 (`adAddressLabelToBox`) |
| Error "Please enter a delivery address" (only when empty on Continue) | 4 below the box, x 46 | `fieldError`, 1 line; sits inside the 22 gap so nothing moves | |
| Label "Delivery Instructions" | 273, x 46 | `deliveryLabel` | 22 (`adAddressBoxToLabel`) |
| Instructions box (`BoxTextField`, `TextAlign.justify`) | 294, x 39 | 297 x 150, same border; `deliveryBoxText` | 3 (`adInstructionsLabelToBox`) |
| Bottom panel (`BottomActionPanel`, height 119 = this frame's Figma value) | 693 (= 812 − 119) | full width x 119, #F3F3F3, top r16 | |
| ↳ Continue → `OrderController.continueToPayment()` | 713 (panel + 20), x 16 | 343 x 48, r4, `continueButton` | 20 (`adPanelButtonTop`) |

The body is a `SingleChildScrollView` (bottom padding 18, assumed). With the keyboard open the body shrinks to above the keyboard and scrolls; the keyboard covers the bottom panel (it is the Scaffold's bottomNavigationBar), so there is no overflow at 375 x 812 or 360 x 640.

### Layout: Payment Methods ("Payment methods", no bottom nav, everything 24 from the sides)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar: back (`Get.back()`) + "Payment Methods" (`appBarTitleLeft`), LEFT-aligned 10 after the button | 58, x 24 | back 40 x 40, r8, 1px #E0E0E0 | 14 from SafeArea (`pmTopBarTop`) |
| "Credit & Debit Card" | 127, x 24 | `paymentHeading`, 24 high | 29 (`pmTopBarToCardHeading`) |
| Card row (`PaymentOptionBox` + `PaymentOptionRow`) | 159, x 24 | 327 x 50, white, r8, 1px #F0F0F0, shadow black 5% blur 8 (0,2); card.png 20 at 13; text at 48 | 8 (`pmCardHeadingToRow`) |
| ↳ no card saved | | "Add Card" → Add Card screen | |
| ↳ card saved | | "Card **** ‹last4›"; tap = select; "Change" (`changeLink`) on the right → Add Card; selected = 1px #008C8C border + check_circle 18 #008C8C 12 from the right ("Change" 8 before it, assumed) | |
| "More Payment Options" | 235, x 24 | `paymentHeading` | 26 (`pmCardRowToMoreHeading`) |
| Options group (one `PaymentOptionBox`) | 268, x 24 | 327 x 143 = 3 rows x 47 + two 1px #EEEEEE full-width dividers; same border / shadow | 9 (`pmMoreHeadingToGroup`) |
| ↳ rows Paypal / Apple Pay / Google Pay | | icon 20 at 12, text at 37 (`paymentOption`); selected = teal text + check_circle 18 12 from the right (box border unchanged) | |
| `BottomActionPanel` "Pay & Confirm" | button 714 | 118 panel, 343 x 48 button | |

Body scrolls (bottom padding 18, assumed). Selection is single-choice (`PaymentController.selected`).

### Layout: Add Card ("Add Card", no bottom nav)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Close button (`CircleCloseButton`) → `Get.back()` | 50, x 26 | 42 circle #EEEEEE, close icon 18 black | 6 from SafeArea (`acTopBarTop`) |
| Title "Add Card" (`appBarTitleLeft`), vertically centred with the button | x 88 | | 20 after the button (`acCloseToTitle`) |
| "Card Holder Name" label (`cardFieldLabel`: Poppins 400 12, line height 1.0 → 12px box, #9AA0A6) | label top 116 at 375 x 812 | label 8 inside the field edge (`acLabelInset`) | 24 below the top bar (`acTopBarToFirstLabel`) |
| ↳ field (hint "Enter Name") | 134 | padded width (295 at 375) x 48 | 6 below the label (`acLabelGap`) |
| "Card Number" label / field (hint "1253 ____ ____ ____", number keyboard, auto-spaced) | 198 / 216 | padded width x 48 | 16 from the previous field (`acFieldToNextLabel`) / 6 |
| "Expire Date" + "CVV": `Row` of two `Expanded` (each label + field, crossAxisAlignment start), hints "mm/yyyy" / "***", CVV obscured, number keyboards | 280 / 298 | 18 gap (`acHalfGap`): 138.5 + 138.5 at 375; labels and fields share one top | 16 / 6 |
| `BottomActionPanel` "Add New Card" | button 714 | | |

All four fields are the shared `CustomTextField` with the label params `labelStyle: cardFieldLabel`, `labelHeight: 12`, `labelInset: 8`, `labelGap: 6` (private `_CardField` in the view), so the label always sits above the field and never touches its border. Horizontal padding is a symmetric 40 (`acPaddingH`): fields stretch to the padded width, so both margins are equal on every phone (295 wide at 375, 331 at 411, 280 at 360). Hint/text 14 from the field border, vertically centred. This replaces the earlier per-label Figma tops (126 / 208 / 288, inconsistent label-to-field distances, labels overlapping the field). Validation errors appear under the fields and push the content down. The body scrolls with the keyboard open (keyboard covers the panel). Tested at 375 x 812, 411 x 891 and 360 x 640.

### Layout: Payment Successful ("Payment Successfull", white, no app bar, no bottom nav)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| congratulations.png, centred | 234 | 224 x 208 box (image 222 x 208, contain) | 190 from SafeArea (`psImageTopInSafeArea`) |
| "Congratulations!" centred | 480 | `successTitle` (Sen 700 22), box 33 | 38 (`psImageToTitle`) |
| "You successfully made a payment,\nenjoy our service!" centred | 530 | `successSubtitle` (Sen 400 13 / 1.5) | 17 (`psTitleToSubtitle`) |
| `BottomActionPanel` "Back To Home" → `Get.offAllNamed(home)` | button 714 | | |

Body scrolls (24 side padding, 18 bottom padding, assumed); on 360 x 640 the subtitle scrolls above the panel. `PopScope(canPop: false)`: the system back button also goes Home.

### Layout: Track Order (Figma "Tracking Order_01" collapsed / "Tracking Order_02" expanded, ONE screen)
| Element | Figma top / x | Size | Notes |
|---|---|---|---|
| Map (flutter_map) | full screen, behind everything | CARTO light tiles `https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png` (a–d, retina on high-density screens, user agent = app id) | pan / zoom by the user; dark status bar icons; no bottom nav |
| Back button → `Get.back()` | 49, x 23 | 45 circle #181C2E, whitebackward.png 16 | |
| "Track Order" (`trackTitle`) | x 85, centred with the back button | | |
| Recenter → re-fit | right 23, centred with the back button | 40 white circle, shadow, `my_location` 20 #181C2E | |
| Attribution | just above the sheet (4, assumed), bottom-right | `RichAttributionWidget`: "© OpenStreetMap contributors", "© CARTO" | follows the sheet height |
| Sheet (`DraggableScrollableSheet`, snap) | collapsed top = screen − 157; expanded = screen − 573 | white, top r24, shadow black 8% blur 20 (0,−4); extents = 157 / 573 px ÷ screen height | expanded is capped so it stays 16 below the back button (short phones; the content then scrolls inside the sheet) |
| ↳ handle | 8 from the sheet top | 60 x 5, r3, #E8E8E8, centred | |
| ↳ header (padding 23) | 20 below the handle | thumbnail 64 r8 cover · 12 · name (`trackCanteen`) · 4 · "Ordered At dd MMM, h:mma" · 12 · item lines "2x" + " name" (6 apart) | min height 88 (= 157 − 8 − 5 − 20 − 36), so collapsed shows ONLY the header |
| ↳ "18 min" / "Arriving" (`trackRemaining`), centred | 36 below the header | | then 4 + "ESTIMATED DELIVERY TIME" |
| ↳ timeline (inset 23 + 10) | 30 below | 4 rows x 47; icons 16 (done / active / pending PNG); 1.5px line between icons: #FF7622 if the lower step is done or active, else #C4C4C4; text 16 after the icon, `trackStepDone` (done / active) or `trackStepPending` | |
| ↳ courier bar | at the bottom of the expanded sheet (`SliverFillRemaining`) | 115 high, white, 1px #F0F0F0, top r24, padding 35 / 23: photo 52 circle · 12 · name / 2 / "Courier" · call 45 circle #FF7622 at x 238 (whitephone 18, shadow #FF7622 35% blur 16 0,6) → `callCourier()` | |

Map content: canteen marker (56 #F04C3B circle, white location_on 26) at `AppConstants.canteenLocation`; delivery marker (24 #FFC529 circle, white 8 dot, 2 pulsing #FFC529 rings growing to 72 and fading, 1.5 s loop, half a cycle apart); courier marker (18 #FF7622 + 3px white border = 24, soft shadow). Road route: 4px #FF7622 polyline on a 7px #FFC529 polyline; OSRM failure → one dashed 4px #FF7622 straight line (10 / 8). Camera: fit the route (or canteen + delivery) with padding top 120, sides 40, bottom = sheet height + 20, max zoom 17 (assumed); re-fit when the sheet rests on a snap size and on Recenter; a single point is centred at zoom 16 (assumed).

Behaviour (`TrackOrderController`, argument = the OrderModel; opened by tapping an **Ongoing** card on Profile; History cards don't open it):
- **Delivery point**: the order's `deliveryLat` / `deliveryLng`; if null the device location; if that fails: location services off → dialog "Turn on" (opens location settings); permanently denied → dialog "Open settings" (opens app settings); denied / error → snackbar "Could not get your location. Showing the canteen." In all failure cases the map shows the canteen only (no route).
- **Route**: `RouteService.fetchRoute(canteen, delivery)` (OSRM, 10 s). Offline → snackbar "No internet connection. Showing a straight line."; server / parse error → "Road route unavailable, showing a straight line."; both draw the dashed straight line, markers stay.
- **Courier**: real orders listen to their order doc (`OrderService.watchOrder`); as soon as `courierLat` / `courierLng` exist (written by a FUTURE rider app) the marker follows them live and the simulation stops. Otherwise simulated every 5 s: at the canteen while the timeline is before "picked up" (and until minute 10 after the order), then along the route by (elapsed − 10) / (expectedDeliveryMins − 10), interpolated by distance (`Tracking.pointAlong`); at the delivery point once delivered.
- **ETA / timeline** (refreshed every 30 s and on every order-doc change): step from the STATUS (`Tracking.stepFor`): new → 0 received; processing → 1 preparing, then 2 picked up after 8 min and 3 arriving soon after 15 min since `statusUpdatedAt` (`AppConstants.stepPickedUpAfterProcessingMin` / `stepArrivingAfterProcessingMin`, assumed); delivered → all 4 done; cancelled → 0. The status is followed live through `OrderService.watchOrder`. Remaining = max(0, expected − minutes since createdAt) ("Arriving" at 0), 0 once delivered.
- **Call**: `LauncherService.call(courierPhone)` (`tel:`), snackbar "Could not start the call" on failure.
- All timers and the order stream are cancelled in `onClose` (the map controller too).

### Settings screens (shared)
Settings, Password Manager, Address, Add New Address: SafeArea; back button 40 x 40 (r8, 1px #E0E0E0, teal arrow) at x 23, Figma top 53 (`stTopBarTop` 9); title Poppins 500 16 (`sectionTitle`) centred on the screen (bar padded 23 on both sides). No bottom nav. Bottom buttons use `BottomButtonBar` (plain white bar, no grey panel; button 46 high, r4, #008C8C, `stButton`; Figma top 720 → bar 92 high; Payment settings mode 733 → 79), in `Scaffold.bottomNavigationBar` (the keyboard covers it).

### Layout: Settings (Figma "profile (1/3)")
| Element | Figma top / x | Size | Notes |
|---|---|---|---|
| Rows (`SettingsRow`), 25 from the sides | first 104 (centre 135), then every 62 | 325 x 62 incl. a 1px #E0E0E0 divider at the bottom (not under the last row) | 11 below the top bar (`stTopBarToRows`) |
| ↳ icon / label / chevron | icon x 9 in the row (34), label x 49 (74) | icon 20 x 20; label `settingsRow`; blackforward.png 16 at the right edge (350) | |
| 1. Payment Method (blackfile) + chevron | 104 | | → Payment Methods, `arguments: {'fromSettings': true}` |
| 2. Change Password (blacklock) + chevron | 166 | | → Password Manager |
| 3. Address (location) | 228 | | → Address |
| 4. Delete Account (blackbin) | 290 | | confirm dialog → delete flow (§6) |
| 5. Log Out (`Icons.logout` 20 #090909), no divider | 352 | | confirm dialog → `signOut` → Sign In |
| Busy spinner (while deleting) | under the rows | 24 below them (`sectionSpacing`), rows ignore taps | |

### Layout: Payment Methods, settings mode
Same as checkout (see "Payment Methods") except: every row (card + Paypal / Apple Pay / Google Pay) shows yellowforward.png 16 x 16, 14 from the row's right edge (check_circle, when selected, 8 before it); no grey panel: `BottomButtonBar` "Proceed to Payment" at Figma 733 (25 from the sides, 325 x 46). Mode is read from THIS route's `ModalRoute.settings.arguments` (`Get.arguments` changes when Add Card is pushed on top). Proceed → `PaymentController.saveDefaultAndProceed()`: no selection → snackbar; else saves users/{uid}.defaultPaymentMethod (enum name only) + `PaymentController.defaultMethod`, then cart has items → Order Summary, else back + snackbar "Default payment method saved". Checkout preselects the default (this session's choice, else the user doc) when Order Summary loads the user (`OrderController.loadAddress` → `PaymentController.preselectDefault`); "card" is preselected only while a card is saved in this session (cards are never stored).

### Layout: Password Manager (title "New Password")
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| "Current Password" label / field | label 128, x 25 / field 143 | field padded 23 (329 at 375; Figma says 326, kept symmetric) x 44, r6, 1px #E0E0E0 (focused #008C8C), hint "****************" 14 in, viewpassword.png 18 at 14 from the right (toggles); label `passwordLabel` 12 box, 2 in, 3 above | 35 above the label (`pwTopBarToFirstLabel`) |
| "Forgot Password?" (right-aligned, `forgotSmall`) → dialog | 204 | 15 high | 17 (`pwFieldToForgot`) |
| "New Password" label / field | 235 (Figma 238) / 250 | same | 16 (`pwForgotToNewLabel`) |
| "Confirm New Password" label / field | 320 (Figma 318) / 335 | same | 26 (`pwNewToConfirmLabel`) |
| "Update Password" (`BottomButtonBar`, padding 23) | 720 | 329 x 46, loading spinner | |

Field tops follow Figma; every label sits 3 above its field (Figma's label gaps were 3 / 0 / 5). Validation: all required; new ≥ 6 and ≠ current; confirm = new (`Validators.currentPassword / newPassword / confirmPassword`). Submit → `AuthService.changePassword` (reauthenticate with the current password, then `updatePassword`); wrong current → "Current password is incorrect"; success → back + snackbar "Password updated". **Forgot Password?**: the login email is an internal pseudo email, so no reset email can be sent; a dialog says "Please contact the canteen admin to reset your password."

### Layout: Address (title "Address")
| Element | Figma top / x | Size | Notes |
|---|---|---|---|
| Cards (`AddressCard`, ListView 25 from the sides, 20 apart) | first 118 | 325 wide, #EBEBEB, r8, padding 16, min height 100 | 25 below the top bar (`adrTopBarToList`) |
| ↳ type ("HOME", uppercase, `addressType`) · 10 · text (`addressText`, max 3 lines, ends 60 from the card's right edge) | card + 16 | "addressLine, city, state zip, country" (empty parts skipped) | |
| ↳ blueedit.png 16 · 10 · bin.png 16 | 14 from the card's top / right | edit → Add New Address (edit mode); bin → confirm → delete | |
| Empty state "No saved addresses" (`emptyState`) | centred | | |
| "Add New Address" (`BottomButtonBar`) | 720 | 325 x 46 | |

First open: if the user never had the HOME address created and has none, "HOME" is created from the sign-up address (`AddressService.seedFromProfileIfNeeded`; flag users/{uid}.addressesSeeded so deleting it doesn't bring it back).

### Layout: Add New Address (title "Add New Address" / "Edit Address")
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| "Type" label / field (hint "e.g. Work", required, stored uppercase) | 139, x 46 / 156, x 38 | padded 38 (299 at 375) x 48 (CustomTextField style); label `addressFieldLabel` 12 box, 8 in, 5 above | 46 above the label (`anTopBarToFirstLabel`) |
| "Address" label / field (hint "Address Line 1", required) | 219 / 236 | 48 | 15 (`anTypeToAddressLabel`) |
| City \| State (hints only; City required) | 291 | two Expanded, 19 gap | 7 (`anAddressToCityRow`) |
| Zip Code (numeric keyboard) \| Country | 345 | same | 6 (`anCityToZipRow`) |
| "Save" (`BottomButtonBar`) | 720 | 325 x 46, loading spinner | |

Save → add (createdAt = server time) or update (editable fields only) → back + snackbar "Address saved". Scrolls with the keyboard (bottom padding 18).

### Layout: Profile ("User profile", Profile tab of HomeView, bottom nav Profile active #008C8C)
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar: back (→ Home tab) · "Profile" (`sectionTitle`, centred on the screen) · setting.png → `openSettings()` | 46; back x 17; gear's right edge 25 from the screen edge, vertically centred with the back button and title | back 40 x 40; gear 20 x 20 (`pfSettingsSize`) centred in a 40 x 40 tap area (`pfSettingsTapSize`, 15 from the right) | 2 from SafeArea (`pfTopBarTop`) |
| Avatar (`UserAvatar`, ring) | 98, x 21 | 92 incl. 1.5 #008C8C ring + 3 white gap (photo 83) | 12 (`pfTopBarToHeader`) |
| Name / email / phone / address (Column, 6 apart, width 181) | name 109, x 127 | `profileName`; `profileDetail` (Lato 11) x2; `profileAddress` (Lato 10, max 2 lines); empty lines are hidden; 1 line + ellipsis except the address | 11 inside the header (`pfInfoTop`) |
| pencil.png → Edit Profile | 113, 24 from the right | 20 x 20 | |
| Header block | 98 → 250 | 152 high (`pfHeaderHeight`), all of the above positioned inside | |
| Tabs "Ongoing" \| "History" | 250 | two equal halves inside 24 margins (163.5 each at 375), 30 high; active `tabActive` + 2px #008C8C underline under its half at 280; inactive `tabInactive` | |
| Divider | 282 | 1px #EEEEEE, full width | |
| List area | 283 → bottom nav | #F5F5F5; ListView padding 21 left/right, 10 top, 10 bottom (assumed); 10 between cards | |
| Order card (`ProfileOrderCard`) | first 293, x 21 | full list width (333 at 375), white, r6, shadow black 6% blur 8 (0,2), min height 125, padding 12 / 16 top / 16 bottom (assumed; History 10) | |
| ↳ row 1 | card + 16 | "Order ID " `orderCardIdLabel` + "#1947034" `orderCardIdValue` | |
| ↳ row 2 / row 3 | +12 / +4 | left: date "dd-MM-yyyy" / "Items" + 8 + count; right (a `Table`, so the values line up): "Expected Delivery:" + 8 + "20 Mins" / "Total Amount:" + 8 + `Formatters.rupees(total)`; labels `orderCardMeta`, values `orderCardValue` | |
| ↳ "Re-Order" (History only) → `reOrder(order)` | 10 below row 3, 10 above the card bottom | 138 x 28, r6, #008C8C, `reorderButton`, centred | |
| Empty state (a tab without orders; a new user has none) | centred in the list area | "No ongoing orders" / "No past orders" (`emptyState`) | |

### Layout: Edit Profile ("Edit Profile", no bottom nav)
- Admins (`AuthService.isAdmin`, `EditProfileController.showAddress == false`) see only the photo, Full Name, Email and Phone (read-only): the address block (Address, City / State, Zip / Country) is hidden because admins sign up without an address. Users keep the full form.
- Update and the photo follow the write pattern: the write is started, not awaited; Update goes back, then "Profile updated"; a picked / removed photo shows at once (no spinner) and a rejected write restores the previous photo + error snackbar.
| Element | Figma top / x | Size | Gap before (AppSizes) |
|---|---|---|---|
| Top bar: back (`Get.back()`) + "Edit Profile" centred | 46, x 26 (bar padded 26 both sides) | back 40 x 40 | 2 from SafeArea (`epTopBarTop`) |
| Avatar (`UserAvatar`, ring) + camera badge; tap → `pickPhoto()` | 118, centred | 95 (ring included); badge 22 white circle, camera_alt 14 #008C8C at the avatar's bottom-right; while saving: 40% black veil + white spinner 24 | 32 (`epTopBarToAvatar`) |
| Full Name label / field (hint "Steve Harvey", required) | field 255, x 39 | padded width (297 at 375; Figma 298) x 48; label `cardFieldLabel` 12 box, 8 in, 6 above (as Add Card) | 24 above the label (`epAvatarToFirstLabel`) |
| Email label / field (hint "example@gmail.com", email keyboard, optional format check) | 337 | 48 | 16 (`epNameToEmailLabel`) |
| Phone Number label / field: READ-ONLY (disabled, `readOnlyInput` grey, grey border) | 418 | 48 | 15 (`epEmailToPhoneLabel`) |
| Helper "Phone number can't be changed" (`helperText`) | 468 (2 below the field, assumed), x 47 | 12 high | inside the 15 gap |
| Address label / field (hint "Address Line 1") | 499 | 48 | 15 (`epPhoneToAddressLabel`) |
| City \| State (hints only, no labels) | 554 | two `Expanded`, 18 gap | 7 (`epAddressToCityRow`) |
| Zip Code \| Country | 609 | same | 7 (`epCityToZipRow`) |
| Update → `saveProfile()` | 714, x 39 | 297 x 48, r8, #008C8C, `updateButton`; spinner while saving; plain white bar 98 high (Scaffold bottomNavigationBar, no grey panel) | |

Field tops follow Figma exactly; each label sits 18 above its field (Figma's own label tops 236 / 322 / 403 / 484 are 1–3 px off that rule). The form scrolls with the keyboard (keyboard covers the Update bar); no overflow at 375 x 812 or 360 x 640.

All gaps are calculated in `app_sizes.dart` from the Figma tops (private `_si*` / `_su*` / `_home*` / `_cat*` / `_cp*` / `_cart*` / `_os*` / `_ad*` / `_pm*` / `_ac*` / `_ps*` / `_pf*` / `_ep*` constants), so a changed Figma value is a one-line edit. Tests check every Figma top above on a simulated 375 x 812 iPhone (44 top / 34 bottom insets) and check for overflow at 375 x 812 and 360 x 640.

### Layout: Admin shell (`AdminShellView`, /admin)
- Outer `Scaffold` holds the bottom nav (`CustomBottomNavBar`: white, 70 + bottom inset, top shadow; 4 items Dashboard / Categories / Orders / Profile with dashboard / categories / orders / profile2 PNGs, icon 24 tinted, label 10; active #008C8C, inactive #9AA0A6). Its body is an inner `Scaffold` with the drawer, so the drawer and its scrim cover only the area ABOVE the bottom nav (the nav stays visible and tappable).
- Body: `Obx` IndexedStack [AdminDashboardView, AdminCategoriesView, AdminOrdersView, AdminProfileView]. Log Out stays in the drawer. `AdminShellController` also follows the admin's own `users/{uid}` (drawer header: `photoBase64`, `businessName`).
- The drawer is opened / closed with `Scaffold.of(context)` (no GlobalKey: a role redirect can stack two shells, and a shared key crashed).


### Layout: Admin drawer (`AdminDrawer`)
- Width = 78% of the screen (`AppSizes.adminDrawerWidthFactor`; 292.5 on 375, Figma 290), full height of the area above the nav, square corners, vertical gradient #0E8C8C → #4DB3B3; scrim black 30% (`drawerScrim`).
- Header at Figma top 60 / left 20: the store photo in a 48 circle (`UserAvatar`: `photoBase64`, else zaraStore.png, no ring), 12 gap, businessName (else "Smart Canteen", `AdminShellController.businessName`; Poppins 500 16 white) over "Italy" (400 11 white 80%, `AppConstants.canteenCity`).
- Items from Figma top 150, left 24, rows 44: icon 20 white (deals, feedbacks, settings PNGs), 14 gap, label Poppins 400 16 white: Deals, Feedbacks, Setting (Deals → DealsListView; Feedbacks → AdminReviewsView; Setting → admin Settings). Riders was removed in task 30 (no riders in the canteen app).
- Bottom: white 50% divider inset 20, 80 above the bottom; Log Out row (logout PNG) centred in the space below it → confirm dialog → signOut → Sign In.

### Layout: Admin Profile (`AdminProfileView`, shell Profile tab, Figma "Supplier profile", task 29)
Figma tops include the 44 status bar; inside SafeArea use top − 44. Values in `AppSizes.ap*` / `AppTextStyles.ap*`.
- App bar at top 46 (assumed, = user Profile), sides 16: `BackTitleBar` with the 40 x 40 back button (r8, 1px #E0E0E0, teal arrow) → Dashboard tab; "Profile" Poppins 500 16 #090909 centred; trailing 40 x 40 tap area with pencil.png 22 x 22 at its right edge (16 from the screen) → admin Edit Profile.
- Header at top 96: store photo 96 x 96 at left 20 (`UserAvatar` ring: 2px #F5B800 + 3px white gap; `photoBase64` → MemoryImage, else `zaraStore.png` (BoxFit.cover), asset fallback only, never stored). Info column at left 126 (10 after the photo), right 16: row businessName (Poppins 500 16 #0052CC, 1 line) + rating "4.5" (Poppins 500 11 #090909, `Formatters.rating`) + 4 + yellowStar.png 12; 6; email (Lato 400 11 #090909); 6; phone (Lato 400 11 #090909); 6; row address (Lato 400 10 #9AA0A6, 181 wide, max 2 lines) + roundedDirection.png 22 at right 23 (vertically centred on the address) → `LauncherService.openDirections(AppConstants.canteenLocation)` = `https://www.google.com/maps/dir/?api=1&destination=<lat>,<lng>` in the external app; failure → red snackbar "Could not open Google Maps" (assumed). Lato line height 1.2 (assumed).
- Rating = average of ALL reviews' rating (`ReviewModel.average`), one decimal ("4.4" with the seed data; "0.0" with no reviews, assumed).
- Reviews 40 below the header (header bottom = photo bottom, Figma 192 → list top 232), sides 16, newest first (live `ReviewService.watchReviews`), scrolls above the bottom nav (16 bottom padding, assumed). Each block 158 high (fixed), 24 apart, no background: `Icons.format_quote` 26 #090909 turned half a circle (`RotatedBox` 2 quarter turns) · 10 · "“text”" (Poppins 400 13 #090909, line height 1.5, max 2 lines, ellipsis) · 12 · row reviewer name (Poppins 600 13 #090909; empty → "Customer") + rating "4.5" (Poppins 500 10) + 4 + yellowStar.png 10 · 2 · "Order " + "MMM d, yyyy" (`Formatters.monthDayYear`, Poppins 400 11 #646982). Tap a block → Reviews (/admin/feedbacks). Empty: "No reviews yet" (`emptyState`, centred).
- Bottom nav: the Profile item's active colour is #F5B800 (`BottomNavItem.activeColor`); Dashboard / Categories / Orders stay #008C8C.
- `AdminProfileController` (AdminShellBinding): live users/{uid} + reviews; `ratingText`, `goBack` (Dashboard tab), `openEditProfile`, `openReviews`, `openDirections`.

### Layout: Admin Edit Profile (`AdminEditProfileView`, /admin/edit-profile, Figma "Edit Profile" with Business Name, task 29)
Separate from the users' `EditProfileView` (users keep theirs). Values in `AppSizes.aep*` / `AppTextStyles.aep*`. No bottom nav; the whole page scrolls with the keyboard.
- App bar at top 46 (assumed): back 40 at left 16 → `Get.back()`; "Edit Profile" Poppins 500 16 centred.
- Store photo 94 x 94 centred at top 126 (2px #F5B800 ring + 3 white, zaraStore.png fallback); camera badge 22 x 22 white circle at the bottom-right with `Icons.camera_alt` 13 #3B4A8C. Tap → gallery (`PhotoService.pickFromGallery`: max 300 x 300, JPEG 70; base64 max 500 KB, bigger → red "Photo is too large") → shown at once, SAVED WITH "Update".
- Fields 39 from the sides, `CustomTextField` with label above (Poppins 400 10 #9AA0A6, line height 1.3 = 13px box, inset 8, no gap), 48 high, r6, 1px #9AA0A6 (focus #008C8C), hint Poppins 400 11 #9AA0A6, text Poppins 400 11 #090909 (assumed): Business Name (label 261, field 274, hint "Steve Harvey", required) · Email (350 / 363, hint "example@gmail.com", optional, format checked) · Phone Number (439 / 452, hint "+000 000 0000 000", READ-ONLY: disabled, text greyed; helper "Phone number can't be changed" in the 28px gap below) · Address (528 / 541, multi-line box 82 high = 4 lines, no hint).
- "Update" at top 656: sides 37, 46 high, r6, #0052CC, Poppins 500 16 white (`CustomButton`, `isLoading` only while the write is STARTED). Validate locally → `ProfileService.updateAdminProfile(uid, businessName, email, address, photoBase64)` (ONE `update`; '' photo deletes the field; never phone / role / adminCode) started, NOT awaited → `Get.back()` → snackbar "Profile updated" (`FirestoreWrites.fireAndReport`; a rejection shows the red error snackbar afterwards).
- No overflow at 375 x 812 or 360 x 640 with the keyboard open.
### Layout: Admin Dashboard (`AdminDashboardView`, Figma "Home", padding 16)
- Header row at Figma top 60: menu button 40 x 40 (r8, 1px #E0E0E0, leftMenu icon 20) → opens the drawer; 10; uniLogo in a 48 circle; 8; university name (`AppConstants.universityName`, Poppins 500 12 #008C8C, 2 lines, line height 1.4); notification2 24 at the right (8 gap, assumed) → Notifications; red dot 8 #F04C3B at its top-right (assumed position) while a `new` order was created after `lastSeenNotificationsAt` (never opened = dot shown).
- Stat cards at Figma top 148: two `StatCard`s (gap 14, height 129): "Total Received\nOrders" = all orders, "Total Completed\nOrders" = delivered orders (`AdminDashboardController.summarize`, live from `collectionGroup('orders')`).
- Small stat cards (task 27) 14 below the stat cards (Figma top 291), sides 16, two equal `SmallStatCard`s 14 apart (assumed): white, height 90, r20, shadow black 6% blur 10 (offset 0,2 assumed), padding 14; number 2 digits (`Formatters.twoDigits`, Poppins 700 34 #181C2E, line height 1.0 assumed), 4, label uppercase Poppins 500 10 #9AA0A6 spacing 0.5: "RUNNING ORDERS" = orders with status processing, "ORDER REQUEST" = status new; real Firestore counts (seeded data: 07 / 05). Tap → Running Orders / Order Requests sheet.
- "New Orders" (Poppins 500 16) 28 below the small cards (Figma top 409 now; was 305); list 12 below (assumed), 16 bottom padding (assumed).
- `AdminOrderCard` (orders with status `new`, newest first; sides 16, gap 10, white, r6, shadow, padding 12): row 1 "Order ID " (400 14 #090909) + "#id" (#F5B800), time "h:mm a" (`Formatters.time12`, 400 11 #9AA0A6) right; rows 2-3 = `OrderCardDetails`; 10 below: Cancel (outlined 1px #F04C3B, red 500 11, r6, 28 high) and View Order (filled #008C8C, white 500 11), equal widths, gap 14.
- Cancel → confirm ("Cancel order?" / "Order #id will be marked as cancelled." / "Cancel Order") → `updateStatus(cancelled)` started, not awaited (`fireAndReport`): snackbar "Order cancelled" + "#id" at once; a server rejection shows a red snackbar. View Order → `AdminOrderSummaryView`. All numbers are real Firestore counts (no hardcoded Figma values); seeded and real orders are written the same way.
- Empty: "No new orders" (400 14 #9AA0A6). Errors: index error → `debugPrint` of the full link + snackbar "Database index needed - see console"; other errors → red error snackbar.
- The whole page scrolls (CustomScrollView); no overflow at 375 x 812 or 360 x 640.
- One-time seed banner (task 28): while `SeedService` runs (first admin visit, `meta/seed` behind), "Setting up sample data..." floats 16 above the bottom of the tab (Stack over the scroll view, so no Figma position moves); see §6 "Sample data in Firestore".

### Sheet: Running Orders / Order Requests (`OrdersSheet`, from the small stat cards)
- `Get.bottomSheet`, scrim black 40%, height 80% of the screen, white, top radius 24; handle 60 x 5 #E8E8E8 r3, 12 from the top.
- Title 24 below the handle, left 24: "<count> Running Orders" / "<count> Order Requests" (Poppins 500 17 #181C2E); count = the stat card number. List 24 below (assumed), 24 bottom padding (assumed).
- Rows (orders of that status, newest first): sides 24, 24 apart, height 102: `ThumbImage` 102 r20 (first item's product image, else #98A8B8) · 14 · column: "#category" (400 14 #008C8C; category of the first item's product, e.g. "#Breakfast" for the seeded Running Orders), 4, name (600 14 #181C2E, " +N more" for more lines), 4, "ID: id" (400 14 #9AA0A6); bottom row: total (600 18 #181C2E) left, buttons right (h30, r6, 10 apart, horizontal padding 12 assumed, 500 12): Running = Done (filled teal → delivered) + Cancel (outlined red → cancelled); Requests = Accept (→ processing) + Cancel.
- Action → `AdminOrderActions.change` (same confirm dialogs: Done uses "Mark as Delivered") → status + statusUpdatedAt (write pattern, never awaited) → the row leaves the live list, snackbar. Seeded orders are ordinary Firestore orders (`updateStatus(userId, order.docKey, …)`).
- Empty: "No running orders" / "No order requests" (assumed).

### Layout: Notifications (`AdminNotificationsView`, /admin/notifications, Figma "Notification", no bottom nav)
- `BackTitleBar` at Figma top 56 (assumed, like the admin screens), sides 18: standard back button 36, title "Notifications" (Poppins 500 16) left-aligned 12 after it.
- TabBar 16 below (assumed), 44 high (assumed): "Notifications" | "Messages (0)"; active Poppins 500 13 #008C8C with a 2px teal underline (text width + 24), inactive 400 13 #9AA0A6; 1px #EEEEEE line under the tabs. Messages tab: "Coming soon" (no chat yet).
- Rows: sides 24, 76 high, 1px #F0F0F0 dividers: avatar 54 (`ThumbImage` circle: reviewer photo; orders store no photo → grey placeholder) · 12 · RichText name (500 13 #181C2E) + " " + action (400 13 #9AA0A6), max 2 lines · 6 · relative time (400 10 #9AA0A6, `Formatters.relativeTime`: < 1 min "Just now", "N min ago", "N hr ago" (assumed), "1 day ago" / "N days ago") · 12 (assumed) · 54 square r8 (first item image, else grey).
- Items (`AdminNotification.build`): new orders ("Placed a new order", at createdAt), cancelled orders ("agreed to cancel", at statusUpdatedAt; both the Figma texts), reviews ("left a <rating> star review", at createdAt); newest first; max 50; missing name → "Customer"; pending server time = now. Tap: order → admin Order Summary, review → Reviews. Empty: "No notifications yet" (assumed).
- Opening the screen sets `lastSeenNotificationsAt` = now (in `onReady`, after the first frame) → the bell dot disappears.

### Layout: Reviews (`AdminReviewsView`, /admin/feedbacks, Figma "Review Screen", drawer "Feedbacks")
- `BackTitleBar` (as Notifications) with left-aligned "Reviews"; list 24 below (assumed).
- Items: sides 24, 18 apart: avatar 43 (circle, reviewer photo / grey) · 12 · card #F6F8FA r12 padding 14: date dd/MM/yyyy (`Formatters.dateSlash`, 400 12 #9AA0A6) + more_horiz 18 #9AA0A6 (right) → `ActionSheet` "Delete review" (red) → confirm ("Delete review?", assumed) → admin delete (write pattern, seeded reviews too); 6; title 600 13 #181C2E; 4; 5 stars 14 (#F5B800 star / star_border); 8; text 400 11 #646982, line height 1.5.
- Newest first. Empty: "No reviews yet".

### Layout: Admin Categories (`AdminCategoriesView`, shell Categories tab, padding 18)
- Top bar at Figma top 56 (assumed, as the user Categories screen): back 40 x 40 (r8, 1px #E0E0E0, teal arrow) → Dashboard tab (`AdminShellController.showDashboard`); "Categories" (Poppins 500 16, centred); greenplus 18 in a 40 x 40 `SquareIconButton` (right edge) → "Adding New Category".
- Search at 112 (sides 18, 40 high, 1px #008C8C, search.png, "Search Your Favorite here"), live case-insensitive filter.
- Grid from 169 (same as the user screen): 2 columns, 157 x 114 at 375, gaps 25 / 16. `AdminCategoryCard`: #EEF6F6, r4, no shadow; centred name (400 10 #090909) · 8 · count (400 14) · "Items" (400 14). Count = all products with that categoryId (available or not).
- Tap → admin category products. Long-press → `ActionSheet` Rename (same dialog, prefilled, title "Rename Category") / Delete (only when the category has 0 products, else red snackbar "Remove its items first" + '"Pizza" still has 4 items.'; confirm dialog before deleting).

### Dialog: Adding New Category (`CategoryNameDialog`)
- `Get.dialog`, white, width 300, r8, padding 24. Title "Adding New Category" (Poppins 400 12 #090909, centred) · 24 · `CustomTextField` (48, r6, 1px #9AA0A6, hint "Category Name") · 24 · Save (`CustomButton`, full width, 40, r4, #008C8C, Poppins 500 12 white; no spinner: the write is never awaited).
- `Validators.categoryName`: not empty; no duplicate (trimmed, case-insensitive; a rename may keep / re-case its own name). Validation uses the already loaded list (no network wait). Save STARTS `MenuService.createCategory` (rename: `renameCategory` with the loaded product ids, which also rewrites their `categoryName` in the same batch; an unchanged name just closes) WITHOUT awaiting the server → dialog closes (`Navigator.of(dialogContext).pop`) → snackbar "Category added" / "Category renamed". A later server rejection shows a red snackbar with the real message (the local change is rolled back by Firestore).

### Layout: Admin category products (`AdminCategoryProductsView`, Figma "Categories / Pizza" admin)
- As the user screen (padding 18, search 112, grid 161, 165-wide `ProductCard`s, gaps 9 / 30) but: back 40 (admin bars); greenplus `SquareIconButton` right of the title → Add New Menu with this category preselected; every card shows the edit circle (greenEdit 14 in a 28 #CDE9E9 circle) instead of "+", and the card tap also opens Edit Menu. No bottom sheet, no cart. Unavailable products are shown (the admin manages them).
- Empty category: "No items yet. Tap + to add one." (400 14 #9AA0A6); a search with no match: "No product found".

### Layout: Add New Menu / Edit Menu (`AddNewMenuView`)
- Top bar at 56 (assumed): back 40 at left 23; title "Add New Menu" / "Edit Menu" (Poppins 500 16, centred).
- Subtitle "Add Details of the Menu Listing as much as you can" (400 10 #9AA0A6, centred, max 180 wide = 2 lines), 8 below the bar (top 104).
- `MenuPhotoBox` 24 below (sides 22, 160 high, r4): empty = dashed 1px #9AA0A6 (dash 4, gap 3), image_outlined 18 #9AA0A6 · 6 · "Upload Photo" (400 10 #9AA0A6). Tap → gallery (max width 600, JPEG 70) → base64; over 700 KB → red snackbar "Photo is too large". With an image (upload, or the seeded asset when editing): cover, r4, white "Change" chip bottom-right (8 inset, padding 10 x 4, r12, Poppins 500 10 #090909: assumed).
- Fields 14 below the photo (assumed), sides 22, 14 between groups; label above (400 10 #9AA0A6, box 15, inset 6, gap 6); field 48, r6, 1px #9AA0A6 (focus #008C8C); hint / text 400 11. Title ("Product Name", required) → Category (`SelectField`: "Select One" + keyboard_arrow_down 22; tap → `ActionSheet` of the live categories; required: "Please select a category") → Set Price ("Rs 00.00", digits only, required, > 0) → Discount ("Rs 00.00", digits only, optional, less than the price).
- Fixed bottom bar (`Scaffold.bottomNavigationBar`, white): "Add" / "Update" (sides 16, 46, r4, #008C8C, Poppins 500 14 white) at Figma top 714; edit mode adds "Delete Item" (Poppins 500 14 #F04C3B, 40-high row, 4 below the button: assumed) and the bar grows upwards (button top 670). Save → validation (local) → `addProduct` / `updateProduct` started, not awaited → `Get.back()` → snackbar "Item added" / "Item updated". Delete Item → confirm → `deleteProduct` started → back → "Item deleted". Server errors arrive later as a red snackbar (`fireAndReport`).
- The form scrolls with the keyboard (which covers the bar); no overflow at 375 x 812 or 360 x 640 (keyboard open, errors shown).

### Layout: Admin Orders (`AdminOrdersView`, shell Orders tab, Figma "Orders")
- Top bar at 56 (assumed): back 40 (→ Dashboard tab) · "Orders" (Poppins 500 16, centred).
- `SegmentedToggle` Day | Week | Month at Figma top 133, sides 16, 40 high, border #E0E0E0, r8, padding 3; selected pill #008C8C r6 (500 14 white), others 400 14 #090909. Default **Week**. Filters (`AdminOrdersController.filterByPeriod`): Day = same calendar day, Week = not older than 7 days, Month = not older than 30 days; a pending createdAt counts as now.
- Cards (`AdminOrderListCard`) 16 below the toggle (assumed), sides 16, 10 apart, white, r6, card shadow, padding 12, newest first (collectionGroup):
  - Row 1: "Order ID " (400 14) + "#id" (#F5B800) · `StatusBadge` right (80 x 24 pill, 400 11 white: New #0047CC, Process #F5B800, Cancelled #F04C3B, Delivered #3DA34A).
  - Row 2 (8 below, assumed): date dd-MM-yyyy (#9AA0A6) | "Expected Delivery:" (#9AA0A6) 8 date (#090909).
  - Row 3: "Quantity:" count | "Total Amount:" "Rs 1,500". Small text Poppins 400 11.
  - "View Details" (400 10 #3DA34A) right-aligned, 8 below → admin Order Summary.
- Empty state: "No orders in this period".

### Layout: Admin Order Summary (`AdminOrderSummaryView`, /admin/order-summary)
- Top bar + "Order ID #id" exactly like the user Order Summary (back 52 at left 25, id 115 at left 27). No customer line (it would push the rows below Figma's 142).
- 9 below (Figma top 142): `OrderSummaryRow` per item + "Delivery Charges" (sides 18, 8 apart).
- 8 below: address card (row border #E5E5E5, r4, padding 12): "Add Delivery Address" (500 14) · 6 · address (400 13 #9AA0A6, line height 1.5).
- 16 below: "Delivery Instructions" (500 14, left 16) · 8 · instructions (400 13 grey, 1.5).
- 24 below: right-aligned "Total" (600 18 #008C8C) · 40 · amount. The stored `total` (seeded example 1947042: 3 x Rs 1,500 + Rs 1,500 delivery = Rs 6,000; Figma's "Rs 1,000" was a placeholder).
- 24 below Total (assumed): Figma "Order Status" dropdown (task 30, `SelectField` with `valueStyle`): label "Order Status" Poppins 400 10 #9AA0A6, field 16 from the sides, 48 high, r6, 1px #9AA0A6, current status (`StatusBadge.labelFor`) Poppins 400 12 #9AA0A6, keyboard_arrow_down. Tap → `ActionSheet` New / Process / Delivered / Cancelled → confirm ("Mark as New" texts assumed for new) → `AdminOrderActions.change(order, to, anyStatus: true)`: any OTHER status may be set here (the Dashboard / sheet buttons keep `canChange`), status + statusUpdatedAt written, not awaited, snackbar after. No bottom bar, no status badge.

### Layout: Deals (`DealsListView`, /admin/deals, drawer "Deals")
- Top bar like admin category products: back 40 · "Deals" · greenplus 40 x 40 (→ Create a Deal).
- `DealCard`s 16 below (assumed), sides 16, 10 apart: white, r6, card shadow, padding 10. Image 64 x 64 r6 (`AppImage`) · 10 · title (500 14) · 2 · item names (400 11 grey, max 2 lines) · 4 · final price (Prompt 500 16 teal) + old price struck (400 11 grey). Right: `Switch` (active #008C8C) · 8 (assumed) · edit circle (28, #CDE9E9, greenEdit.png) → Edit Deal.
- Switch → `updateDeal(isActive)` started, not awaited, no success snackbar (the switch already moved; errors still reported). Empty state "No deals yet. Tap + to add one.".

### Layout: Create a Deal / Edit Deal (`CreateDealView`, /admin/deal-form)
- Same frame as Add New Menu (top bar 56, subtitle, fields sides 22 with 14 between groups). Title "Create a Deal" / "Edit Deal" (assumed).
- Subtitle → fields 24 (assumed). Fields in order: Title (hint "Special Student Deal", required) · Upload Photo (`MenuPhotoBox`, 92 high) · Select Items (`SelectField`, hint "Select One", names comma-separated; at least 2 → "Select at least 2 items") · Set Price (hint "Rs 00.00", required) · Discount (less than the price).
- Select Items → `ProductPickerSheet` (bottom sheet, 80% high (assumed), padding 16): "Select Items" + "Done" (500 14 teal), `SearchField` ("Search items", assumed), checkbox rows (44, assumed) grouped by category; Done returns the ids in check order.
- Bottom bar "Create" / "Update" (sides 16, 46, r4, top 714); edit mode adds red "Delete Deal" (confirm). Save / delete follow the admin write pattern; a deal stores a copy of the item names (`itemNames`).

### Layout: Home "Deals" (user Home, above "Most Popular")
- Only while there are ACTIVE deals (Firestore deals with isActive, e.g. the seeded "Special Student Deal"). "Deals" (500 16) at left 26, same gap above as Most Popular; 12 below (assumed) a horizontal list (sides 18, 12 apart (assumed), 4 vertical room for the shadow).
- `HomeDealCard` 240 x 120, white, r8, card shadow, padding 10: image 100 x 100 r8 · 10 · title (500 13, max 2 lines), names (400 10 grey, max 2 lines), final price (Prompt 500 16 teal) + teal "+" (28, plus.png) → ONE cart line "Deal: title" at the deal's final price (cart id `deal-<id>`), snackbar "Added to cart".


## 4. Routes
| Constant | Path | View | Binding | Status |
|---|---|---|---|---|
| `AppRoutes.signIn` | /sign-in | SignInView | (AuthBinding, global) | matches Figma Dev Mode |
| `AppRoutes.signUp` | /sign-up | SignUpView | (AuthBinding, global) | matches Figma Dev Mode |
| `AppRoutes.adminShell` | /admin | AdminShellView (bottom nav Dashboard / Categories / Orders / Profile + drawer; Dashboard = AdminDashboardView, Figma "Home"; Categories = AdminCategoriesView; Orders / Profile "Coming soon") | AdminShellBinding (MenuService, OrderService, AdminShellController, AdminDashboardController, AdminCategoriesController) | `AdminMiddleware`: signed out → Sign In, not admin → /home |
| `AppRoutes.adminCategoryProducts` (argument: `CategoryProductsRoute.argumentsFor(categoryId, name)`) | /admin/category-products | AdminCategoryProductsView | AdminCategoryProductsBinding | `AdminMiddleware`; matches Figma "Categories / Pizza" (admin) |
| `AppRoutes.adminMenuForm` (argument: the ProductModel to edit, or `{'categoryId': id}` (`AddNewMenuController.addArguments`) to add with it preselected, or none) | /admin/menu-form | AddNewMenuView | AddNewMenuBinding | `AdminMiddleware`; matches Figma "Add New Menu" |
| `AppRoutes.adminOrderSummary` (argument: the OrderModel) | /admin/order-summary | AdminOrderSummaryView | AdminOrderSummaryBinding | `AdminMiddleware` |
| `AppRoutes.adminDeals` | /admin/deals | DealsListView | AdminDealsBinding | `AdminMiddleware`; drawer "Deals" |
| `AppRoutes.adminDealForm` (argument: the DealModel to edit, or none) | /admin/deal-form | CreateDealView | DealFormBinding | `AdminMiddleware` |
| `AppRoutes.adminNotifications` | /admin/notifications | AdminNotificationsView | AdminNotificationsBinding | `AdminMiddleware`; Dashboard bell; matches Figma "Notification" |
| `AppRoutes.adminFeedbacks` | /admin/feedbacks | AdminReviewsView | AdminReviewsBinding | `AdminMiddleware`; drawer "Feedbacks"; matches Figma "Review Screen" |
| `AppRoutes.adminSettings` | /admin/settings | SettingsView(admin: true) | SettingsBinding | `AdminMiddleware`; drawer "Setting" (task 30): the user Settings layout with only Change Password (→ PasswordManagerView), Delete Account, Log Out (no re-seed button: not in the Figma, task 31) |
| `AppRoutes.adminEditProfile` | /admin/edit-profile | AdminEditProfileView | AdminEditProfileBinding | `AdminMiddleware`; opened by the admin Profile pencil (task 29) |
| `AppRoutes.home` | /home | HomeView | HomeBinding | matches Figma Dev Mode; Cart tab = CartView (matches Figma "Cart"); Profile tab is a placeholder |
| `AppRoutes.categories` | /categories | CategoriesView | CategoriesBinding | matches Figma Dev Mode |
| `AppRoutes.categoryProducts` | /category-products (argument: `{'categoryId': id, 'category': name[, 'selectedProductId': id]}` (the id opens the sheet preselected); a plain name `String` is still accepted (legacy); built / read only by `CategoryProductsRoute`) | CategoryProductsView | CategoryProductsBinding | matches Figma "Categories / Pizza" |
| `AppRoutes.orderSummary` | /order-summary | OrderSummaryView | OrderBinding | matches Figma "Order Summary" |
| `AppRoutes.addDeliveryAddress` | /add-delivery-address | AddDeliveryAddressView | OrderBinding (same controller) | matches Figma "Add Delivery Address" |
| `AppRoutes.paymentMethods` | /payment-methods | PaymentMethodsView | OrderBinding (same controller) + permanent PaymentController | matches Figma "Payment methods" |
| `AppRoutes.addCard` | /add-card | AddCardView | (PaymentController, permanent) | matches Figma "Add Card" |
| `AppRoutes.paymentSuccessful` | /payment-successful | PaymentSuccessfulView | (PaymentController, permanent) | matches Figma "Payment Successfull" |
| `AppRoutes.editProfile` | /edit-profile | EditProfileView | EditProfileBinding | matches Figma "Edit Profile"; users AND admins (no middleware; admins: no address block) |
| `AppRoutes.settings` | /settings | SettingsView | SettingsBinding | matches Figma "profile (1/3)"; `UserOnlyMiddleware` |
| `AppRoutes.paymentMethods` + `{'fromSettings': true}` | /payment-methods | PaymentMethodsView (settings mode) | OrderBinding (+ ProfileService) | matches the Figma settings variant |
| `AppRoutes.passwordManager` | /password-manager | PasswordManagerView | PasswordManagerBinding | matches Figma "New Password"; users AND admins |
| `AppRoutes.address` | /address | AddressView | AddressBinding | matches Figma "Address"; `UserOnlyMiddleware` |
| `AppRoutes.addNewAddress` (argument: AddressModel to edit, none = add) | /add-new-address | AddNewAddressView | AddNewAddressBinding | matches Figma "Add New Address"; `UserOnlyMiddleware` |
| `AppRoutes.trackOrder` (argument: the OrderModel) | /track-order | TrackOrderView | TrackOrderBinding | matches Figma "Tracking Order_01" / "_02" |

The Profile tab of `/home` is ProfileView (Figma "User profile"), driven by ProfileController from HomeBinding.

Role guards: `UserOnlyMiddleware` (admins → /admin) is on /home (it holds the Cart tab), /categories, /category-products, /order-summary, /add-delivery-address, /payment-methods, /add-card, /payment-successful and /track-order. `AdminMiddleware` is on /admin and every /admin/... page. Both read the role cached in `AuthService.currentRole` (synchronous); the real protection is the Firestore rules.

Flow: Sign In → `Get.toNamed(signUp)`. Sign Up "Sign In" link → `Get.back()`. Successful sign-in/up → `Get.offAllNamed(RoleRouter.homeFor(role))`: admin → /admin, anything else → /home. Admin shell: bottom nav switches tabs (`AdminShellController.tabIndex`, IndexedStack, no route change); menu button → drawer (`Scaffold.of(context).openDrawer()`); drawer item → close drawer + `Get.toNamed(adminDeals / adminFeedbacks / adminSettings)`; drawer "Log Out" → confirm → `signOut()` + `Get.offAllNamed(signIn)`; dashboard Cancel → confirm → status `cancelled`; View Order → `Get.toNamed(adminOrderSummary, arguments: order)`. Home "See All" → `Get.toNamed(categories)`. Home category item / Categories card / Home "Most Popular" card → `CategoryProductsRoute.open(categoryId, categoryName)`; Home "Most Popular" "+" → `CategoryProductsRoute.open(product.categoryId, product.categoryName, selectedProductId: product.id)` (map argument; the sheet opens on that product); back button → `Get.back()`. Bottom nav switches tabs inside HomeView (`bottomNavIndex`, no route change). Cart back button and "Add More Food" → `HomeController.showHomeTab()`. Profile tab: back → Home tab; setting.png → `Get.toNamed(settings)` (Settings: Payment Method → Payment Methods settings mode → Proceed → Order Summary (cart has items) or back; Change Password → Password Manager → Update → back; Address → Address list → Add New Address / edit → Save → back; Delete Account → confirm → Sign In; Log Out → confirm → `signOut()` + `Get.offAllNamed(signIn)`); pencil → `Get.toNamed(editProfile)` (Update / back → `Get.back()`); History "Re-Order" → items added to the cart, Cart tab, snackbar "Items added to cart". Ongoing card → `Get.toNamed(trackOrder, arguments: order)`; back → `Get.back()`. Forgot Password (Sign In) → "Coming soon" snackbar. Order flow: Cart "Proceed to Order" → `Get.toNamed(orderSummary)` (empty cart → snackbar instead) → Continue → `Get.toNamed(addDeliveryAddress)` → Continue → `continueToPayment()`: empty address → red error, otherwise `Get.toNamed(paymentMethods)`. Payment Methods: card row (no card) / "Change" → `Get.toNamed(addCard)`; Add Card "Add New Card" → validate, save (last 4 only), select the card, `Get.back()`; close / system back → `Get.back()` and the form is wiped. "Pay & Confirm" → no method selected: snackbar "Select a payment method"; otherwise SAVE the order to users/{uid}/orders/{orderId} first (button spinner; on failure a red snackbar, cart kept, retry overwrites the same doc), then `placeOrder()` (clears the cart), reset the selection, `Get.offAllNamed(paymentSuccessful)`. Payment Successful "Back To Home" and the system back button → `Get.offAllNamed(home)`. Back on the order / payment screens → `Get.back()`.

## 5. Reusable widgets (`lib/widgets/`)
| Widget | Props | Notes |
|---|---|---|
| `CustomTextField` | label?, hint?, controller?, validator?, keyboardType?, textInputAction?, isPassword, width?, onFieldSubmitted?, focusNode?, obscureText?, onToggleObscure? | 18px label box above field (9px inset, 5px gap). 48px field. Password: eye icon 14px from the right edge. Obscure state is internal unless `obscureText` is given (controlled by an RxBool in `Obx`). Width defaults to the full padded width; half fields = `Expanded` in a Row (no label). Focus border = primary, error border = red. | `maxLines` (default 1; > 1 = fixed-height multi-line box of `fieldHeight`, admin Edit Profile Address 82 / 4 lines). Read-only fields show their own `inputStyle` greyed (#9AA0A6).
| `CustomButton` | text, onPressed, isLoading, height (48), radius (8), textStyle (`button`) | Full width, teal. Loading shows white 20px spinner and disables taps (keeps teal fill). |
| `LinkText` | text, onTap?, style (default `AppTextStyles.link`) | Underlined teal text. |
| `SegmentedToggle` | labels (2), selectedIndex, onChanged | Sign Up account type. 40 high, full width, border 1 #E0E0E0 r8, padding 3; sliding #008C8C pill r6 (`AnimatedAlign`) + `AnimatedDefaultTextStyle`, 200 ms. Segments are `Semantics(button, selected)`. |
| `AnimatedFormSection` | child, duration (200 ms) | AnimatedSize (top-aligned) for form parts that appear / disappear inside `AuthScaffold`. Reports at least its last laid-out height as its intrinsic height, so IntrinsicHeight never under-measures while a section shrinks (a plain AnimatedSize overflowed mid-animation on 360 x 640). |
| `AuthFooterText` | text, linkText, onLinkTap? | `footerText` + `LinkText(style: footerLink)`, centred in a 16px box. |
| `AuthScaffold` | children, footer | SafeArea(bottom: false) + LayoutBuilder + SingleChildScrollView + ConstrainedBox(minHeight) + IntrinsicHeight + Spacer. Footer bottom = max(63, system bottom inset) from the screen bottom; scrolls without overflow with the keyboard open. Wrap it in the view's `Form`. |
| `SectionHeader` | title, actionText?, onAction? | 24-high row: `sectionTitle` left; optional "See All" + chevron right. |
| `CategoryItem` | category, onTap? | 76 x 83: image 58 + 4 + centred label 21. Home list and inside `CategoryCard`. |
| `CategoryCard` | category, onTap? | #EBEBEB, r4, 114 high, image 16 from top. |
| `ProductCard` | product, onAdd?, onTap? | Fixed height `AppSizes.productCardHeight` (230); use as grid `mainAxisExtent`. `onTap`: whole-card InkWell ripple clipped to radius 8 (white fill on a `Material`, shadow on the outer box, same size); the "+" keeps its own tap. |
| `CustomBottomNavBar` | items (`BottomNavItem` icon = PNG path + label + activeColor), currentIndex, onTap | White, 70 + bottom inset, top shadow; icon + label tinted with the item's `activeColor` when active (Home #F5B800, Cart / Profile #008C8C), #9AA0A6 inactive. |
| `SearchField` | hint, controller?, onChanged? | 40 high, teal border r4, search.png prefix. |
| `AppIcon` | asset, size, color? | PNG icon from assets/icons; tint only when `color` is given. |
| `BackSquareButton` | onTap, size (36) | size x size rounded square, teal arrow_back_ios_new 16. Order screens pass 40. |
| `BackTitleBar` | title, onBack, buttonSize (36), centerTitle (true), titleStyle (`sectionTitle`), titleGap (11) | buttonSize-high row. Centred: title centred in the bar (wrap the bar in symmetric padding to centre it on the screen). Left: title `titleGap` after the button, vertically centred. Categories, Category Products, Cart, Order Summary (centred), Add Delivery Address (left). |
| `BottomActionPanel` | text, onPressed, height (118), buttonTop (20), header?, headerTop | Full-width #F3F3F3 panel, top radius 16, one CustomButton (48, r4, `continueButton`) 16 from the sides at buttonTop; optional header widget above it (Order Summary Total row). Use as `Scaffold.bottomNavigationBar` (keyboard covers it). All 5 order / payment screens use it. |
| `PaymentOptionBox` | child, selected | White, r8, 1px #F0F0F0 (teal when selected), shadow black 5% blur 8 (0,2); DecoratedBox + ClipRRect. |
| `PaymentOptionRow` | icon, label, height, iconLeft, labelLeft, onTap, selected, selectedTextTeal, trailing? | Tappable row: 20px PNG icon, label, optional trailing ("Change"), check_circle 18 12 from the right when selected. |
| `CircleCloseButton` | onTap | 42 #EEEEEE circle, black close icon 18. |
| `UserAvatar` | photoBase64, size, ring, ringColor (#008C8C), ringWidth (1.5), fallbackAsset? | Base64 photo via MemoryImage (decode cached until the string changes); empty / invalid → `fallbackAsset` (AssetImage, cover; key `avatar-fallback-asset`) if given, else grey circle + person icon. `ring`: ringWidth ringColor + 3 white gap inside `size`. Home 46 (no ring), Profile 92, Edit Profile 95; admin store photo: Profile tab 96 / Edit Profile 94 (2 #F5B800, zaraStore.png), drawer 48 (no ring, zaraStore.png). |
| `ProfileOrderCard` | order, now, onReOrder? | Profile order card (see layout); `onReOrder` adds the History Re-Order button. |
| `ActionSheet` / `SheetAction` | actions (icon, label, onTap, destructive) | White bottom sheet (top r16), 56px rows (assumed); a row closes the sheet, then runs. Edit Profile photo options. |
| `SettingsRow` | label, onTap, icon? / materialIcon?, chevron, divider | 62-high Settings row (see layout). |
| `AddressCard` | address, onEdit, onDelete | Address list card (see layout). |
| `BottomButtonBar` | text, onPressed, height (92), paddingH (25), isLoading | Plain white bottom bar with one 46-high r4 teal button at its top (`stButton`). |
| `AppDialogs` | `confirm(title, message, confirmText, destructive)` → bool, `info(title, message)`, `password(title, message)` → String? | White AlertDialogs, radius 12 (assumed). The password prompt owns its controller (disposed with the dialog). |
| `CustomTextField` (more props) | fieldHeight (48), fieldRadius (8), borderColor (#9AA0A6), eyeAsset?, eyeSize (20) | Password Manager: 44 / 6 / #E0E0E0 / viewpassword.png 18. Text stays centred: vertical padding = (fieldHeight − 18) / 2. |
| `PaymentOptionRow` (chevron) | chevron | Settings mode: yellow chevron 16, 14 from the right. |
| `CanteenMarker` / `DeliveryMarker` / `CourierMarker` | (none) | Track Order map markers (see layout). `DeliveryMarker` animates forever: tests must not `pumpAndSettle` on Track Order. |
| `ProfileOrderCard` (onTap) | onTap | Whole-card tap (Ongoing → Track Order). |
| `CustomTextField` (readOnly) | readOnly | Disabled, grey text (`readOnlyInput`), grey border (Edit Profile phone). |
| `BottomActionPanel` (isLoading) | isLoading | Spinner in the button (Pay & Confirm while saving). |
| `CustomTextField` (more props) | inputFormatters, hideText, labelStyle (`fieldLabel`), labelHeight (18), labelInset (9), labelGap (5) | Formatters (card number / expiry / CVV); `hideText` obscures without the eye toggle (CVV). Label params default to the auth screens; Add Card passes `cardFieldLabel` / 12 / 8 / 6. Border `gapPadding: 0` so the text is exactly 14 from the border. |
| `OrderSummaryRow` | label, amount | 46 high, white, 1px #E5E5E5, r4; label left (12), amount right (10). Uses DecoratedBox + Padding so the border doesn't shift the padding. |
| `BoxTextField` | controller, height, textAlign, hasError, onChanged? | Fixed-height multi-line box (expands), `deliveryBoxText`, inset 9/10, CustomTextField border colours, r8. The screen shows the error text itself (box height never changes). |
| `QuantityButton` | icon, size, iconSize, color, semanticLabel, onTap? | Filled circle with a white PNG glyph (minus / plus). Sheet: 24 / 14 / white 25%. Cart: 20 / 10 / teal. |
| `CartItemCard` | item, onIncrement?, onDecrement?, onRemove? | 98 high, white, 1px #E5E5E5, r6; image, name, bin, unit price, quantity row (see Cart layout). |
| `AppImage` | imageBase64?, imageAsset?, width, height, fit (cover), radius (0) | The ONLY way to show menu / cart images: base64 → MemoryImage (decode cached until the string changes), else asset, else #EEEEEE box + fastfood icon (0.4 x the shorter side, assumed). Used by CategoryItem, CategoryCard, ProductCard, CartItemCard. |
| `CustomButton` (colours) | backgroundColor (primary), borderColor? | Outlined / other fills (admin Cancel = white + 1px red border). Text colour comes from `textStyle`. |
| `OrderCardDetails` | order, now | Rows 2-3 of the Profile order card (date + items · total), shared by `ProfileOrderCard` and `AdminOrderCard`. |
| `ProfileOrderCard` (cancelled) | | Row 1 shows a red "Cancelled" label (`cancelledLabel`, Poppins 500 10 #F04C3B) for cancelled orders. |
| `StatCard` | label, value | Admin stat card: #E6F4F4, r8, shadow black 6% blur 8 (0,2 assumed), padding 12, label `statLabel` (400 12) top, value `statValue` (600 28 #008C8C) bottom. |
| `AdminOrderCard` | order, now, onCancel, onView | Admin "New Orders" card (see Admin Dashboard layout). |
| `ComingSoonBody` | header, footer? | Header, centred "Coming soon" text (`emptyState`) for placeholder tabs / screens, optional footer at the bottom (bottom safe area + 24; currently unused). |
| `SquareIconButton` | asset, iconSize, onTap, semanticLabel | Admin 40 x 40, r8, 1px #E0E0E0, white, untinted PNG centred (Dashboard menu 20, greenplus 18). |
| `BackTitleBar` (trailing) | trailing? | Widget at the right edge in centred mode (admin "+"). |
| `AdminCategoryCard` | name, itemCount, onTap, onLongPress | See Admin Categories layout. |
| `CategoryNameDialog` | title, initialName, validator, onSave(name, close) | See "Adding New Category". Owns its controller. `onSave` starts the write (not awaited) and calls `close` (pops with `true`); the dialog never waits for Firestore. |
| `ProductCard` (admin + discount) | onEdit? | `onEdit` swaps "+" for the edit circle; a discounted product shows the final price + struck old price (`oldPrice`, Poppins 400 11 #9AA0A6, 4 after: assumed). |
| `MenuPhotoBox` | onTap, imageBase64?, imageAsset? | See Add New Menu. |
| `SelectField` | label, hint, value?, errorText?, onTap | Add New Menu field look (label, 48 r6 box, arrow); error text below. |
| `CustomTextField` (styles) | hintStyle (`fieldHint`), inputStyle (`fieldInput`) | Vertical padding = (fieldHeight − ceil(line box)) / 2, so 11px styles still give exactly 48. |
| `ActionSheet` (no icon) | SheetAction.icon optional | Text-only rows (category picker); the sheet scrolls when rows don't fit. |
| `StatusBadge` | status | 80 x 24 r12 pill, Poppins 400 11 white; New #0047CC, Process #F5B800, Cancelled #F04C3B, Delivered #3DA34A (`labelFor` / `colorFor`). |
| `AdminOrderIdTitle` | order | "Order ID " + "#id" (#F5B800). Dashboard + Orders cards. |
| `AdminOrderListCard` | order, now, onViewDetails | See Admin Orders. |
| `DiscountPrice` | finalPrice, oldPrice? | Final price (Prompt 500 16 teal) + struck old price; ProductCard and DealCard. |
| `MenuTextField` | label, hint, controller, validator, digitsOnly, last | Add New Menu / Create a Deal field (label above, 48 r6). |
| `FormButtonBar` | text, onPressed, deleteText?, onDelete?, isLoading, buttonKey, deleteKey | Add New Menu / Create a Deal bottom bar (button top 714 + optional red delete text). |
| `EditCircleButton` / `AddCircleButton` | onTap | 28 circles: #CDE9E9 + greenEdit.png / teal + plus.png (ProductCard, DealCard, HomeDealCard). |
| `DealCard` | deal, onActiveChanged, onEdit | See Deals. |
| `HomeDealCard` | deal, onAdd | See Home "Deals". |
| `ProductPickerSheet` | products, categories, selectedIds | See Create a Deal; returns the ids via `Get.back(result:)`. |
| `SegmentedToggle` (N segments) | labels (2+), selectedIndex, onChanged | Pill width = 1 / labels.length; used with 2 (Sign Up) and 3 (Orders). |
| `SmallStatCard` | value, label, onTap | See Admin Dashboard small stat cards. |
| `ThumbImage` | size, imageBase64?, imageAsset?, radius, circle | Clipped `AppImage` (cover); no image → #98A8B8 box (Figma placeholder). Sheet rows, notification avatars / images, review avatars. |
| `OrdersSheet` (views/admin_dashboard) | kind (`OrdersSheetKind.running` / `requests`) | See Running Orders sheet. |
| `MenuPhotoBox` (height) | height (default 160) | Create a Deal uses 92. |

## 6. Auth & Firebase data model
### Authentication (phone + password)
Firebase has no phone+password provider, so **Email/Password** auth is used with a hidden pseudo email:
1. Strip all non-digits from the phone.
2. Normalise Pakistani numbers: leading `0` → `92` (`03001234567` → `923001234567`), and a 10-digit number starting with `3` gets a `92` prefix. `+923001234567` → `923001234567`.
3. Email = `<digits>@smartcanteen.app` (`AuthService.phoneToEmail`). The user never sees it.

Phone validation (`Validators.phone`): `03XXXXXXXXX`, `+923XXXXXXXXX` or `923XXXXXXXXX`, spaces and dashes ignored (so `+92300 1234567` works). Note: the Figma hint `+923000 0000000` shows 13 digits, but a real number has 12. Password: min 6 characters.

Error mapping (`AuthService._messageFor` → `AppStrings`):
| Code | Message |
|---|---|
| email-already-in-use | This phone number is already registered |
| invalid-credential, wrong-password, user-not-found, invalid-email | Incorrect phone number or password |
| weak-password | Password is too weak. Use at least 6 characters |
| network-request-failed, unavailable | No internet connection. Please try again |
| too-many-requests | Too many attempts. Please try again later |
| anything else | Something went wrong. Please try again |

### Roles (user / admin)
- Admins are NOT set by hand in the database anymore: they choose "Admin" on Sign Up and type the **admin access code**. The code exists ONLY in the published Firestore rules (never in Dart source, assets, tests, CLAUDE.md or this file); the app never checks it, the rules do.
- `users/{uid}.role`: `'user'` or `'admin'` (`UserModel.roleUser` / `roleAdmin`). Old accounts created before roles have no role field → read as `'user'` (`UserModel.fromMap`; unknown values → `'user'` too).
- `adminCode` is written once with an admin's profile (that is how the rules verify it). It is not part of `UserModel`, never read back, shown in any UI or logged. The code field is cleared after every failed attempt and on success.

**Sign-up** (`AuthService.signUp(user, password, {adminCode})`):
1. Create the Firebase Auth user (pseudo email). Auth errors → the table above.
2. Write `users/{uid}` (`writeUserDoc`): user → `role: 'user'`; admin → `role: 'admin'` + `adminCode`, no address (address fields '').
3. If the write fails, delete the just-created Auth user (`currentUser.delete()`; if even that fails, sign out) so no half-created account remains, and show: `permission-denied` on an admin sign-up → **"Invalid admin access code"**; anything else → the friendly error above.
4. On success the written role is cached (`AuthService.currentRole`) and the app routes by it.

**Role routing** (`RoleRouter`):
- After Sign In: `AuthService.signIn` returns the uid → `loadRole(uid)` reads `users/{uid}.role` (missing doc / field → user) → admin → `Get.offAllNamed(adminShell)`, otherwise `home`. If the role can't be read, the user is signed out again and the error is shown (an admin never lands in the user app by accident).
- After Sign Up: the role that was just written (equal to the doc's role).
- App start (`main.dart`): `AuthService` is put before `runApp`; `RoleRouter.initialRoute`: signed out → Sign In; signed in → `loadRole` → admin shell / home. If the read fails (Firestore tries its offline cache first) → home.
- The cached role is cleared on sign-out and account deletion. There is no role toggle on Sign In.
- Step methods `createAuthUser` / `writeUserDoc` / `deleteCreatedUser` are `@protected` so test fakes replace Firebase while the real `signUp` logic runs (`FakeAuthService` mirrors the rules with a FAKE code).

### Firestore: `users/{uid}` (doc id = Firebase Auth uid)
| Field | Type | Notes |
|---|---|---|
| uid | string | same as doc id |
| fullName | string | |
| phone | string | normalised, `+923001234567` |
| addressLine | string | |
| city | string | |
| state | string | |
| zipCode | string | |
| country | string | |
| createdAt | timestamp | `FieldValue.serverTimestamp()` on create |
| email | string | optional contact email ('' if none); NOT the hidden login pseudo email |
| photoBase64 | string | profile photo: gallery image (max 300 x 300, JPEG quality 70) as base64, max 500 KB encoded (bigger → "Photo is too large" snackbar, not saved). Field deleted when the photo is removed. Stored here because Firebase Storage needs a paid plan (doc limit 1 MiB). |

| defaultPaymentMethod | string | PaymentMethod enum NAME chosen in Settings → Payment Method ("card" / "paypal" / "applePay" / "googlePay"), '' = none. Never card data. |
| addressesSeeded | bool | set once the sign-up HOME address was created in users/{uid}/addresses (not part of UserModel; written by `AddressService`) |
| role | string | `'user'` or `'admin'`, written once at sign-up; missing on old accounts (= user). The user can never change it (rules). |
| adminCode | string | admins only: the code typed on Sign Up, verified by the rules at create time. Not in UserModel; never read, shown or logged. The user can never change it (rules). |
| businessName | string | admins (task 29): store / business name (admin Profile, drawer title). Missing = ''. Written by the admin Edit Profile and, only while empty, by seed v2. Not written by Sign Up. |
| address | string | admins (task 29): one-line / multi-line store address (admin Profile). Missing = ''. Users keep addressLine / city / state / zipCode / country. |

Edit Profile updates only fullName, email, addressLine, city, state, zipCode, country (`ProfileService.updateProfile`); photoBase64 is written separately (`updatePhoto`), defaultPaymentMethod by `updateDefaultPaymentMethod`. phone, uid and createdAt are never changed by the app after sign-up.

### Firestore: `users/{uid}/addresses/{id}` (auto id)
| Field | Type | Notes |
|---|---|---|
| type | string | uppercase ("HOME", "WORK", ...) |
| addressLine | string | required |
| city | string | required |
| state | string | |
| zipCode | string | |
| country | string | |
| createdAt | timestamp | `FieldValue.serverTimestamp()`; list order (oldest first); kept on edit |

### Account operations
- **Change password**: reauthenticate with the current password (pseudo email credential), then `updatePassword`. No reset email exists (pseudo email), so "Forgot Password?" points to the canteen admin.
- **Delete account** (Settings): confirm → if the last sign-in is older than 5 min, ask the password and reauthenticate FIRST (so nothing is deleted if it is wrong) → delete every doc in users/{uid}/orders and users/{uid}/addresses (batches of 400), then users/{uid} → delete the Auth user; if Firebase still answers requires-recent-login, ask the password, reauthenticate, retry → Sign In + snackbar "Account deleted". If the Auth user still can't be deleted after the data is gone, the app signs out and says so (sign in again and retry).

### Firestore: `users/{uid}/orders/{orderId}` (doc id = the 7-digit order id as a string; seeded orders: `seed_order_<orderId>`)
Read orders carry `OrderModel.docId` (the doc id, not stored) and are always addressed through `OrderModel.docKey` (docId, or the order id when unknown): `OrderService.updateStatus(userId, docKey, status)` / `watchOrder(uid, docKey)`. Lists key cards by `OrderModel.path` (`userId/docKey`, admin) or `docKey` (Profile).

| Field | Type | Notes |
|---|---|---|
| orderId | number | random 7-digit id (OrderController) |
| items | array of maps | `{name, price, quantity, image, productId}`; productId (cart item id) is an extra field so Re-Order merges with the same product |
| itemsCount | number | sum of quantities |
| subtotal | number | Σ price x quantity (PKR) |
| deliveryCharges | number | `AppConstants.deliveryCharges` (100) |
| total | number | subtotal + deliveryCharges |
| address | string | Add Delivery Address box (trimmed) |
| instructions | string | Delivery Instructions box (trimmed) |
| paymentMethod | string | `PaymentMethod` enum name only: card / paypal / applePay / googlePay. NEVER card data. |
| createdAt | timestamp | `FieldValue.serverTimestamp()` |
| expectedDeliveryMins | number | 20 |
| deliveryLat / deliveryLng | number \| null | device location at Pay & Confirm (geolocator, asks permission); null if refused / unavailable. Track Order uses it as the delivery point. |
| courierLat / courierLng | number (optional) | live courier position, written by a FUTURE rider app (never by this app). Track Order follows it live when present; otherwise it simulates the courier. |
| status | string | `new` (written at Pay & Confirm), `processing`, `delivered` or `cancelled` (`OrderStatus`). Changed only by admins. Missing on orders saved before statuses existed → read as `delivered`. |
| statusUpdatedAt | timestamp | `FieldValue.serverTimestamp()` at creation and on every status change |
| customerName / customerPhone | string | the customer's profile name / phone at Pay & Confirm (task 24; admin Order Summary line). Missing on older orders → the admin screen reads `users/{uid}` once. |

Canteen location: `AppConstants.canteenLocation` = LatLng(28.3808, 70.3745), the KFUEIT campus centre (Abu Dhabi Road, Rahim Yar Khan). PLACEHOLDER: refine to the canteen building later. Canteen name "Uttora Coffee House", courier "Robert F." and phone "+920000000000" are PLACEHOLDERS in `AppConstants` until restaurants / couriers come from the backend.

Saved by `OrderController.payAndConfirm()` via `OrderService.saveOrder` BEFORE the cart is cleared, with `status: new`. **Ongoing** = new + processing, **History** = delivered + cancelled (`OrderModel.split`, by status only). `ProfileController` listens to `orderBy('createdAt', descending: true)` and re-splits on every snapshot (no timer). History cards of cancelled orders show a small red "Cancelled" label (Poppins 500 10 #F04C3B, right of row 1); Re-Order works on them too.

**Admin reads / writes** (`OrderService`): `watchAllOrders()` = `collectionGroup('orders')` with NO filter / order (sorted newest first in Dart), so it needs **no Firestore index**; each `OrderModel.userId` comes from the doc path (`users/{uid}/orders/...`). `updateStatus(userId, docId, status)` (docId = `OrderModel.docKey`) sets `status` + `statusUpdatedAt` (starts at once; the Future is the server acknowledgement, never awaited by the UI: see Admin write pattern). If a collectionGroup query ever fails with "The query requires an index", the dashboard prints the full console link with `debugPrint` and shows the snackbar "Database index needed - see console" (`FirestoreErrors.indexLink`): **open that link once** in the Firebase console to create the index.

### Sample data in Firestore (`SeedService`, task 28)
The Figma example data is REAL Firestore data, written by `SeedService` (`lib/services/seed_service.dart`) from `SeedData` (`lib/data/seed_data.dart`). There is no in-memory sample and no "sample" fallback anywhere: every user and admin screen reads Firestore only, every action (Accept, Done, Cancel, delete review, deal switch / edit) writes Firestore for every doc, seeded or not, and the empty states show when a list is really empty. (`lib/data/sample_orders.dart`, `lib/data/admin_sample_data.dart`, `lib/data/sample_data.dart`, `AppConstants.showSampleData`, `AdminSampleStore`, `SampleChip`, `isSample` on the models and every "Sample data - not saved" branch are deleted.)
- **When:** automatically, ONCE, the first time an ADMIN opens the Dashboard (`AdminDashboardController.seedSampleData`, from `onInit`): it reads `meta/seed`; if `version` < `AppConstants.seedVersion` (currently **2**; v1 = task 28, v2 = task 29) it runs the seed with the signed-in admin's uid (`seed(adminUid: …)`; a v1 database runs the whole idempotent seed again, which also resets the seeded docs). While it runs a small non-blocking banner "Setting up sample data..." shows (teal #008C8C pill, r8, padding 16 x 10, white spinner 14 + 10 + Poppins 400 12 white, floating 16 above the bottom of the Dashboard tab; all assumed, no Figma frame). Nothing waits on it (the data is on screen from the local cache at once). An error → red snackbar "Sample data could not be saved" + the message, and `debugPrint('[Seed] failed: …')`; meta/seed is not written then, so the next Dashboard visit retries. **Raise `seedVersion` when `SeedData` changes** to seed again on every database.
- **Two demo accounts only** (`AppConstants.demoAdminPhone` = 03000000000, Urwa Jamil, admin; `AppConstants.demoUserPhone` = 03001111111, Ajwa Irfan, user; change the numbers there; compared with `AuthService.normalizePhone`, so 03000000000 == +923000000000 — `SeedService.isPhone`). The store seed above runs only when the signed-in admin is the demo admin (`SeedService.isDemoAdmin`), and the admin profile defaults ("Zara Store", email, address) are filled only on the demo admin. Every other admin sees the shared store data that already exists with their own empty profile; every other user starts with no orders.
- **Demo user orders:** `SeedService.runAfterSignIn(uid)` (fire-and-forget, errors → debugPrint) runs after Sign In, Sign Up and app start (`RoleRouter.initialRoute`). For the demo user with `users/{uid}.sampleOrdersSeeded != true` it calls `seedDemoUserOrders(uid)`: `users/{uid}/orders/seed_u_1..8` (set, never duplicated; orderIds 1947034..1947041; 3 x "Noodle Ex" Rs 500, noodles.png, itemsCount 3, total 1500, delivery 0, expectedDeliveryMins 20, address = profile `addressLine`, instructions = profile `instructions`, paymentMethod 'card', `isSample: true`); seed_u_1..4 `processing` (Ongoing, 5 / 10 / 15 / 20 min ago), seed_u_5..8 `delivered` (History, 1..4 days ago); then `sampleOrdersSeeded = true`.
- **Cleanup of older versions** (same hook): a NON-demo user with `sampleOrdersSeeded == true` gets `seed_u_1..8` deleted and the flag removed; a NON-demo admin whose `businessName` is "Zara Store" gets every profile field still equal to its seeded default cleared to ''.
- **`meta/seed`** = `{version: int, seededAt: timestamp}`, written in the SAME batch as the data (so it is recorded exactly when the data is).
- **Re-seed:** there is NO re-seed button in the app (removed in task 31: not in the Figma). To seed again, raise `AppConstants.seedVersion` (the next admin Dashboard visit re-runs the idempotent seed) or delete `meta/seed` in the Firebase console. `SeedService.seed()` is still callable from code / tests.
- **Idempotent:** every seeded doc has a FIXED id starting with `seed_` and is written with `set(merge)`; the legacy menu keeps its old ids (see Menu). Reviews: the rules let admins create and delete reviews but not update them, so the seed first deletes the existing `seed_review_*` docs (one read with `whereIn` on the doc id + one batch) and creates them again in the main batch.
- **One run:** 1) `categories.limit(1)` read (empty → the legacy menu is written too); 2) delete the existing seed reviews; 3) ONE batch (about 70 writes, limit 500): the admin's empty profile fields (v2) · legacy menu (only if empty) · delete the old pizza docs `peri-peri-pizza-small-0..3` · Breakfast / Noodles categories + the seeded products · the deal · 7 users · 17 orders · 9 reviews · meta/seed. The Future completes on the server acknowledgement.
- **Normal users:** a user who signs up starts with an EMPTY order history (Profile Ongoing / History show "No ongoing orders" / "No past orders"); they only ever see their own `users/{uid}/orders`. The seeded orders belong to the sample customers and show on the admin side only (Dashboard, Orders, Order Summary, Running Orders / Order Requests sheets, Notifications). Nobody can sign in as a sample customer (no Auth account).
- **Not in Firestore:** the cart (in memory; still the TEMPORARY `DemoCart` 2 x Noodle Ex, see Progress).
- **Times** are relative to the seed time, so the Day / Week / Month filter and "20 min ago" work right after seeding (raise `seedVersion` to refresh them later). Reviews 1-5 keep the Figma date 20/12/2020.

Deal `deals/seed_deal_student`: "Special Student Deal" = Peri Peri Pizza Small (`seed_pizza_1`) + Zinger Burger (`zinger-burger-0`), price 900, discount 100 (pays Rs 800), imageAsset bigpizza.png, active, createdAt = seed time.

Sample customers `users/{id}` (role `'user'`, `isSample: true`, NO adminCode, no Auth account; address = addressLine "6Q68+7FM, Tullamulla", city "Saloora", state "Jammu and Kashmir", zipCode "191201", country "" → joined "6Q68+7FM, Tullamulla, Saloora, Jammu and Kashmir, 191201"; createdAt = seed time):
| id | fullName | phone | email |
|---|---|---|---|
| seed_user_albert_flores | Albert Flores | +000 000 0000 00 | albertflores@mail.com |
| seed_user_steve_harvey | Steve Harvey | +923000000001 | '' |
| seed_user_tanbir_ahmed | Tanbir Ahmed | +923000000002 | '' |
| seed_user_salim_smith | Salim Smith | +923000000003 | '' |
| seed_user_royal_bengol | Royal Bengol | +923000000004 | '' |
| seed_user_pabel_vuiya | Pabel Vuiya | +923000000005 | '' |
| seed_user_bessie | Bessie Cooper (v2) | +923000000006 (assumed) | '' |

Orders `users/{customer}/orders/seed_order_<orderId>` (all: the Figma address + instructions "Please deliver the package to the following address: 6Q68+7FM, Tullamulla, Saloora, Jammu and Kashmir, 191201. Ensure that the recipient is available to receive the package and confirm delivery upon arrival.", paymentMethod "card", expectedDeliveryMins 20, customerName / customerPhone, no delivery location; item lines carry the seeded productId; "ago" = before the seed time):
| orderId | customer | status | created | status changed | items | delivery | total |
|---|---|---|---|---|---|---|---|
| 1947034 | Albert Flores | new | 5 min ago | 5 min ago | 3 x Noodle Ex (Rs 500) | 0 | 1,500 |
| 1947035 | Albert Flores | new | 3 h ago | 3 h ago | 3 x Noodle Ex | 0 | 1,500 |
| 1947036 | Albert Flores | processing | 45 min ago | 40 min ago | 3 x Noodle Ex | 0 | 1,500 |
| 1947037 | Albert Flores | processing | 1 day ago | 1 day − 5 min | 3 x Noodle Ex | 0 | 1,500 |
| 1947038 | Albert Flores | delivered | 1 day 4 h ago | 1 day 3 h ago | 3 x Noodle Ex | 0 | 1,500 |
| 1947039 | Albert Flores | delivered | 2 days ago | 2 days − 30 min | 3 x Noodle Ex | 0 | 1,500 |
| 1947040 | Albert Flores | delivered | 4 days ago | 4 days − 30 min | 3 x Noodle Ex | 0 | 1,500 |
| 1947041 | Albert Flores | delivered | 6 days ago | 6 days − 30 min | 3 x Noodle Ex | 0 | 1,500 |
| 1947042 | Steve Harvey (admin Order Summary example) | new | 10 min ago | 10 min ago | 3 lines of 3 x Noodle Ex (Rs 1,500 each) | 1,500 | 6,000 |
| 1947043 | Tanbir Ahmed | processing | 25 min ago | 20 min ago | 1 x Chicken Thai Biriyani | 0 | 600 |
| 1947044 | Salim Smith | processing | 35 min ago | 30 min ago | 1 x Chicken Bhuna | 0 | 300 |
| 1947045 | Pabel Vuiya | processing | 50 min ago | 45 min ago | 1 x Vegetarian Poutine | 0 | 350 |
| 1947046 | Steve Harvey | processing | 1 day ago | 1 day − 10 min | 1 x Turkey Bacon Strips | 0 | 450 |
| 1947047 | Albert Flores | processing | 2 days ago | 2 days − 10 min | 1 x Veggie Burrito | 0 | 400 |
| 1947048 | Tanbir Ahmed | new | 20 min ago | 20 min ago | 1 x Chicken Thai Biriyani | 0 | 600 |
| 1947049 | Pabel Vuiya | new | 18 min ago | 18 min ago | 1 x Veggie Burrito | 0 | 400 |
| 1947050 | Royal Bengol | cancelled | 30 min ago | 20 min ago | 1 x Noodle Ex | 0 | 500 |

Result right after seeding: Dashboard 17 received / 4 completed, RUNNING ORDERS 07 (5 Breakfast + Albert's 2), ORDER REQUEST 05, 5 New Orders cards; Notifications: 5 x "Placed a new order", Royal Bengol "agreed to cancel" (20 min ago), 9 reviews "left a N star review" (Salim Smith's newest, 20 min ago; Bessie Cooper "left a 4.5 star review" x 3). Admin Profile rating: 39.5 / 9 = "4.4".

Reviews `reviews/{id}` (userId = the customer's seed id, no photo):
| id | userName | title | rating | text | createdAt |
|---|---|---|---|---|---|
| seed_review_1 | Salim Smith | Great Food and Service | 5 | "This Food so tasty & delicious. Breakfast so fast Delivered in my place. Chef is very friendly. I'm really like chef for Home Food Order. Thanks." | 20/12/2020 12:00 |
| seed_review_2 | Albert Flores | Awesome and Nice | 4 | "This Food so tasty & delicious. Breakfast so fast Delivered in my place." | 20/12/2020 11:59 |
| seed_review_3 | Steve Harvey | Awesome and Nice | 4 | "This Food so tasty & delicious." | 20/12/2020 11:58 |
| seed_review_4 | Tanbir Ahmed | Awesome and Nice | 4 | (medium text) | 20/12/2020 11:57 |
| seed_review_5 | Royal Bengol | Awesome and Nice | 4 | (short text) | 20/12/2020 11:56 |
| seed_review_6 | Salim Smith | Great Food and Service | 5 | (long text) | seed time − 20 min |
| seed_review_bessie_1..3 (v2) | Bessie Cooper | Trendy Threads | 4.5 | "I recently visited Trendy Threads, and I must say, it was an amazing experience! The selection of clothes and accessories was impressive and the staff were very helpful." | Jan 24, 2024 12:00 / 11:59 / 11:58 |

**Admin profile defaults (v2):** the SEEDING admin's own `users/{uid}` gets `businessName` "Zara Store", `email` "albertflores@mail.com", `address` "6Q68+7FM, Tullamulla, Saloora, Jammu and Kashmir, 191201" ONLY for the fields that are missing or blank (`SeedData.adminFieldsToFill`, one `get` of the doc before the batch, then set(merge) of those fields in the same batch). Filled fields, the phone, role and adminCode are never written; a missing admin doc is not created; no photo is stored (the store photo default is the asset zaraStore.png).

**Tests:** `test/seed_service_test.dart` runs the real `SeedService` on `fake_cloud_firestore` (counts, meta/seed, idempotency (3 runs), fixed ids, Figma values, an existing menu kept + old pizzas removed, re-seed resets a status and re-creates a deleted review, a real user untouched; v2: only the admin's empty fields, phone / role untouched, missing admin doc not created, v1 → v2 runs once). Widget tests use `FakeSeedService` (`upToDate` = meta/seed current (default), `writeGate`, `failNext`, `seedCalls`) and `seedFakes()` (puts the state after a seed into the fakes). `test/no_sample_fallback_test.dart` fails if any sample fallback identifier comes back into `lib/`.

### Firestore: `reviews/{id}` (auto id, task 27)
| Field | Type | Notes |
|---|---|---|
| userId | string | author uid |
| userName | string | shown on Reviews / Notifications (missing → "Customer") |
| userPhotoBase64 | string? | author photo (base64), optional |
| title | string | |
| rating | number 1-5 | double since task 29 (halves, e.g. 4.5); old docs store an int (still read); clamped on read and write (missing → 5). Admin Profile shows the average (`ReviewModel.average`, one decimal); Reviews shows half stars (`Icons.star_half`); notifications "left a 4.5 star review" (`Formatters.ratingShort`). |
| text | string | |
| createdAt | timestamp | serverTimestamp on create |
`ReviewModel` (`lib/models/review_model.dart`), `ReviewService.watchReviews()` (whole collection, sorted newest first in Dart; no index) and `deleteReview(id)` (admin, write pattern). **No user screen writes reviews yet** (no Figma frame for it): until one exists, the seeded `seed_review_*` docs are the only reviews.

### Local: `lastSeenNotificationsAt`
shared_preferences key `lastSeenNotificationsAt` (ms since epoch) on the admin's device, via `NotificationSeenService` (GetxService, lazyPut fenix in AdminShellBinding). Set when Notifications opens; the bell dot shows while a `new` order is newer than it.

### Menu (Firestore, `MenuService`)
Top-level collections, readable by every signed-in user, writable only by admins. Lists are ordered by `createdAt` (oldest first); the products of one category use a single `where('categoryId')` sorted in Dart (no composite index).

`categories/{id}` (`CategoryModel`)
| Field | Type | Notes |
|---|---|---|
| name | string | |
| imageAsset | string \| null | bundled image (seeded categories), e.g. `assets/images/pizza.png` |
| imageBase64 | string \| null | admin upload (wins over imageAsset) |
| createdAt | timestamp | list order; `serverTimestamp()` when not set |

`products/{id}` (`ProductModel`)
| Field | Type | Notes |
|---|---|---|
| name | string | |
| categoryId | string | `categories/{id}` |
| categoryName | string | copy of the category name (Category Products title) |
| price | number | int PKR |
| discount | number | int rupees off, default 0, always less than price (admin form). Users pay `finalPrice` = price − discount (clamped to 0..price); `hasDiscount` when finalPrice < price |
| imageAsset / imageBase64 | string \| null | as categories |
| isAvailable | bool | default true; unavailable products are hidden in the user app |
| createdAt | timestamp | list order |

`deals/{id}` (`DealModel`): `{title, productIds (array, 2+), itemNames (array, copy of the product names at save time), price, discount (rupees off, < price), imageAsset?, imageBase64?, isActive, createdAt}`. Users pay `finalPrice` = price − discount (never below 0). Admin: Deals list (active switch) + Create a Deal / Edit Deal (`addDeal` with a local id, `updateDeal`, `deleteDeal`, all via `fireAndReport`). User Home shows the active deals; "+" adds one cart line "Deal: title" (id `deal-<id>`) at `finalPrice`.

**Seeded menu** (`SeedService`, see "Sample data in Firestore" above; replaces the old one-time `MenuService.seedIfEmpty` / `MenuSeed`, both deleted):
- **Legacy menu**, written only when `categories` is EMPTY (an existing database already has it, possibly edited by an admin, so it is never overwritten): categories Pizza (`pizza`, pizza.png), Burger (`burger`, burger.png), Shawarma (`shawarma`, shwarma.png), Rolls (`rolls`, rolls.png), Drinks (`drinks`, no image → placeholder, no products), createdAt = seed time + 0..4 ms; 4 products each (ids `<name-slug>-0..3`, createdAt 1 ms apart): Burger "Zinger Burger" 450 burger.png, Shawarma "Chicken Shawarma" 350 shwarma.png, Rolls "Chicken Roll" 300 rolls.png.
- **Always** (fixed ids, set merge):
  | Doc | Category | Product | Price | Image |
  |---|---|---|---|---|
  | products/seed_pizza_1..4 | Pizza (`pizza`) | Peri Peri Pizza Small | 500 | bigpizza.png |
  | categories/seed_breakfast | Breakfast | | | none (placeholder) |
  | products/seed_breakfast_1..5 | Breakfast | Chicken Thai Biriyani · Chicken Bhuna · Vegetarian Poutine · Turkey Bacon Strips · Veggie Burrito | 600 · 300 · 350 · 450 · 400 | none (placeholder) |
  | categories/seed_noodles | Noodles | | | noodles.png |
  | products/seed_noodle_ex | Noodles | Noodle Ex | 500 | noodles.png |
- The old pizza docs `peri-peri-pizza-small-0..3` are DELETED (replaced by `seed_pizza_1..4`). The seeded pizzas are dated 2020-01-01 (+ 0..3 ms) so they stay the 4 oldest products = Home "Most Popular"; Breakfast / Noodles and their products are dated after the legacy menu (seed time + ms), so they come last in the lists. A fresh database ends with 7 categories and 22 products.

**Admin write pattern (all admin writes: categories, menu items, deals, order status; also Edit Profile Update / photo for every role).** A Firestore write Future completes only when the SERVER acknowledges it; the change itself is applied to the local cache (and every listener) at once. The UI must NEVER await it (it would spin forever offline or on a slow link; this was the "Adding New Category" bug):
1. Validate first, locally (loaded lists only, no reads).
2. Start the write: service methods begin it synchronously and return the acknowledgement Future. New docs get their id locally (`collection.doc()` + `set`, never `add`); `renameCategory` takes the product ids from the loaded list (no query before the batch).
3. `FirestoreWrites.fireAndReport(write, close:, successTitle:, successMessage:)`: attaches the error handler immediately (debugPrint + red snackbar with the real message: `FirestoreErrors.writeMessage`, permission-denied → "You don't have permission", network → "No internet connection…"), then `close` (pop the dialog via its own Navigator, or `Get.back()` for a screen), THEN the success snackbar (after closing, so `Get.back()` can't dismiss it). `isSaving` is only set around the synchronous start; a `_closed` flag stops double taps.
4. Debug builds: `debugLogWriteSync(ref, label)` listens once to the doc with `includeMetadataChanges: true` and prints "[Firestore] <label> (<path>): synced to server" when `hasPendingWrites` becomes false, or "still pending after 15 s".
Not covered: the seed (`SeedService`: automatic run shows only a banner, nothing waits on it) and the user's own Pay & Confirm order save (awaited on purpose so a failure keeps the cart).

**Admin writes:** `createCategory(name)` (no image), `renameCategory(id, name, productIds)` (batch: the category + those products' `categoryName`), `deleteCategory` (the UI allows it only with 0 products), `addProduct` / `updateProduct` (update never touches `createdAt`) / `deleteProduct`. Admin photos: gallery max width 600, JPEG 70, base64 max 700 KB (`AppConstants.menuPhoto*`) in `imageBase64`.

**Discounts (user side):** `ProductCard` shows `finalPrice` (Prompt 500 16 #008C8C) and, when discounted, the old price struck through (Poppins 400 11 #9AA0A6); the add-to-cart sheet total, `CartItem.fromProduct` (unit price = finalPrice), cart, Order Summary and the saved order totals all use the final price. A cart line keeps the price it was added with.

**User side** (UI unchanged; controllers subscribe in `onInit`, cancel in `onClose`):
- `HomeController`: `categories` (horizontal list) and `popularProducts` = `pickPopular` = the first 4 AVAILABLE products (oldest first: the 4 pizzas after the seed; no popularity data yet).
- `CategoriesController`: the real categories in the grid (the Figma repeats are gone) + live search; `itemCounts` (categoryId → number of products with that categoryId, `countByCategory`, `itemCount(id)`; not displayed yet).
- `CategoryProductsController`: `watchProductsByCategory(categoryId)`; only available products; opens the add-to-cart sheet on `selectedProductId` once the products arrive.
- Images: everywhere through `AppImage` (base64 → MemoryImage with cached decode, else asset, else #EEEEEE box + fastfood icon).
- `CartItem { id (= product id), name, price (unit, int PKR), image (asset path or ''), imageBase64? (cart display only, never copied into orders), quantity (>= 1) }`, immutable with `copyWith(quantity)`, `lineTotal`, `fromProduct`, `toMap` / `fromMap`. Cart is in memory only (TEMPORARY 2 x "Noodle Ex" seed from `DemoCart.items()`).
- `CartController`: `items` (RxList), `addItem(product, [qty = 1])` merges the same product id (qty < 1 ignored), `increment(id)`, `decrement(id)` (min 1), `remove(id)`, `totalItems` (sum of quantities), `totalPrice` (sum of price x qty), `clear()`, `proceedToOrder()` (→ Order Summary; empty → snackbar).
- `OrderController` (`OrderBinding`, shared by Order Summary, Add Delivery Address and Payment Methods):
  - `orderId`: random 7-digit number (1000000–9999999), generated once in the constructor (when Order Summary opens); shown as `orderIdText` "#1947034". Not checked for uniqueness (no backend yet).
  - `items` (live from `CartController`), `deliveryCharges` = `AppConstants.deliveryCharges` = **100 (Figma shows a placeholder amount)**, `itemsTotal`, `total = Σ(price x qty) + deliveryCharges`.
  - `formatRs(int)` (static): "Rs 1,500", thousands separators, no decimals (negative → "Rs -1,500").
  - `addressController` prefilled on init from the signed-in user's Firestore profile (`AuthService.currentUid` + `getUserData`): "addressLine, city, state, zipCode, country", empty parts skipped (`formatAddress`); never overwrites text the user already typed.
  - `instructionsController` = `instructionsFor(address)`: "Please deliver the package to the following address: ‹address›. Ensure that the recipient is available to receive the package and confirm delivery upon arrival." (empty when the address is empty). It follows every address change until the user types in the instructions box (`onInstructionsChanged` → `instructionsEdited`).
  - `continueToPayment()`: empty address → `addressError` ("Please enter a delivery address", red under the box, cleared as soon as the address has text) and returns false; otherwise `Get.toNamed(paymentMethods)`.
  - `payAndConfirm()`: no `PaymentController.selected` → snackbar "Select a payment method" / "Choose your card or another payment option."; otherwise `placeOrder()`, `PaymentController.resetSelection()`, `Get.offAllNamed(paymentSuccessful)`.
  - `placeOrder()`: only empties the cart (the order itself is saved before it by `OrderService.saveOrder`). No payment is processed (planned: a real payment provider).
- `PaymentController` (**permanent**, registered in `AppBinding`; **DEMO, no real payment processing**):
  - `enum PaymentMethod { card, paypal, applePay, googlePay }`; `selected` (`Rxn<PaymentMethod>`, single choice; reset after a successful payment).
  - `savedCard` (`Rxn<SavedCard>`): `SavedCard { holderName, last4, expiry }` only, no `toMap`, `toString()` = "SavedCard(**** ‹last4›)". In memory only (not persisted).
  - Add Card form: `holderController`, `numberController`, `expiryController`, `cvvController`, `formKey` (renewed on every clear). `onAddNewCard()` = show errors + `saveCard()` + `Get.back()`. `saveCard()` validates with `Validators` (holder required; number exactly 16 digits; expiry "MM/YYYY", month 01–12, not before the current month; CVV 3–4 digits), keeps holder / last 4 / expiry, selects the card and calls `clearCardForm()`.
  - **Security:** the full card number and CVV exist only in the Add Card text fields while typing. They are wiped on save and whenever Add Card is left (close button, system back: `PopScope` → `clearCardForm()`), never stored in `SavedCard`, never sent to Firestore, never logged. Tests assert this.
  - Input formatters (`utils/input_formatters.dart`): `CardNumberInputFormatter` (digits only, max 16, space every 4), `ExpiryDateInputFormatter` (digits only, max 6, "/" inserted after the month once the year starts), `CvvInputFormatters.all` (digits only, max 4).
  - `onCardRowTap()` (no card → `openAddCard()`, else select), `openAddCard()` (clears the form, opens Add Card), `goBack()`, `backToHome()` (`Get.offAllNamed(home)`).
- `CategoryProductsController`: `categoryId` + `categoryName` + `preselectedProductId` from `Get.arguments` via `CategoryProductsRoute.parse` (`{categoryId, category[, selectedProductId]}`, or a legacy name `String` that filters all products by `categoryName`); live `items` (available products of the category; the sheet opens on `preselectedProductId` when it arrives), `query` + `filtered` (live, case-insensitive on product name), `selectedProduct` (`Rxn<ProductModel>`, non-null = sheet open), `quantity` (RxInt, starts 1, min 1), `total` (price x quantity), `addToCart()`.

### Security rules (published)
```
match /users/{uid} {
  function isOwner() {
    return request.auth != null && request.auth.uid == uid;
  }
  allow read, delete: if isOwner();
  // Create: role 'user', or role 'admin' with the secret admin code.
  allow create: if isOwner() && (
    request.resource.data.role == 'user' ||
    (request.resource.data.role == 'admin' &&
     request.resource.data.adminCode == '<ADMIN_CODE>')
  );
  // Update: never the role or the admin code.
  allow update: if isOwner() &&
    !request.resource.data.diff(resource.data).affectedKeys()
      .hasAny(['role', 'adminCode']);
  match /{document=**} {
    allow read, write: if isOwner();
  }
}

// Admin side (published by the owner; equivalent):
function isAdmin() {
  return request.auth != null &&
    get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
}
match /users/{uid} {
  allow read: if isAdmin();
  // Sample customers (SeedService): other users' docs, role 'user' only.
  allow create, update: if isAdmin() && request.auth.uid != uid &&
    request.resource.data.role == 'user';
}
match /users/{uid}/orders/{orderId} { allow write: if isAdmin(); }
match /{path=**}/orders/{orderId}   { allow read: if isAdmin(); }   // collectionGroup('orders')
match /categories/{id} { allow read: if request.auth != null; allow write: if isAdmin(); }
match /products/{id}   { allow read: if request.auth != null; allow write: if isAdmin(); }
match /deals/{id}      { allow read: if request.auth != null; allow write: if isAdmin(); }
match /reviews/{id}    { allow read, delete: if isAdmin();
                         allow create: if request.auth != null; }  // admins too (seed)
match /meta/{id}       { allow read, write: if isAdmin(); }        // meta/seed
```
Admin rules (published by the owner; 2026-12-10, extended 2026-12-11 for the seed): admins can read all users and all orders (collectionGroup `orders`), create / update OTHER users' `users/{uid}` docs with role `'user'` only (the sample customers), write any `users/{uid}/orders` (status changes, seeded orders), write `categories` / `products` / `deals`, create and delete `reviews` (no update: the seed deletes and re-creates its reviews) and read / write `meta/{id}` (`meta/seed`). `categories`, `products` and `deals` are readable by every signed-in user. The dashboard's collectionGroup query has no filter / order, so no index is needed today; if a future query fails with "requires an index", the app prints the console link (see Admin reads / writes) and **the link must be opened once** to create the index.
Published by the owner (2026-12-10, replacing the 2026-11-27 version): `users/{uid}` can be created by its owner only with role `'user'`, or role `'admin'` when the document also contains `adminCode` equal to a secret code that exists ONLY in the Firestore rules. A user can never change their own role or adminCode afterwards. The user keeps full access to their own subcollections (orders, addresses). **`<ADMIN_CODE>` is a placeholder: the real code must never appear in the repo.** The exact rules text is not in the repo; the block above is the equivalent of what the owner published. App consequences: only Sign Up writes the whole user doc (`set`); every later write is a field `update` or `set(merge)` that leaves role / adminCode alone. An old doc without role cannot get one added (that would change `role`), so old accounts stay users. The seed never writes an `adminCode` and never touches a real user's doc or orders.

## 7. Progress
- [x] pubspec: get, firebase_core, firebase_auth, cloud_firestore, flutter_svg; assets registered
- [x] Poppins registered (pubspec `fonts:`), google_fonts removed, theme/text styles use `fontFamily: 'Poppins'`
- [x] Poppins TTF files present in assets/fonts/ (Regular/Medium/SemiBold/Bold, verified as real TrueType)
- [x] Fields/buttons fill padded width (no fixed 298)
- [x] lib/ folder structure, utils, widgets, CLAUDE.md, SPEC.md
- [x] Firebase init in main.dart (flutterfire configured); initial route by auth state
- [x] Validators: required, phone (PK), password (min 6)
- [x] UserModel (toMap / fromMap)
- [x] AuthService (pseudo-email phone login, sign up + Firestore profile, sign out, getUserData, error mapping)
- [x] AuthController + AuthBinding; HomeController + HomeBinding
- [x] SignInView, SignUpView: functional with validation, loading, error snackbars
- [x] Sign Up: Figma field order + hints
- [x] Sign In / Sign Up pixel-matched to Figma Dev Mode (tops, sizes, colors, text styles); every gap calculated from Figma tops in `AppSizes`
- [x] Footer pinned at Figma top 733 (63 above screen bottom) on both screens (`AuthScaffold`); footer font = system sans 14 (Figma Helvetica)
- [x] Prompt-Medium registered (family `Prompt`, 500) for product name + price
- [x] CategoryModel, ProductModel, CatalogService (mock data; replaced by Firestore `MenuService` in task 21)
- [x] HomeController (live Firestore user header incl. photo, time-of-day greeting, categories, popular products, bottom-nav index; logout moved to ProfileController) + HomeBinding
- [x] CategoriesController (grid items, live case-insensitive search) + CategoriesBinding
- [x] HomeView matches Figma Dev Mode (header, categories, Most Popular grid, fixed CustomBottomNavBar)
- [x] CategoriesView matches Figma Dev Mode (back button, search, grid, empty state)
- [x] **All 4 screens done: Sign In, Sign Up, Home, Categories**
- [x] Figma PNG icons (bell, bottom nav, plus, search) via `AppIcon`; Material kept only for eye/eye-slash, chevron right, back arrow, avatar fallback
- [x] CartItem model + CartController (permanent, `AppBinding`), temporary 2 x Noodle Ex seed
- [x] CategoryProductsController + CategoryProductsBinding; route `/category-products` (argument = category name), opened from Home categories and Categories cards
- [x] CategoryProductsView matches Figma "Categories / Pizza" (top bar, search, 165-wide ProductCard grid from top 161, sliding add-to-cart sheet with quantity pill + ADD TO CART)
- [x] CartView matches Figma "Cart" (cards, bin, quantity, Add More Food, Proceed to Order, empty state); replaces the Cart placeholder tab
- [x] Per-tab bottom-nav active colour (Home #F5B800, Cart / Profile #008C8C); back button 36 x 36 (`BackTitleBar` shared by 3 screens)
- [x] Tests (43, all pass): previous 25 + CartController unit tests (add/merge, increment, decrement min 1, remove, totals, seed) + Category Products / sheet / Cart Figma positions, interactions, navigation, cart persistence, no overflow at 375 x 812 and 360 x 640 (sheet open, list scrolled)
- [x] Home Most Popular product cards use bigpizza.png (category items keep pizza.png); tested
- [x] `flutter analyze`: no issues
- [x] Lato-Regular registered (family `Lato`, 400); `deliveryBoxText` style + colour + padding tokens for Add Delivery Address; tests now 46 (all pass)
- [x] OrderController (order id, totals, formatRs, address prefill from Firestore profile, instructions sync, placeOrder) + OrderBinding (shared by both order routes); `AppConstants.deliveryCharges` = 100
- [x] OrderSummaryView matches Figma "Order Summary" (40px back button, Order ID, rows, Total panel, Continue at 713)
- [x] AddDeliveryAddressView matches Figma "Add Delivery Address" (left-aligned title, two Lato boxes, justified instructions, error under the address, Continue at 713); scrolls with the keyboard, no overflow
- [x] Cart "Proceed to Order" → Order Summary (empty cart → snackbar); Continue → Add Delivery Address → place order → Home, cart cleared
- [x] Tests (66, all pass): + OrderController unit tests (formatRs, total, prefill, sync, validation) + order flow widget tests (Figma positions, flow, error, back, no overflow at 375 x 812 and 360 x 640 incl. keyboard)
- [x] PaymentController (permanent; selected method, saved card with last 4 only, Add Card form + validators + formatters, form wiped on save / leave) + PaymentModels
- [x] BottomActionPanel (118 / button 714 default) used by all 5 order / payment screens; old BottomPanel removed (Order Summary and Add Delivery Address keep their Figma 150 / 119 heights)
- [x] PaymentMethodsView, AddCardView, PaymentSuccessfulView match Figma; flow Address → Payment Methods → (Add Card) → Pay & Confirm → Payment Successful → Home (button + system back)
- [x] Tests (95, all pass): + card formatters / validators, PaymentController security (no full number / CVV kept), payment flow widget tests (Figma positions on all 3 screens, selection, add card, close wipes form, success, system back), no overflow at 375 x 812 and 360 x 640
- [x] Add Card alignment fixed: symmetric 40 padding (fields stretch), labels above fields via CustomTextField label params (12 box, inset 8, gap 6), 24 / 16 rhythm, Expire / CVV Row of Expanded; CustomTextField `gapPadding: 0` (text 14 from the border on Sign In / Sign Up / Add Card). Tests 101, all pass; payment no-overflow checks also at 411 x 891
- [ ] Same 4px Material 3 gapPadding in `BoxTextField` (address text renders 13 from the border, spec 9) and `SearchField` (hint 4px right of spec): left as is on purpose (screens asked to stay unchanged); fix with `gapPadding: 0` when approved
- [x] UserModel email + photoBase64; ProfileService, OrderService, PhotoService (image_picker; iOS NSPhotoLibraryUsageDescription)
- [x] Orders saved to users/{uid}/orders/{orderId} on Pay & Confirm (before clearing the cart; spinner; error keeps the cart)
- [x] ProfileView (Figma "User profile"): live header with photo, Ongoing / History tabs from the live orders stream (re-split every minute while needed), order cards, Re-Order, settings → Logout (moved from the old placeholder tab, now deleted)
- [x] EditProfileView (Figma "Edit Profile"): prefilled fields, read-only phone + helper, validation, Update, photo choose / remove (500 KB limit, spinner); Home header shows the photo
- [x] Profile sample orders (4 per tab, only while the tab has no real orders; `AppConstants.showSampleData` switch) + settings icon 20 x 20 in a 40 x 40 tap area. Tests 132, all pass
- [x] Tests (129, all pass): + split / mapping / helpers unit tests, profile + edit profile widget tests, no overflow at 375 x 812 and 360 x 640
- [ ] Remove the temporary cart seed; persist cart
- [ ] Real payment provider (tokenised cards only, never raw numbers), order status now set by admins (the 20-minute rule is gone; Track Order steps 2 / 3 are still timed from statusUpdatedAt), unique order ids (random 7 digits now)
- [x] Home "Most Popular": card tap → Category Products (same as Categories "Pizza"), "+" → same screen with the sheet preselected; `ProductModel.category`; shared `CategoryProductsRoute`; card ripple (r8). Tests 211, all pass
- [x] Sen variable font registered (family `Sen`): sheet price = Sen 400 28 / 1.0 at Figma top 655 (box 34); ADD TO CART = Sen 700 14, letter spacing 0.5; tested (font family, weight, wght variation, position)
- [x] User avatar: the user's own photo (base64) with a grey person fallback (no static user_avatar.png needed)
- [x] Move categories/products to Firestore (+ rules) (task 21)
- [x] Settings (Payment Method / Change Password / Address / Delete Account / Log Out), Payment Methods settings mode + default method (saved + preselected at checkout), Password Manager, Address list (HOME seeded once), Add / Edit Address, account deletion with reauthentication. Tests 173, all pass
- [ ] Forgot Password: no self-service reset (pseudo email); the admin resets passwords (dialog says so). A real reset needs a backend / admin tool.
- [ ] Use saved addresses at checkout (Add Delivery Address still prefills from the profile)
- [x] Track Order (Figma Tracking_01 / _02): real map (flutter_map + CARTO), OSRM road route with dashed fallback, canteen / delivery (pulsing) / courier markers, live courier from the order doc or simulation, ETA + timeline, courier call, permission / offline handling; delivery location saved at Pay & Confirm. Tests 203, all pass
- [ ] Rider app writing courierLat / courierLng; real canteen coordinates, canteen name and courier details from the backend
- [ ] OSRM public demo server is for light use only: move to a self-hosted / paid routing service before release
- [x] Roles: Sign Up "User" | "Admin" toggle (animated, admin form = name / phone / password / admin access code), admin code verified only by the Firestore rules, failed profile write deletes the new Auth user ("Invalid admin access code" for a wrong code), role-based routing after Sign In / Sign Up / app start, `AdminMiddleware` + `UserOnlyMiddleware`, `UserModel.role` (old accounts = user). Tests 234, all pass (toggle geometry / styles / form switching / no overflow on every animation frame at 375 x 812 and 360 x 640, signUp cleanup with a fake, role routing, middlewares, admin log out)
- [x] Admin side (task 21): menu moved to Firestore (`categories` / `products` / `deals`, `MenuService` streams + admin CRUD, one-time `MenuSeed` when an admin opens the dashboard, `CatalogService` deleted, user controllers stream it, `AppImage`); order `status` + `statusUpdatedAt` (Ongoing = new + processing, History = delivered + cancelled, red "Cancelled" label, samples only while the user has no real orders, Track Order steps from the status); admin shell (bottom nav, gradient drawer with placeholder screens + Log Out), Admin Dashboard (live counts and New Orders from collectionGroup, Cancel / View Order, index-link handling). Tests 251, all pass (seed, status split, dashboard counts, Figma positions, drawer geometry, no overflow)
- [x] Admin Categories flow (task 22): Categories tab (live counts, search, add / rename / delete with the empty-only rule), "Adding New Category" dialog with empty / duplicate validation, admin category products (edit circles, + → Add New Menu preselected), Add New Menu / Edit Menu (photo upload 600 / 70 / 700 KB, category picker, price / discount validation, Update, Delete Item); discounts applied on the user side (final + struck old price, cart / order totals). Tests 281, all pass (category validation, discount maths, flows, Figma positions, no overflow at 375 x 812 and 360 x 640 incl. keyboard)
- [x] Admin writes never block on the server acknowledgement (task 23): `FirestoreWrites.fireAndReport` for add / rename / delete category, add / edit / delete menu item, order Cancel; local doc ids; debug sync log; permission-denied message. Tests 284, all pass (incl. a fake write that never completes: dialog and Add New Menu still close with their snackbar; a rejected write still shows the error)
- [x] Admin Orders + Order Summary + Deals (task 24): Orders tab (Day | Week | Month filter, status badges, View Details), admin Order Summary (customer line, address card, instructions, Total, Accept / Cancel / Mark as Delivered with confirm, live status), Deals list (active switch, edit) + Create a Deal / Edit Deal (item picker, 2+ items, price / discount, Delete Deal), user Home "Deals" (+ adds the deal to the cart), Figma sample data (8 orders, 1200 / 1100, sample deal; `AppConstants.showSampleData`; never written), orders store customerName / customerPhone. Tests 310, all pass
- [x] Admin account (task 25): Edit Profile without the address block for admins (non-blocking save + photo), drawer header with the admin's photo, Settings / Address / Add New Address user-only, role-guard tests for every route in both directions. Tests 323, all pass
- [x] Figma-only clean-up (task 26): admin Order Summary without status buttons / badge / customer line (controller methods kept, unwired; status changes only via Dashboard "Cancel"), sample orders with three "Noodle Ex (3)" lines, admin Profile tab back to a "Coming soon" placeholder. Tests 319, all pass
- [x] Admin activity screens (task 27): Dashboard RUNNING ORDERS / ORDER REQUEST cards + Running Orders / Order Requests sheet (Done → delivered, Accept → processing, Cancel → cancelled; `canChange` now also allows processing → cancelled), Notifications (bell + unseen red dot, Messages "Coming soon"), Reviews (drawer Feedbacks, delete), `reviews` model / service, samples. Tests 337, all pass
- **Admin side complete** (task 30). Intentionally NOT built (not relevant to the canteen): Riders, Help Center, Best / Least Selling, Product Details.
- [x] Admin Profile tab (Figma "Supplier profile") + admin Edit Profile (Business Name) + drawer header businessName / store photo + seed v2 (task 29). Tests 370, all pass
- [x] Task 30: Riders removed (drawer item, route, placeholder use); admin Settings = SettingsView(admin: true) (Change Password, Delete Account, Log Out; the debug-only Re-seed button was removed in task 31); admin Order Summary "Order Status" dropdown (New / Process / Delivered / Cancelled → confirm → status + statusUpdatedAt, not awaited, snackbar after). flutter analyze clean; test suite not re-run in this task.
- [ ] User screen that writes a review (`reviews` create is allowed by the rules; no Figma frame yet)
- [ ] Notifications "Messages" tab (no chat yet)
- [ ] Order status buttons on the admin Order Summary (waiting for a Figma design; controller methods ready)
- [x] Figma example data is real Firestore data (task 28): `SeedService` / `SeedData` (meta/seed, version 1, automatic on the first admin Dashboard visit with a non-blocking banner, "Re-seed sample data" in admin Setting), every in-memory sample + fallback removed, real Dashboard counts, actions write Firestore for every order / review / deal. Tests 349, all pass
- [ ] Remove the TEMPORARY in-memory `DemoCart` (2 x Noodle Ex) once the cart is persisted (the only example data not in Firestore)
- [ ] Admin: availability toggle for products (isAvailable is respected but has no editor yet); category images (new categories show the placeholder)
- [ ] Admin: Orders / Profile tabs, Deals / Riders / Feedbacks / Setting screens, admin Order Summary (all "Coming soon"); Deals editor
- [x] Admin moves orders to `processing` / `delivered` / `cancelled` (task 27: Running Orders / Order Requests sheet; Dashboard Cancel)
