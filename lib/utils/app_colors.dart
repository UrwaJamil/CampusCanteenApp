import 'package:flutter/material.dart';

/// All colors used in the app (Figma Dev Mode values).
/// Never hardcode a Color inside a view or widget.
class AppColors {
  AppColors._();

  /// Buttons, links, focused field border, prices.
  static const Color primary = Color(0xFF008C8C);

  /// Accent yellow (used from Home onwards).
  static const Color accent = Color(0xFFF5B800);

  static const Color background = Color(0xFFFFFFFF);
  static const Color white = Color(0xFFFFFFFF);

  /// Screen titles, typed text, footer text.
  static const Color title = Color(0xFF090909);
  static const Color text = Color(0xFF090909);

  /// Labels above text fields.
  static const Color label = Color(0xFF8E8E8E);

  /// Hint text and the password eye icon.
  static const Color hint = Color(0xFF9AA0A6);

  /// Text field border (enabled).
  static const Color fieldBorder = Color(0xFF9AA0A6);

  /// Validation errors (not in Figma).
  static const Color error = Color(0xFFD32F2F);

  /// Sign Up account-type toggle border (selected segment = [primary]).
  static const Color toggleBorder = Color(0xFFE0E0E0);

  // ───────── Home / Categories ─────────
  /// Product name on product cards.
  static const Color productName = Color(0xFF292526);

  /// "See All" chevron.
  static const Color chevron = Color(0xFFA0A5BA);

  /// Back button border (Categories top bar).
  static const Color backButtonBorder = Color(0xFFE0E0E0);

  /// Category card fill (Categories grid).
  static const Color categoryCard = Color(0xFFEBEBEB);

  /// Card / bottom-nav shadow: black at 8% opacity.
  static const Color shadow = Color(0x14000000);

  /// Avatar fallback (no user_avatar.png): assumed, not from Figma.
  static const Color avatarBackground = Color(0xFFE0E0E0);

  /// Bottom nav: default active = accent (#F5B800), inactive = #9AA0A6.
  /// Each tab has its own active colour (Figma): Home yellow, Cart and
  /// Profile teal.
  static const Color navActive = accent;
  static const Color navActiveHome = accent;
  static const Color navActiveCart = primary;
  static const Color navActiveProfile = primary;
  static const Color navInactive = hint;

  // ───────── Category Products bottom sheet ─────────
  /// Sheet panel fill.
  static const Color sheetBackground = Color(0xFFEEF2F6);

  /// Sheet total price ("Rs 500").
  static const Color sheetTotal = Color(0xFF181C2E);

  /// Quantity buttons inside the teal pill: white at 25% opacity.
  static const Color quantityButtonOnPrimary = Color(0x40FFFFFF);

  // ───────── Cart ─────────
  /// Cart item card border.
  static const Color cartCardBorder = Color(0xFFE5E5E5);

  /// Cart item unit price.
  static const Color cartPrice = Color(0xFF1E4FA3);

  // ───────── Order Summary / Add Delivery Address ─────────
  /// Text inside the address / delivery instructions boxes.
  static const Color deliveryBoxText = Color(0xFF1D1D1D);

  /// Fixed bottom panel (Total + Continue) on both order screens.
  static const Color bottomPanel = Color(0xFFF3F3F3);

  /// Order Summary row border (same grey as the cart card border).
  static const Color orderRowBorder = cartCardBorder;

  // ───────── Payment ─────────
  /// Card row / options group border.
  static const Color paymentBorder = Color(0xFFF0F0F0);

  /// Dividers between the options group rows.
  static const Color paymentDivider = Color(0xFFEEEEEE);

  /// Option text ("Add Card", "Paypal", ...).
  static const Color paymentText = Color(0xFF6B6B6B);

  /// Card row / options group soft shadow: black 5%.
  static const Color paymentShadow = Color(0x0D000000);

  /// Add Card close button circle + icon.
  static const Color closeButtonBackground = Color(0xFFEEEEEE);
  static const Color closeIcon = Color(0xFF000000);

  // ───────── Settings / Password / Address ─────────
  /// Settings row dividers and the password field border.
  static const Color settingsDivider = Color(0xFFE0E0E0);
  static const Color passwordFieldBorder = Color(0xFFE0E0E0);

  /// Address card fill.
  static const Color addressCard = Color(0xFFEBEBEB);

  /// Address card text.
  static const Color addressText = Color(0xFF6B6B6B);

  // ───────── Track Order ─────────
  static const Color trackDark = Color(0xFF181C2E); // back button, titles
  static const Color trackGrey = Color(0xFFA0A5BA); // secondary text
  static const Color trackItemName = Color(0xFF646982);
  static const Color routeOrange = Color(0xFFFF7622); // route, courier, call
  static const Color routeYellow = Color(0xFFFFC529); // route border, delivery
  static const Color canteenPin = Color(0xFFF04C3B);
  static const Color stepPendingLine = Color(0xFFC4C4C4);
  static const Color sheetHandle = Color(0xFFE8E8E8);
  static const Color courierBarBorder = Color(0xFFF0F0F0);
  static const Color sheetShadow = Color(0x14000000); // black 8%
  static const Color mapButtonShadow = Color(0x26000000); // assumed 15%
  static const Color callShadow = Color(0x59FF7622); // #FF7622 35%
  static const Color courierShadow = Color(0x33000000); // assumed 20%

  // ───────── Profile ─────────
  /// Order list area behind the cards.
  static const Color profileListBackground = Color(0xFFF5F5F5);

  /// Line under the Ongoing / History tabs.
  static const Color tabDivider = Color(0xFFEEEEEE);

  /// Order card soft shadow: black 6%.
  static const Color orderCardShadow = Color(0x0F000000);

  /// AppImage fallback box behind the fastfood icon (assumed).
  static const Color imagePlaceholder = Color(0xFFEEEEEE);

  /// Cancelled label (Profile history card) and admin "Cancel" button.
  static const Color cancelled = Color(0xFFF04C3B);

  // ───────── Admin ─────────
  /// Side drawer gradient: top-left → bottom-right.
  static const Color drawerGradientStart = Color(0xFF0E8C8C);
  static const Color drawerGradientEnd = Color(0xFF4DB3B3);

  /// Scrim over the rest of the screen while the drawer is open (black 30%).
  static const Color drawerScrim = Color(0x4D000000);

  /// Drawer divider above Log Out (white 50%) and city text (white 80%).
  static const Color drawerDivider = Color(0x80FFFFFF);
  static const Color drawerSubtitle = Color(0xCCFFFFFF);

  /// Dashboard stat card fill.
  static const Color statCard = Color(0xFFE6F4F4);

  /// Admin menu button border (#E0E0E0).
  static const Color adminMenuBorder = Color(0xFFE0E0E0);

  /// Payment Successful title / subtitle.
  static const Color successTitle = Color(0xFF181C2E);
  static const Color successSubtitle = Color(0xFFA0A5BA);

  /// Admin Categories card fill.
  static const Color adminCategoryCard = Color(0xFFEEF6F6);

  /// Product card edit circle (admin).
  static const Color editButton = Color(0xFFCDE9E9);

  /// "Delete Item" text (same red as the Cancelled label).
  static const Color deleteText = Color(0xFFF04C3B);

  /// Order status badges (Figma "Orders").
  static const Color statusNew = Color(0xFF0047CC);
  static const Color statusProcess = Color(0xFFF5B800);
  static const Color statusCancelled = Color(0xFFF04C3B);
  static const Color statusDelivered = Color(0xFF3DA34A);

  /// "View Details" / "Mark as Delivered" green.
  static const Color deliveredGreen = Color(0xFF3DA34A);

  // ───────── Running Orders / Notifications / Reviews (admin) ─────────
  /// Figma dark text (#181C2E) of these frames.
  static const Color adminDark = Color(0xFF181C2E);

  /// Figma grey image placeholder box (#98A8B8).
  static const Color figmaPlaceholder = Color(0xFF98A8B8);

  /// Bottom sheet scrim: black 40%.
  static const Color sheetBarrier = Color(0x66000000);
  static const Color notificationDivider = Color(0xFFF0F0F0);
  static const Color reviewCard = Color(0xFFF6F8FA);
  static const Color reviewText = Color(0xFF646982);
  static const Color star = Color(0xFFF5B800);

  // ───────── Admin Profile / Edit Profile (Figma "Supplier profile") ─────────
  /// Business name (Profile) and the Update button (Edit Profile).
  static const Color businessBlue = Color(0xFF0052CC);

  /// Edit Profile camera badge glyph.
  static const Color cameraBadgeIcon = Color(0xFF3B4A8C);
  static const Color unreadDot = Color(0xFFF04C3B);
}
