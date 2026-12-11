import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_sizes.dart';

/// All text styles (Figma Dev Mode values). Never build a TextStyle in a view.
///
/// Poppins is bundled (weights 400/500/600/700 only; never use w100–w300).
/// The auth footer uses Helvetica in Figma, which Android doesn't have, so it
/// uses [footerFontFamily] (Roboto on Android, the system sans on iOS).
class AppTextStyles {
  AppTextStyles._();

  /// Font family registered in pubspec.yaml.
  static const String fontFamily = 'Poppins';

  /// Stand-in for Figma's Helvetica (footer only).
  static const String footerFontFamily = 'Roboto';

  /// "Sign In" / "Sign Up": Poppins 500, 24/36, #090909.
  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontTitle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.title,
  );

  /// Button text: Poppins 400, 16/24, #FFFFFF.
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontButton,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Label above a field: Poppins 400, 12, #8E8E8E, 18px box.
  static const TextStyle fieldLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontLabel,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.label,
  );

  /// Hint inside a field: Poppins 400, 12, #9AA0A6 (vertically centred).
  static const TextStyle fieldHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontHint,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Typed text: Poppins 400, 12, #090909.
  static const TextStyle fieldInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontInput,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Validation error under a field (not in Figma).
  static const TextStyle fieldError = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontError,
    fontWeight: FontWeight.w400,
    color: AppColors.error,
  );

  /// "Forgot Password?": Poppins 400, 12, #008C8C, underlined, 18px box.
  static const TextStyle link = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontLink,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.primary,
  );

  /// Footer normal text ("Don't have an account?"):
  /// Helvetica → system sans, 400, 14, line height 1.0, #090909.
  static const TextStyle footerText = TextStyle(
    fontFamily: footerFontFamily,
    fontSize: AppSizes.fontFooter,
    fontWeight: FontWeight.w400,
    height: AppSizes.footerLineHeight,
    color: AppColors.text,
  );

  // ───────────────────────── Home / Categories ─────────────────────────

  /// Product name + price font (bundled, weight 500 only).
  static const String productFontFamily = 'Prompt';

  /// Home header name: Poppins 500, 16, #F5B800.
  static const TextStyle userName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontUserName,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.accent,
  );

  /// Home header city: Poppins 400, 12, #9AA0A6.
  static const TextStyle userCity = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCity,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// "Hey Steve, ": Poppins 400, 14, #090909.
  static const TextStyle greeting = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontGreeting,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "Good Afternoon!": Poppins 600, 14, #090909.
  static const TextStyle greetingBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontGreeting,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "Categories" section header / Categories screen title:
  /// Poppins 500, 16, #090909 (24px box).
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSectionTitle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "Most Popular": Poppins 500, 16, line height 1.0, #090909.
  static const TextStyle sectionTitleTight = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSectionTitle,
    fontWeight: FontWeight.w500,
    height: 1.0,
    color: AppColors.text,
  );

  /// "See All": Poppins 400, 14, #090909.
  static const TextStyle seeAll = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSeeAll,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Category label: Poppins 400, 14, #090909, centred, 21px box.
  static const TextStyle categoryLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCategory,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Product name: Prompt 500, 12, line height 1.5, #292526.
  static const TextStyle productName = TextStyle(
    fontFamily: productFontFamily,
    fontSize: AppSizes.fontProductName,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.productName,
  );

  /// Price "Rs 500": Prompt 500, 16, line height 1.0, #008C8C.
  static const TextStyle productPrice = TextStyle(
    fontFamily: productFontFamily,
    fontSize: AppSizes.fontPrice,
    fontWeight: FontWeight.w500,
    height: 1.0,
    color: AppColors.primary,
  );

  /// Bottom nav label: Poppins 400, 10 (colour set per state).
  static const TextStyle navLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontNavLabel,
    fontWeight: FontWeight.w400,
  );

  /// Search hint: Poppins 400, 10, #9AA0A6.
  static const TextStyle searchHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSearchHint,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Typed search text: Poppins 400, 12, #090909 (assumed).
  static const TextStyle searchInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSearchInput,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "No category found" / placeholder tabs: Poppins 400, 14, #9AA0A6.
  static const TextStyle emptyState = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontEmptyState,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Footer link ("Sign up" / "Sign In"): same font, #008C8C, underlined.
  static const TextStyle footerLink = TextStyle(
    fontFamily: footerFontFamily,
    fontSize: AppSizes.fontFooter,
    fontWeight: FontWeight.w400,
    height: AppSizes.footerLineHeight,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.primary,
  );

  // ───────────────────────── Sign Up account-type toggle ─────────────────────────

  /// Selected segment: Poppins 500, 14, white (on #008C8C). Line height
  /// not in the spec: 1.5 like the other Poppins styles.
  static const TextStyle toggleSelected = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontToggle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Unselected segment: Poppins 400, 14, #090909.
  static const TextStyle toggleUnselected = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontToggle,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  // ───────────────────────── Category Products sheet ─────────────────────────

  /// Sen (assets/fonts/Sen-Variable.ttf, wght axis 400–800), sheet price
  /// and ADD TO CART only. It is a variable font registered as one asset,
  /// so every Sen style sets BOTH `fontWeight` and
  /// `fontVariations: [FontVariation('wght', n)]` with the same value.
  static const String senFontFamily = 'Sen';

  // ───────────────────────── Add Delivery Address ─────────────────────────

  /// Lato (assets/fonts/Lato-Regular.ttf, weight 400 only): Add Delivery
  /// Address boxes only. Never use another Lato weight.
  static const String latoFontFamily = 'Lato';

  /// Text inside both Add Delivery Address boxes (address + delivery
  /// instructions): Lato 400, 12, line height 1.4, letter spacing 0.12,
  /// #1D1D1D. Delivery Instructions uses TextAlign.justify.
  static const TextStyle deliveryBoxText = TextStyle(
    fontFamily: latoFontFamily,
    fontSize: AppSizes.fontDeliveryBox,
    fontWeight: FontWeight.w400,
    height: AppSizes.deliveryBoxLineHeight,
    letterSpacing: AppSizes.deliveryBoxLetterSpacing,
    color: AppColors.deliveryBoxText,
  );

  // ───────────────────────── Order Summary ─────────────────────────

  /// "Order ID ": Poppins 400, 12, #090909.
  static const TextStyle orderIdLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderId,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "#1947034": Poppins 400, 12, #F5B800.
  static const TextStyle orderIdValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderId,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.accent,
  );

  /// Row label "Noodle Ex (3)" / "Delivery Charges": Poppins 400, 14,
  /// #090909.
  static const TextStyle orderItemName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderItem,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Row amount "Rs 1,500": Poppins 600, 11, #9AA0A6.
  static const TextStyle orderItemAmount = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderAmount,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Panel "Total" and its amount: Poppins 600, 18, #008C8C.
  static const TextStyle orderTotal = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderTotal,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );

  /// "Continue" (both order screens): Poppins 500, 16, white.
  static const TextStyle continueButton = proceedButton;

  // ───────────────────────── Add Delivery Address ─────────────────────────

  /// Left-aligned app-bar title "Add Delivery Address": Poppins 400, 16,
  /// #090909.
  static const TextStyle appBarTitleLeft = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAppBarTitle,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Box labels "Add Delivery Address" / "Delivery Instructions":
  /// Poppins 400, 12, #9AA0A6.
  static const TextStyle deliveryLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderId,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  // ───────────────────────── Payment ─────────────────────────

  /// "Credit & Debit Card" / "More Payment Options": Poppins 400, 16,
  /// #090909.
  static const TextStyle paymentHeading = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontPaymentHeading,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Option text "Add Card" / "Paypal" ...: Poppins 400, 12, #6B6B6B.
  static const TextStyle paymentOption = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontPaymentOption,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.paymentText,
  );

  /// Selected option text: same, #008C8C.
  static const TextStyle paymentOptionSelected = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontPaymentOption,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );

  /// "Change" link on the saved card: Poppins 400, 12, #008C8C (no
  /// underline).
  static const TextStyle changeLink = paymentOptionSelected;

  /// Add Card field labels: Poppins 400, 12, line height 1.0 (12px box),
  /// #9AA0A6.
  static const TextStyle cardFieldLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontLabel,
    fontWeight: FontWeight.w400,
    height: AppSizes.acLabelLineHeight,
    color: AppColors.hint,
  );

  /// "Congratulations!": Sen 700 (wght 700), 22, #181C2E.
  static const TextStyle successTitle = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontSuccessTitle,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    height: AppSizes.psTitleLineHeight,
    color: AppColors.successTitle,
  );

  /// Subtitle: Sen 400 (wght 400), 13, line height 1.5, #A0A5BA.
  static const TextStyle successSubtitle = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontSuccessSubtitle,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    height: AppSizes.lineHeight,
    color: AppColors.successSubtitle,
  );

  // ───────────────────────── Profile ─────────────────────────

  /// Header name: Poppins 500, 16, #008C8C.
  static const TextStyle profileName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontProfileName,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );

  /// Header email / phone: Lato 400, 11, #090909 (line height 1.5,
  /// assumed).
  static const TextStyle profileDetail = TextStyle(
    fontFamily: latoFontFamily,
    fontSize: AppSizes.fontProfileDetail,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Header address: Lato 400, 10, #9AA0A6 (max 2 lines).
  static const TextStyle profileAddress = TextStyle(
    fontFamily: latoFontFamily,
    fontSize: AppSizes.fontProfileAddress,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Tabs "Ongoing" / "History": Poppins 500, 12 (active #008C8C).
  static const TextStyle tabActive = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontTab,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );

  /// Inactive tab: #9AA0A6.
  static const TextStyle tabInactive = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontTab,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Order card "Order ID ": Poppins 400, 14, #090909.
  static const TextStyle orderCardIdLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderCardId,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Order card "#1947034": Poppins 400, 14, #F5B800.
  static const TextStyle orderCardIdValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderCardId,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.accent,
  );

  /// Card labels (date, "Expected Delivery:", "Items", "Total Amount:"):
  /// Poppins 400, 11, #9AA0A6.
  static const TextStyle orderCardMeta = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderCardMeta,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Card values ("20 Mins", item count, total): Poppins 500, 11, #090909.
  static const TextStyle orderCardValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrderCardMeta,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "Re-Order" button: Poppins 600, 11, white.
  static const TextStyle reorderButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontReorder,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Action sheet row ("Logout", "Choose from gallery"): Poppins 500, 14,
  /// #090909 (assumed).
  static const TextStyle sheetAction = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontEmptyState,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Destructive sheet row ("Logout", "Remove photo"): red.
  static const TextStyle sheetActionDestructive = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontEmptyState,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.error,
  );

  // ───────────────────────── Edit Profile ─────────────────────────

  /// Read-only field text (Phone Number): Poppins 400, 12, greyed #9AA0A6.
  static const TextStyle readOnlyInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontInput,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// "Phone number can't be changed": Poppins 400, 10, #9AA0A6.
  static const TextStyle helperText = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontHelper,
    fontWeight: FontWeight.w400,
    height: AppSizes.helperLineHeight,
    color: AppColors.hint,
  );

  /// "Update": Poppins 500, 16, white.
  static const TextStyle updateButton = proceedButton;

  // ───────────────────────── Settings screens ─────────────────────────

  /// Plain bottom buttons ("Proceed to Payment", "Update Password", "Add
  /// New Address", "Save"): Poppins 500, 14, white.
  static const TextStyle stButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontStButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Settings row label: Poppins 500, 12, #090909.
  static const TextStyle settingsRow = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSettingsRow,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Password Manager labels: Poppins 400, 12, line height 1.0, #090909.
  static const TextStyle passwordLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontLabel,
    fontWeight: FontWeight.w400,
    height: 1.0,
    color: AppColors.text,
  );

  /// "Forgot Password?" (Password Manager): Poppins 400, 10, #008C8C,
  /// underlined.
  static const TextStyle forgotSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontForgotSmall,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.primary,
  );

  /// Address card type ("HOME"): Poppins 500, 10, #090909.
  static const TextStyle addressType = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAddressType,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Address card text: Poppins 400, 10, line height 1.5, #6B6B6B.
  static const TextStyle addressText = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAddressText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.addressText,
  );

  /// Add New Address labels: Poppins 400, 10 (line height 1.2), #9AA0A6.
  static const TextStyle addressFieldLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: AppSizes.anLabelLineHeight,
    color: AppColors.hint,
  );

  /// Dialog title / body / buttons (assumed).
  static const TextStyle dialogTitle = sectionTitle;
  static const TextStyle dialogBody = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontInput,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle dialogAction = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontStButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );
  static const TextStyle dialogActionDestructive = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontStButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.error,
  );

  /// Sheet total "Rs 500": Sen 400 (wght 400), 28, line height 1.0, #181C2E.
  static const TextStyle sheetTotal = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontSheetTotal,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    height: AppSizes.sheetTotalLineHeight,
    color: AppColors.sheetTotal,
  );

  /// Quantity inside the teal pill: Poppins 600, 14, white.
  static const TextStyle sheetQuantity = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSheetQuantity,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// "ADD TO CART": Sen 700 (wght 700), 14, white, letter spacing 0.5.
  static const TextStyle addToCart = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontAddToCart,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    height: AppSizes.lineHeight,
    letterSpacing: AppSizes.addToCartLetterSpacing,
    color: AppColors.white,
  );

  // ───────────────────────── Cart ─────────────────────────

  /// Cart item name: Poppins 500, 15, #090909.
  static const TextStyle cartItemName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCartName,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Cart item unit price "Rs 500": Poppins 600, 10, #1E4FA3.
  static const TextStyle cartItemPrice = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCartPrice,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.cartPrice,
  );

  /// Cart item quantity: Poppins 500, 16, #090909.
  static const TextStyle cartQuantity = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCartQuantity,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "Add More Food": Poppins 500, 14, #008C8C, no underline.
  static const TextStyle addMoreFood = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAddMore,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );

  /// "Proceed to Order": Poppins 500, 16, white.
  static const TextStyle proceedButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontProceed,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  // ───────────────────────── Track Order (all Sen) ─────────────────────────
  // Sen is variable: every style sets fontWeight + the matching wght.

  static const List<FontVariation> _sen400 = [FontVariation('wght', 400)];
  static const List<FontVariation> _sen700 = [FontVariation('wght', 700)];

  /// "Track Order": Sen 400, 17, #181C2E.
  static const TextStyle trackTitle = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToTitle,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    color: AppColors.trackDark,
  );

  /// Canteen name: Sen 400, 18, #181C2E.
  static const TextStyle trackCanteen = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToName,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    color: AppColors.trackDark,
  );

  /// "Ordered At …": Sen 400, 14, #A0A5BA.
  static const TextStyle trackOrdered = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToOrdered,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    color: AppColors.trackGrey,
  );

  /// Item quantity "2x": Sen 700, 13, #181C2E.
  static const TextStyle trackItemQty = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToItem,
    fontWeight: FontWeight.w700,
    fontVariations: _sen700,
    color: AppColors.trackDark,
  );

  /// Item name " Burger": Sen 400, 13, #646982.
  static const TextStyle trackItemName = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToItem,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    color: AppColors.trackItemName,
  );

  /// "20 min" / "Arriving": Sen 700, 30, #181C2E.
  static const TextStyle trackRemaining = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToRemaining,
    fontWeight: FontWeight.w700,
    fontVariations: _sen700,
    color: AppColors.trackDark,
  );

  /// "ESTIMATED DELIVERY TIME": Sen 400, 14, #A0A5BA, letter spacing 0.5.
  static const TextStyle trackEtaLabel = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToEtaLabel,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    letterSpacing: AppSizes.toEtaLetterSpacing,
    color: AppColors.trackGrey,
  );

  /// Timeline text, done / active: Sen 400, 13, #FF7622.
  static const TextStyle trackStepDone = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToStep,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    color: AppColors.routeOrange,
  );

  /// Timeline text, pending: Sen 400, 13, #A0A5BA.
  static const TextStyle trackStepPending = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToStep,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    color: AppColors.trackGrey,
  );

  /// Courier name: Sen 700, 18, #181C2E.
  static const TextStyle trackCourierName = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToCourierName,
    fontWeight: FontWeight.w700,
    fontVariations: _sen700,
    color: AppColors.trackDark,
  );

  /// "Courier": Sen 400, 14, #A0A5BA.
  static const TextStyle trackCourierRole = TextStyle(
    fontFamily: senFontFamily,
    fontSize: AppSizes.fontToCourierRole,
    fontWeight: FontWeight.w400,
    fontVariations: _sen400,
    color: AppColors.trackGrey,
  );

  // ───────────────────────── Order status ─────────────────────────

  /// "Cancelled" on a Profile History card: Poppins 500 10 #F04C3B.
  static const TextStyle cancelledLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCancelledLabel,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.cancelled,
  );

  // ───────────────────────── Admin ─────────────────────────

  /// University name in the Dashboard header: Poppins 500 12 #008C8C, 1.4.
  static const TextStyle adminUniversityName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminName,
    fontWeight: FontWeight.w500,
    height: AppSizes.adminNameLineHeight,
    color: AppColors.primary,
  );

  /// Stat card label: Poppins 400 12 #090909 (2 lines).
  static const TextStyle statLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontStatLabel,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Stat card number: Poppins 600 28 #008C8C.
  static const TextStyle statValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontStatValue,
    fontWeight: FontWeight.w600,
    height: AppSizes.statValueLineHeight,
    color: AppColors.primary,
  );

  /// New order card row 1: "Order ID " Poppins 400 14 #090909 + "#id"
  /// #F5B800.
  static const TextStyle adminOrderIdLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminOrderId,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle adminOrderIdValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminOrderId,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.accent,
  );

  /// Order time "h:mm a": Poppins 400 11 #9AA0A6.
  static const TextStyle adminOrderTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminOrderTime,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// "Cancel" (outlined red) / "View Order" (filled teal): Poppins 500 11.
  static const TextStyle adminCancelButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminCardButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.cancelled,
  );
  static const TextStyle adminViewButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminCardButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Drawer: canteen name Poppins 500 16 white, city 400 11 white 80%,
  /// items / Log Out 400 16 white.
  static const TextStyle drawerTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontDrawerTitle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );
  static const TextStyle drawerSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontDrawerSubtitle,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.drawerSubtitle,
  );
  static const TextStyle drawerItem = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontDrawerItem,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  // ───────── Admin Categories / menu ─────────

  /// Admin category card: name Poppins 400 10, count + "Items" 400 14.
  static const TextStyle adminCategoryName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminCatName,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle adminCategoryCount = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminCatCount,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// "Adding New Category" title 400 12 and Save 500 12 white.
  static const TextStyle categoryDialogTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCategoryDialogTitle,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle categoryDialogButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontCategoryDialogButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Add New Menu: subtitle / labels / photo text 400 10 #9AA0A6, hints
  /// 400 11 #9AA0A6, Delete Item 500 14 #F04C3B.
  static const TextStyle menuSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontMenuSubtitle,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle menuLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontMenuLabel,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle menuHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontMenuHint,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle menuInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontMenuHint,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle photoLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontPhotoLabel,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle changeChip = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontChangeChip,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle deleteItem = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontDeleteItem,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.deleteText,
  );

  /// Discounted product: old price Poppins 400 11 #9AA0A6, struck through.
  static const TextStyle oldPrice = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOldPrice,
    fontWeight: FontWeight.w400,
    height: 1.0,
    color: AppColors.hint,
    decoration: TextDecoration.lineThrough,
    decorationColor: AppColors.hint,
  );

  // ───────── Admin Orders / Order Summary / Deals ─────────

  static const TextStyle statusBadge = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontStatusBadge,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Orders card small text: Poppins 400 11 grey labels / dark values.
  static const TextStyle ordersCardLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminOrderSmall,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle ordersCardValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAdminOrderSmall,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle viewDetails = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontViewDetails,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.deliveredGreen,
  );

  /// Admin Order Summary: card / instructions titles 500 14; their text
  /// 400 13 grey, line height 1.5.
  static const TextStyle aosTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAosCardTitle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle aosText = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAosCardText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Deal card: title 500 14, items 400 11 grey.
  static const TextStyle dealTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontDealTitle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle dealItems = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontDealItems,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Home deal card: title 500 13, items 400 10 grey.
  static const TextStyle homeDealTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontHomeDealTitle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle homeDealItems = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontHomeDealItems,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Item picker sheet: "Done" (Poppins 500 14 teal); group headers use
  /// [aosTitle], rows [categoryLabel].
  static const TextStyle pickerDone = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontStButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );

  // ───────── Dashboard small stat cards / Running Orders sheet ─────────
  static const TextStyle smallStatNumber = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSmallStatNumber,
    fontWeight: FontWeight.w700,
    height: AppSizes.smallStatNumberLineHeight,
    color: AppColors.adminDark,
  );
  static const TextStyle smallStatLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSmallStatLabel,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    letterSpacing: AppSizes.smallStatLabelSpacing,
    color: AppColors.hint,
  );
  static const TextStyle ordersSheetTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrdersSheetTitle,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.adminDark,
  );
  static const TextStyle ordersSheetCategory = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrdersSheetText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );
  static const TextStyle ordersSheetName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrdersSheetText,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.adminDark,
  );
  static const TextStyle ordersSheetId = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrdersSheetText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle ordersSheetTotal = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrdersSheetTotal,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.adminDark,
  );
  static const TextStyle ordersSheetButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrdersSheetButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );
  static const TextStyle ordersSheetCancel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontOrdersSheetButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.statusCancelled,
  );

  // ───────── Notifications ─────────
  static const TextStyle notifTabActive = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontNotifText,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.primary,
  );
  static const TextStyle notifTabInactive = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontNotifText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle notifName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontNotifText,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.adminDark,
  );
  static const TextStyle notifAction = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontNotifText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle notifTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontNotifTime,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  // ───────── Reviews ─────────
  static const TextStyle reviewDate = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontReviewDate,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
  static const TextStyle reviewTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontReviewTitle,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.adminDark,
  );
  static const TextStyle reviewText = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontReviewText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.reviewText,
  );

  /// Dashboard seeding banner: Poppins 400 12 white (assumed).
  static const TextStyle seedBanner = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontSeedBanner,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  // ───────── Admin Profile (Figma "Supplier profile") ─────────
  static const TextStyle apBusinessName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontApBusinessName,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.businessBlue,
  );
  static const TextStyle apRating = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontApRating,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );

  /// Email / phone: Lato 400 11 #090909.
  static const TextStyle apContact = TextStyle(
    fontFamily: latoFontFamily,
    fontSize: AppSizes.fontApContact,
    fontWeight: FontWeight.w400,
    height: AppSizes.apLatoLineHeight,
    color: AppColors.text,
  );

  /// Address: Lato 400 10 #9AA0A6.
  static const TextStyle apAddress = TextStyle(
    fontFamily: latoFontFamily,
    fontSize: AppSizes.fontApAddress,
    fontWeight: FontWeight.w400,
    height: AppSizes.apLatoLineHeight,
    color: AppColors.hint,
  );
  static const TextStyle apReviewText = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontApReviewText,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle apReviewName = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontApReviewName,
    fontWeight: FontWeight.w600,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle apReviewRating = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontApReviewRating,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle apReviewDate = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontApReviewDate,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.reviewText,
  );

  // ───────── Admin Edit Profile ─────────
  /// Field label: Poppins 400 10 #9AA0A6 in a 13px box.
  static const TextStyle aepLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAepLabel,
    fontWeight: FontWeight.w400,
    height: AppSizes.aepLabelLineHeight,
    color: AppColors.hint,
  );
  static const TextStyle aepHint = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAepField,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );

  /// Typed text (assumed: as the hint but #090909).
  static const TextStyle aepInput = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAepField,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.text,
  );
  static const TextStyle aepButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAepButton,
    fontWeight: FontWeight.w500,
    height: AppSizes.lineHeight,
    color: AppColors.white,
  );

  /// Admin Order Summary "Order Status" value: Poppins 400 12 #9AA0A6.
  static const TextStyle aosStatusValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppSizes.fontAosStatusValue,
    fontWeight: FontWeight.w400,
    height: AppSizes.lineHeight,
    color: AppColors.hint,
  );
}
