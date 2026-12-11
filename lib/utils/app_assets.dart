/// Paths of every file in assets/. Never hardcode an asset path inside a view.
/// Both folders are registered in pubspec.yaml (assets/images/, assets/icons/).
class AppAssets {
  AppAssets._();

  static const String _images = 'assets/images';
  static const String _icons = 'assets/icons';

  // Images
  static const String logo = '$_images/logo.png'; // shop illustration (Sign In)
  static const String pizza = '$_images/pizza.png';
  static const String burger = '$_images/burger.png';
  static const String shwarma = '$_images/shwarma.png';
  static const String rolls = '$_images/rolls.png';

  /// Product card image on the Category Products grid (136 x 136).
  static const String bigPizza = '$_images/bigpizza.png';

  /// Track Order: restaurant thumbnail (file name spelled "restuarant")
  /// and courier photo (capital R / I, keep the exact file names).
  static const String restaurantThumb = '$_images/restuarantImage.png';
  static const String courierPhoto = '$_images/RobertImage.png';

  /// Cart item image ("Noodle Ex" demo item, 80 x 80).
  static const String noodles = '$_images/noodles.png';

  /// Payment Successful confetti illustration (222 x 208).
  static const String congratulations = '$_images/congratulations.png';

  // assets/images/user_avatar.png does not exist yet: the Home header shows
  // a grey CircleAvatar with AppIcons.avatarFallback instead.

  // Icons (Figma exports, PNG). Render with the AppIcon widget.
  /// Black bell + yellow dot. No tint.
  static const String iconNotification = '$_icons/notification.png';

  /// Bottom nav. Tinted by state (active #F5B800, inactive #9AA0A6).
  static const String iconHome = '$_icons/home.png';
  static const String iconCart = '$_icons/cart.png';
  static const String iconProfile = '$_icons/profile.png';

  /// White plus glyph (no circle). Always drawn on a teal/translucent circle:
  /// product card add button, quantity buttons (sheet + cart). No tint.
  static const String iconPlus = '$_icons/plus.png';

  /// White minus glyph (no circle), paired with [iconPlus]. No tint.
  static const String iconMinus = '$_icons/minus.png';

  /// Red trash can (cart item delete). No tint.
  static const String iconBin = '$_icons/bin.png';

  /// Payment Methods (all multi-colour / fixed colour: never tint).
  static const String iconCard = '$_icons/card.png'; // yellow card
  static const String iconPaypal = '$_icons/paypal.png';
  static const String iconApple = '$_icons/apple.png'; // black
  static const String iconGoogle = '$_icons/google.png';

  /// Profile: edit profile (pencil) and settings (gear). No tint.
  static const String iconPencil = '$_icons/pencil.png';
  static const String iconSetting = '$_icons/setting.png';

  /// Settings rows (all black, fixed colour: never tint).
  static const String iconPaymentFile = '$_icons/blackfile.png';
  static const String iconLock = '$_icons/blacklock.png';
  static const String iconLocation = '$_icons/location.png';
  static const String iconDeleteAccount = '$_icons/blackbin.png';

  /// Chevrons: black (Settings rows), yellow (Payment Methods settings mode).
  static const String iconForwardBlack = '$_icons/blackforward.png';
  static const String iconForwardYellow = '$_icons/yellowforward.png';

  /// Address card edit (blue). Delete uses the red [iconBin].
  static const String iconEditBlue = '$_icons/blueedit.png';

  /// Track Order timeline states (fixed colours, never tint).
  static const String iconStepDone = '$_icons/stepdone.png';
  static const String iconStepActive = '$_icons/stepactive.png';
  static const String iconStepPending = '$_icons/steppending.png';

  /// Track Order: white back chevron (dark circle), white phone (orange
  /// call button).
  static const String iconBackWhite = '$_icons/whitebackward.png';
  static const String iconPhoneWhite = '$_icons/whitephone.png';

  /// Password field eye-slash (grey), shown while the text is hidden.
  static const String iconViewPassword = '$_icons/viewpassword.png';

  /// Search icon including its teal circle. No tint.
  static const String iconSearch = '$_icons/search.png';

  // ───────── Admin ─────────

  /// University logo (admin Dashboard header, 48 x 48 circle).
  static const String uniLogo = '$_images/uniLogo.png';

  /// Admin Dashboard header: menu button glyph (20) and the bell (24).
  /// Fixed colours, no tint.
  static const String iconLeftMenu = '$_icons/leftMenu.png';
  static const String iconNotification2 = '$_icons/notification2.png';

  /// Admin bottom nav (tinted by state: active #008C8C, inactive #9AA0A6).
  static const String iconDashboard = '$_icons/dashboard.png';
  static const String iconCategories = '$_icons/categories.png';
  static const String iconOrders = '$_icons/orders.png';
  static const String iconProfile2 = '$_icons/profile2.png';

  /// Admin Profile (Figma "Supplier profile"): rating star (12 header, 10
  /// reviews) and the Google Maps directions button (22). Fixed colours,
  /// no tint.
  static const String iconYellowStar = '$_icons/yellowStar.png';
  static const String iconRoundedDirection = '$_icons/roundedDirection.png';

  /// Default store photo (admin Profile / Edit Profile / drawer) while the
  /// admin has no photoBase64. Asset fallback only, never stored.
  static const String zaraStore = '$_images/zaraStore.png';

  /// Admin side drawer items + Log Out (tinted white).
  static const String iconDeals = '$_icons/deals.png';
  static const String iconRiders = '$_icons/riders.png';
  static const String iconFeedbacks = '$_icons/feedbacks.png';
  static const String iconSettings = '$_icons/settings.png';
  static const String iconLogout = '$_icons/logout.png';

  /// Admin add / edit (green, fixed colour). Used by the next admin screens.
  static const String iconGreenPlus = '$_icons/greenplus.png';
  static const String iconGreenEdit = '$_icons/greenEdit.png';

  // Icons that still have no PNG are Material icons: see AppIcons.
}
