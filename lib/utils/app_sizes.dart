/// Paddings, heights, radii and font sizes from Figma Dev Mode
/// (frame 375 x 812, iPhone). Never hardcode a size inside a view or widget.
///
/// Vertical auth layout: Figma "Top" values are absolute and include the
/// 44px iOS status bar. Views sit inside SafeArea, so each gap below is
/// computed from the Figma tops (difference = SizedBox height).
class AppSizes {
  AppSizes._();

  // ───────────────────────── Figma frame ─────────────────────────
  static const double designWidth = 375;
  static const double designHeight = 812;
  static const double figmaStatusBar = 44;

  /// Fields and buttons fill the padded width (297 on a 375 screen; Figma
  /// says 298, the 1px difference is accepted). Wider phones keep the
  /// padding and the fields stretch.
  static const double screenPaddingH = 39;

  // ───────────────────────── Borders / radii ─────────────────────────
  static const double borderWidth = 1;
  static const double radius = 8;

  // ───────────────────────── Button (298 x 48) ─────────────────────────
  static const double buttonHeight = 48;
  static const double buttonRadius = radius;

  /// Horizontal only: the text is centred vertically in the fixed height,
  /// so 46 / 48 / 62 high buttons all fit without vertical padding.
  static const double buttonPaddingH = 32;
  static const double buttonLoaderSize = 20;
  static const double buttonLoaderStroke = 2;

  // ───────────────────────── Text field (298 x 48) ─────────────────────────
  static const double fieldHeight = 48;
  static const double fieldRadius = radius;

  /// Hint / typed text starts 14px inside the field.
  static const double fieldPaddingH = 14;

  /// 12px text with an 18px line box + 2 x 15 = 48 (text vertically centred).
  static const double fieldPaddingV = 15;

  /// Line box of the field text (12 x 1.5). CustomTextField pads
  /// (fieldHeight − this) / 2 above and below, so any height stays centred.
  static const double fieldTextLineBox = 18;

  /// Label x = 48, field x = 39.
  static const double fieldLabelInset = 9;
  static const double fieldLabelHeight = 18;
  static const double labelToFieldGap = 5;

  static const double passwordIconSize = 20;
  static const double passwordIconRightInset = 14;
  static const double passwordIconLeftInset = 8; // extra tap area only

  /// Half-width fields (City/State, Zip Code/Country): two Expanded fields
  /// in a Row with this gap (141 each at 298, ~140 at 297).
  static const double halfFieldGap = 16;

  // ───────────────────────── Font sizes / line heights ─────────────────────────
  static const double fontTitle = 24;
  static const double fontButton = 16;
  static const double fontInput = 12;
  static const double fontLabel = 12;
  static const double fontHint = 12;
  static const double fontLink = 12;
  static const double fontFooter = 14;
  static const double fontError = 11;
  static const double fontToggle = 14; // Sign Up account-type toggle

  /// Poppins line height used by title (36/24), button (24/16), label,
  /// hint, input and "Forgot Password?" (18/12).
  static const double lineHeight = 1.5;

  /// Footer (Helvetica → system sans) line height 1.0.
  static const double footerLineHeight = 1.0;

  // ───────────────────────── Auth layout (Figma tops) ─────────────────────────
  static const double titleHeight = 36;
  static const double footerHeight = 16;

  /// Footer bottom edge 63px above the frame bottom (812 - 733 - 16),
  /// which includes the 34px iPhone home indicator. Measured from the
  /// physical screen bottom (AuthScaffold uses SafeArea(bottom: false)).
  static const double footerBottomSpacing =
      designHeight - _footerTop - footerHeight; // 63

  /// Minimum gap between the content and the footer when scrolling.
  static const double footerMinTopGap = 24;

  static const double _titleTop = 60;
  static const double _titleBottom = _titleTop + titleHeight; // 96
  static const double _footerTop = 733;

  /// Status bar → title (60 - 44).
  static const double authTitleTop = _titleTop - figmaStatusBar; // 16

  // Sign In
  static const double signInLogoWidth = 117;
  static const double signInLogoHeight = 106;
  static const double _siLogoTop = 139;
  static const double _siPhoneLabelTop = 304;
  static const double _siPhoneFieldTop = 327;
  static const double _siPasswordLabelTop = 380;
  static const double _siPasswordFieldTop = 403;
  static const double _siForgotTop = 459;
  static const double _siForgotHeight = 18;
  static const double _siButtonTop = 507;

  static const double signInTitleToLogo = _siLogoTop - _titleBottom; // 43
  static const double signInLogoToPhone =
      _siPhoneLabelTop - (_siLogoTop + signInLogoHeight); // 59
  static const double signInFieldToLabel =
      _siPasswordLabelTop - (_siPhoneFieldTop + fieldHeight); // 5
  static const double signInFieldToForgot =
      _siForgotTop - (_siPasswordFieldTop + fieldHeight); // 8
  static const double signInForgotToButton =
      _siButtonTop - (_siForgotTop + _siForgotHeight); // 30

  // Sign Up
  static const double _suFullNameLabelTop = 139;
  static const double _suFullNameFieldTop = 162;
  static const double _suPhoneLabelTop = 224;
  static const double _suAddressFieldTop = 332;
  static const double _suCityRowTop = 388;
  static const double _suZipRowTop = 444;
  static const double _suPasswordLabelTop = 507;
  static const double _suPasswordFieldTop = 530;
  static const double _suButtonTop = 634;

  static const double signUpTitleToFirstLabel =
      _suFullNameLabelTop - _titleBottom; // 43

  /// Account-type toggle ("User" | "Admin") under the title: full padded
  /// width, 40 high, border 1 #E0E0E0, radius 8, padding 3, selected
  /// segment radius 6, 16 below. Not in the Figma frame: title → toggle
  /// is 12 (assumed; the title's 36px line box already has ~6px of air
  /// under the glyphs) so the user form still ends above the footer at 733.
  static const double accountToggleHeight = 40;
  static const double accountTogglePadding = 3;
  static const double accountToggleRadius = radius; // 8
  static const double accountToggleSegmentRadius = 6;
  static const double signUpTitleToToggle = 12;
  static const double signUpToggleToFirstLabel = 16;

  /// Selection slide + text style change, and the form's AnimatedSize.
  static const Duration accountToggleDuration = Duration(milliseconds: 200);

  /// Everything below the toggle moves down by this much vs Figma (25).
  static const double signUpToggleShift =
      signUpTitleToToggle +
      accountToggleHeight +
      signUpToggleToFirstLabel -
      signUpTitleToFirstLabel;
  static const double signUpFieldToLabel =
      _suPhoneLabelTop - (_suFullNameFieldTop + fieldHeight); // 14
  static const double signUpFieldToRow =
      _suCityRowTop - (_suAddressFieldTop + fieldHeight); // 8
  static const double signUpRowToRow =
      _suZipRowTop - (_suCityRowTop + fieldHeight); // 8
  static const double signUpRowToPasswordLabel =
      _suPasswordLabelTop - (_suZipRowTop + fieldHeight); // 15
  static const double signUpPasswordToButton =
      _suButtonTop - (_suPasswordFieldTop + fieldHeight); // 56

  // ───────────────────────── Misc ─────────────────────────
  static const double sectionSpacing = 24;

  // ───────────────────────── Home & Categories (shared) ─────────────────────────
  static const double homePaddingH = 18;

  /// Category item (image + label): Home list and Categories grid.
  static const double categoryItemWidth = 76;
  static const double categoryImageSize = 58;
  static const double categoryImageToLabel = 4;
  static const double categoryLabelHeight = 21; // 14px text, line box 21
  static const double categoryItemHeight =
      categoryImageSize + categoryImageToLabel + categoryLabelHeight; // 83

  // Font sizes
  static const double fontSectionTitle = 16; // Categories / Most Popular
  static const double fontSeeAll = 14;
  static const double fontCategory = 14;
  static const double fontUserName = 16;
  static const double fontCity = 12;
  static const double fontGreeting = 14;
  static const double fontProductName = 12;
  static const double fontPrice = 16;
  static const double fontNavLabel = 10;
  static const double fontSearchHint = 10;
  static const double fontSearchInput = 12; // assumed
  static const double fontEmptyState = 14;

  // ───────────────────────── Home ─────────────────────────
  // Header (positions not in Figma notes; assumed so that Categories
  // still lands on its Figma top 173).
  static const double _homeHeaderTop = 54; // assumed (10 below status bar)
  static const double _homeGreetingTop = 116; // assumed
  static const double _homeCategoriesTop = 173;
  static const double _homeCategoryImageTop = 214;
  static const double _homeCategoryLabelTop = 276;
  static const double _homeMostPopularTop = 335;

  static const double avatarSize = 46;
  static const double avatarIconSize = 28; // assumed
  static const double avatarToName = 12; // assumed
  static const double bellIconSize = 24; // notification.png (dot included)
  static const double greetingHeight = 21; // 14px text, line box 21
  static const double sectionHeaderHeight = 24; // row 340 x 24
  static const double seeAllChevronSize = 18;
  static const double mostPopularHeight = 16; // 16px, line height 1.0

  static const double homeHeaderTop = _homeHeaderTop - figmaStatusBar; // 10
  static const double homeAvatarToGreeting =
      _homeGreetingTop - (_homeHeaderTop + avatarSize); // 16
  static const double homeGreetingToCategories =
      _homeCategoriesTop - (_homeGreetingTop + greetingHeight); // 36
  static const double homeCategoriesHeaderToList =
      _homeCategoryImageTop - (_homeCategoriesTop + sectionHeaderHeight); // 17
  static const double homeListToMostPopular =
      _homeMostPopularTop - (_homeCategoryLabelTop + categoryLabelHeight); // 38
  static const double homeMostPopularToGrid = 16; // assumed
  static const double homeMostPopularLeft = 26; // left 26 (not 18)

  /// Horizontal category list: first item at x = 11, 16px between items.
  static const double categoryListPaddingLeft = 11;
  static const double categoryListSpacing = 16;

  // Product card (popular grid)
  static const double productGridSpacingH = 11;
  static const double productGridSpacingV = 11; // assumed (= column gap)
  static const double productGridBottomPadding = 18; // assumed
  static const double productCardRadius = 8;
  static const double productCardPadding = 8;
  static const double productImageHeight = 138;
  static const double productImageRadius = 8;
  static const double productImageToName = 8; // assumed
  static const double productNameHeight = 36; // 2 lines x 18
  static const double productNameToPriceRow = 4; // assumed
  static const double addButtonSize = 28;
  static const double plusIconSize = 14; // plus.png inside the 28 circle
  static const double productCardHeight =
      productCardPadding +
      productImageHeight +
      productImageToName +
      productNameHeight +
      productNameToPriceRow +
      addButtonSize +
      productCardPadding; // 230

  // Shadow: black 8%, blur 10, offset (0, 2). Bottom nav uses (0, -2).
  static const double shadowBlur = 10;
  static const double shadowOffsetY = 2;

  // Bottom navigation bar (height excludes the home-indicator inset)
  static const double bottomNavHeight = 70;
  static const double bottomNavIconSize = 24;
  static const double bottomNavIconToLabel = 4; // assumed

  // ───────────────────────── Categories ─────────────────────────
  static const double _catTopBarTop = 56; // assumed (12 below status bar)
  static const double _catSearchTop = 112;
  static const double _catGridTop = 169;

  /// Shared top bar (Categories, Category Products, Cart): 36 x 36 back
  /// button at Figma top 56 (assumed), title centred.
  static const double backButtonSize = 36;
  static const double backButtonRadius = 8;
  static const double backIconSize = 16;

  static const double searchHeight = 40;
  static const double searchRadius = 4;
  static const double searchIconSize = 20; // search.png incl. teal circle
  static const double searchPrefixLeft = 10;
  static const double searchPrefixToHint = 8; // assumed

  static const double categoryCardHeight = 114; // width 157 at 375
  static const double categoryCardRadius = 4;
  static const double categoryCardImageTop = 16;
  static const double categoryGridSpacingH = 25;
  static const double categoryGridSpacingV = 16;
  static const double categoryGridBottomPadding = 18; // assumed

  static const double catTopBarTop = _catTopBarTop - figmaStatusBar; // 12
  static const double catTopBarToSearch =
      _catSearchTop - (_catTopBarTop + backButtonSize); // 20
  static const double catSearchToGrid =
      _catGridTop - (_catSearchTop + searchHeight); // 17

  /// Min gap between a centred title and the back button.
  static const double topBarTitleMinGap = 8; // assumed

  // ───────────────────────── Category Products ("Categories / Pizza") ─────────────────────────
  // Top bar and search are identical to Categories (search top 112).
  static const double _cpGridTop = 161;

  static const double cpSearchToGrid =
      _cpGridTop - (_catSearchTop + searchHeight); // 9

  /// 2 columns of ProductCard: (339 - 9) / 2 = 165 wide, image 149 x 138.
  static const double cpGridSpacingH = 9; // Figma "~10", 9 gives 165 cards
  static const double cpGridSpacingV = 30;
  static const double cpGridBottomPadding = 18; // assumed

  // Add-to-cart bottom sheet (full width, from the physical screen bottom)
  static const double sheetHeight = 185;
  static const double sheetRadius = 24;
  static const double sheetPaddingH = 24; // total + ADD TO CART left/right
  /// Panel Figma top = 812 - 185 = 627; price box Figma top 655.
  static const double _sheetFigmaTop = designHeight - sheetHeight; // 627
  static const double _sheetTotalFigmaTop = 655;
  static const double sheetTotalTop =
      _sheetTotalFigmaTop - _sheetFigmaTop; // 28

  /// Figma price box 46 x 34 (46 fits the "$32" placeholder; "Rs 500" is
  /// wider, so only the height is fixed). Text is 28 with line height 1.0,
  /// vertically centred in the 34 box.
  static const double sheetTotalBoxHeight = 34;
  static const double sheetTotalLineHeight = 1.0;
  static const double sheetPillWidth = 125;
  static const double sheetPillHeight = 48;
  static const double sheetPillTop = 20;
  static const double sheetPillRight = 20;
  static const double sheetPillPaddingH = 12; // assumed
  static const double sheetQtyButtonSize = 24;
  static const double sheetQtyIconSize = 14;
  static const double sheetTotalToPill = 8; // min gap, assumed
  static const double sheetButtonTop = 92;
  static const double sheetButtonHeight = 62;
  static const double sheetButtonRadius = 12;
  static const Duration sheetAnimation = Duration(milliseconds: 250); // assumed

  /// Grid bottom padding while the sheet is open: last cards scroll above it.
  static const double sheetGridBottomPadding =
      sheetHeight + cpGridBottomPadding; // 203

  static const double fontSheetTotal = 28;
  static const double fontSheetQuantity = 14;
  static const double fontAddToCart = 14;
  static const double addToCartLetterSpacing = 0.5;

  // ───────────────────────── Cart ─────────────────────────
  static const double _cartFirstCardTop = 108;

  static const double cartTopBarToList =
      _cartFirstCardTop - (_catTopBarTop + backButtonSize); // 16

  static const double cartCardHeight = 98; // width 339 (fills padded width)
  static const double cartCardRadius = 6;
  static const double cartCardSpacing = 16;
  static const double cartImageSize = 80;
  static const double cartImageRadius = 6;
  static const double cartImageInset = 9; // left and top (centred)
  static const double cartNameLeft = 108;
  static const double cartNameTop = 14;
  static const double cartDeleteSize = 20;
  static const double cartDeleteInset = 10; // from top and right
  static const double cartNameToDelete = 8; // assumed
  static const double cartPriceBottom = 18;
  static const double cartQtyInset = 12; // from bottom and right
  static const double cartQtyButtonSize = 20;
  static const double cartQtyIconSize = 10; // assumed (glyph in 20 circle)
  static const double cartQtyGap = 14;

  /// The row is as tall as the quantity text (16 x 1.5 = 24); the 20px
  /// buttons are centred in it. Offset the row so the buttons sit exactly
  /// [cartQtyInset] (12) from the card bottom.
  static const double cartQtyRowBottom =
      cartQtyInset -
      (fontCartQuantity * lineHeight - cartQtyButtonSize) / 2; // 10
  static const double cartListToAddMore = 30;
  static const double cartListBottomPadding = 18; // assumed
  static const double cartEmptyToLink = 8; // assumed

  static const double proceedButtonHeight = 46;
  static const double proceedButtonRadius = 4;
  static const double proceedButtonBottom = 14; // above the bottom nav

  // ───────────────────────── Order screens (shared) ─────────────────────────
  /// Order Summary / Add Delivery Address use a larger back button.
  static const double orderBackButtonSize = 40;

  /// Fixed bottom panel: full width, #F3F3F3, top radius 16, content
  /// 16 from left/right. Heights include the home-indicator area.
  static const double bottomPanelRadius = 16;
  static const double bottomPanelPaddingH = 16;
  static const double _continueFigmaTop = 713; // both screens

  static const double continueButtonHeight = 48;
  static const double continueButtonRadius = 4;

  // ───────────────────────── Order Summary ─────────────────────────
  static const double _osBackTop = 52;
  static const double _osOrderIdTop = 115;
  static const double _osFirstRowTop = 142;

  static const double osBackLeft = 25;
  static const double osOrderIdLeft = 27;
  static const double osOrderIdHeight = 18; // 12px text, line box 18

  static const double osTopBarTop = _osBackTop - figmaStatusBar; // 8
  static const double osTopBarToOrderId =
      _osOrderIdTop - (_osBackTop + orderBackButtonSize); // 23
  static const double osOrderIdToList =
      _osFirstRowTop - (_osOrderIdTop + osOrderIdHeight); // 9

  static const double osListPaddingH = 18;
  static const double osListBottomPadding = 18; // assumed
  static const double osRowHeight = 46;
  static const double osRowRadius = 4;
  static const double osRowGap = 8;
  static const double osRowPaddingLeft = 12;
  static const double osRowPaddingRight = 10;
  static const double osRowLabelToAmount = 8; // min gap, assumed

  static const double osPanelHeight = 150;
  static const double osPanelTotalTop = 19;
  static const double osPanelTotalHeight = 27; // 18px text, line box 27
  static const double osPanelButtonTop =
      _continueFigmaTop - (designHeight - osPanelHeight); // 51
  static const double osPanelTotalToButton =
      osPanelButtonTop - (osPanelTotalTop + osPanelTotalHeight); // 5

  static const double fontOrderId = 12;
  static const double fontOrderItem = 14;
  static const double fontOrderAmount = 11;
  static const double fontOrderTotal = 18;
  static const double fontAppBarTitle = 16;

  // ───────────────────────── Add Delivery Address ─────────────────────────
  static const double _adBackTop = 60;
  static const double _adAddressLabelTop = 149;
  static const double _adAddressBoxTop = 171;
  static const double _adInstructionsLabelTop = 273;
  static const double _adInstructionsBoxTop = 294;

  static const double adBackLeft = 24;
  static const double adTitleGap = 11; // back button → left-aligned title

  /// Boxes: left 39 (= screenPaddingH), fill the padded width (297 on 375;
  /// Figma 298). Labels at x 46 → 7 inside the box edge.
  static const double adLabelInset = 7;
  static const double adLabelHeight = 18; // 12px text, line box 18
  static const double adAddressBoxHeight = 80;
  static const double adInstructionsBoxHeight = 150;
  static const double adBoxRadius = fieldRadius; // 8
  static const double adErrorTop = 4; // error text inside the 22 gap

  static const double adTopBarTop = _adBackTop - figmaStatusBar; // 16
  static const double adTopBarToLabel =
      _adAddressLabelTop - (_adBackTop + orderBackButtonSize); // 49
  static const double adAddressLabelToBox =
      _adAddressBoxTop - (_adAddressLabelTop + adLabelHeight); // 4
  static const double adAddressBoxToLabel =
      _adInstructionsLabelTop - (_adAddressBoxTop + adAddressBoxHeight); // 22
  static const double adInstructionsLabelToBox =
      _adInstructionsBoxTop - (_adInstructionsLabelTop + adLabelHeight); // 3
  static const double adScrollBottomPadding = 18; // assumed

  static const double adPanelHeight = 119;
  static const double adPanelButtonTop =
      _continueFigmaTop - (designHeight - adPanelHeight); // 20

  // ───────────────────────── BottomActionPanel ─────────────────────────
  /// Default panel (Payment Methods, Add Card, Payment Successful): 118
  /// high, button at Figma top 714 → 20 from the panel top. Add Delivery
  /// Address keeps its own Figma 119 / 713; Order Summary 150 / 713.
  static const double actionPanelHeight = 118;
  static const double _actionButtonFigmaTop = 714;
  static const double actionPanelButtonTop =
      _actionButtonFigmaTop - (designHeight - actionPanelHeight); // 20

  // ───────────────────────── Payment Methods ─────────────────────────
  static const double _pmBackTop = 58;
  static const double _pmCardHeadingTop = 127;
  static const double _pmCardRowTop = 159;
  static const double _pmMoreHeadingTop = 235;
  static const double _pmGroupTop = 268;

  static const double pmPaddingH = 24; // back button, headings, boxes
  static const double pmTitleGap = 10; // back button → title
  static const double pmHeadingHeight = 24; // 16px text, line box 24
  static const double pmCardRowHeight = 50;
  static const double pmGroupRowHeight = 47;
  static const double pmDividerHeight = 1;
  static const double pmBoxRadius = 8;
  static const double pmShadowBlur = 8;
  static const double pmShadowOffsetY = 2;
  static const double pmIconSize = 20;
  static const double pmCardIconLeft = 13;
  static const double pmCardLabelLeft = 48;
  static const double pmGroupIconLeft = 12;
  static const double pmGroupLabelLeft = 37;
  static const double pmCheckSize = 18;
  static const double pmCheckRight = 12;
  static const double pmChangeToCheck = 8; // assumed
  static const double pmScrollBottomPadding = 18; // assumed

  static const double pmTopBarTop = _pmBackTop - figmaStatusBar; // 14
  static const double pmTopBarToCardHeading =
      _pmCardHeadingTop - (_pmBackTop + orderBackButtonSize); // 29
  static const double pmCardHeadingToRow =
      _pmCardRowTop - (_pmCardHeadingTop + pmHeadingHeight); // 8
  static const double pmCardRowToMoreHeading =
      _pmMoreHeadingTop - (_pmCardRowTop + pmCardRowHeight); // 26
  static const double pmMoreHeadingToGroup =
      _pmGroupTop - (_pmMoreHeadingTop + pmHeadingHeight); // 9

  static const double fontPaymentHeading = 16;
  static const double fontPaymentOption = 12;

  // ───────────────────────── Add Card ─────────────────────────
  static const double _acCloseTop = 50;
  static const double _acCloseLeft = 26;
  static const double _acTitleLeft = 88;

  static const double acCloseLeft = _acCloseLeft;
  static const double acCloseSize = 42;
  static const double acCloseIconSize = 18;
  static const double acCloseToTitle =
      _acTitleLeft - (_acCloseLeft + acCloseSize); // 20
  static const double acTopBarTop = _acCloseTop - figmaStatusBar; // 6

  /// Symmetric screen padding: fields stretch to the padded width (295 on
  /// 375, 331 on 411, 280 on 360), so both margins are always equal.
  static const double acPaddingH = 40;

  /// Expire Date / CVV: two Expanded in a Row with this gap.
  static const double acHalfGap = 18;

  /// Label above every field: 12px box (Poppins 12, line height 1.0),
  /// 8 from the field's left edge, 6 above the field. It never touches the
  /// field border.
  static const double acLabelLineHeight = 1.0;
  static const double acLabelHeight = fontLabel * acLabelLineHeight; // 12
  static const double acLabelInset = 8;
  static const double acLabelGap = 6;

  /// Vertical rhythm: first label 24 below the top bar, then 16 between a
  /// field's bottom and the next label.
  static const double acTopBarToFirstLabel = 24;
  static const double acFieldToNextLabel = 16;
  static const double acScrollBottomPadding = 18; // assumed

  // ───────────────────────── Payment Successful ─────────────────────────
  static const double _psImageTop = 234;
  static const double _psTitleTop = 480;
  static const double _psSubtitleTop = 530;

  static const double psImageWidth = 224;
  static const double psImageHeight = 208;
  static const double psTitleLineHeight = 1.5; // assumed
  static const double fontSuccessTitle = 22;
  static const double fontSuccessSubtitle = 13;
  static const double psTitleHeight =
      fontSuccessTitle * psTitleLineHeight; // 33
  static const double psPaddingH = 24; // assumed (text wrap margin)
  static const double psScrollBottomPadding = 18; // assumed

  static const double psImageTopInSafeArea =
      _psImageTop - figmaStatusBar; // 190
  static const double psImageToTitle =
      _psTitleTop - (_psImageTop + psImageHeight); // 38
  static const double psTitleToSubtitle =
      _psSubtitleTop - (_psTitleTop + psTitleHeight); // 17

  // ───────────────────────── User avatar (shared) ─────────────────────────
  /// Teal ring 1.5px + 3px white gap around the photo (Profile, Edit
  /// Profile). The given avatar size includes the ring.
  static const double avatarRingWidth = 1.5;
  static const double avatarRingGap = 3;

  /// Fallback person icon = 60% of the circle (46 → 28 as on Home).
  static const double avatarIconRatio = 0.6;

  // ───────────────────────── Profile ─────────────────────────
  static const double _pfBackTop = 46;
  static const double _pfAvatarTop = 98;
  static const double _pfNameTop = 109;
  static const double _pfPencilTop = 113;
  static const double _pfTabsTop = 250;

  static const double pfBackLeft = 17;

  /// setting.png 20 x 20, its right edge 25 from the screen edge, centred
  /// in a 40 x 40 tap area (so the tap area sits 15 from the right).
  static const double pfSettingsSize = 20;
  static const double pfSettingsRight = 25;
  static const double pfSettingsTapSize = 40;
  static const double pfSettingsTapRight =
      pfSettingsRight - (pfSettingsTapSize - pfSettingsSize) / 2; // 15
  static const double pfTitleSideInset = 64; // keeps the title clear, assumed

  static const double pfAvatarLeft = 21;
  static const double pfAvatarSize = 92;
  static const double pfInfoLeft = 127;
  static const double pfInfoWidth = 181;
  static const double pfInfoLineGap = 6;
  static const double pfPencilSize = 20;
  static const double pfPencilRight = 24;

  static const double pfTopBarTop = _pfBackTop - figmaStatusBar; // 2
  static const double pfTopBarToHeader =
      _pfAvatarTop - (_pfBackTop + orderBackButtonSize); // 12

  /// Header block from the avatar top to the tabs (avatar, info, pencil
  /// are positioned inside it).
  static const double pfHeaderHeight = _pfTabsTop - _pfAvatarTop; // 152
  static const double pfInfoTop = _pfNameTop - _pfAvatarTop; // 11
  static const double pfPencilTop = _pfPencilTop - _pfAvatarTop; // 15

  // Tabs: 250 → underline 280 (2px) → 1px divider → list at 283.
  static const double pfTabsPaddingH = 24;
  static const double pfTabHeight = 30; // 280 - 250
  static const double pfTabUnderline = 2;
  static const double pfTabDivider = 1;

  // List + order cards
  static const double pfListPaddingH = 21;
  static const double pfListPaddingTop = 10;
  static const double pfListPaddingBottom = 10; // assumed
  static const double pfCardGap = 10;
  static const double pfCardRadius = 6;
  static const double pfCardShadowBlur = 8;
  static const double pfCardShadowOffsetY = 2;
  static const double pfCardPaddingH = 12;
  static const double pfCardPaddingTop = 16;
  static const double pfCardPaddingBottom = 16; // assumed (ongoing)
  static const double pfCardMinHeight = 125;
  static const double pfRow1ToRow2 = 12;
  static const double pfRow2ToRow3 = 4;
  static const double pfLabelToValue = 8;
  static const double pfRowsToButton = 10;
  static const double pfReorderWidth = 138;
  static const double pfReorderHeight = 28;
  static const double pfReorderRadius = 6;
  static const double pfReorderBottom = 10;
  static const double pfMetaToValues = 8; // min gap left ↔ right, assumed

  static const double fontProfileName = 16;
  static const double fontProfileDetail = 11;
  static const double fontProfileAddress = 10;
  static const double fontTab = 12;
  static const double fontOrderCardId = 14;
  static const double fontOrderCardMeta = 11;
  static const double fontReorder = 11;
  static const double fontHelper = 10;
  static const double helperLineHeight = 1.2; // assumed (fits the 15 gap)

  // Action sheet (Settings / photo)
  static const double sheetRowHeight = 56; // assumed
  static const double sheetIconSize = 22; // assumed
  static const double sheetPaddingV = 8; // assumed

  // ───────────────────────── Edit Profile ─────────────────────────
  static const double _epBackTop = 46;
  static const double _epAvatarTop = 118;
  static const double _epFullNameFieldTop = 255;
  static const double _epEmailFieldTop = 337;
  static const double _epPhoneFieldTop = 418;
  static const double _epAddressFieldTop = 499;
  static const double _epCityRowTop = 554;
  static const double _epZipRowTop = 609;
  static const double _epButtonTop = 714;

  static const double epBackLeft = 26;
  static const double epAvatarSize = 95;
  static const double epBadgeSize = 22;
  static const double epBadgeIconSize = 14;
  static const double epPaddingH = screenPaddingH; // 39 (297 on 375; Figma 298)
  static const double epHalfGap = 18;
  static const double epHelperTop = 2; // assumed
  static const double epScrollBottomPadding = 18; // assumed

  /// Labels like Add Card: 12px box (line height 1.0), inset 8, gap 6.
  static const double epLabelBlock = acLabelHeight + acLabelGap; // 18

  static const double epTopBarTop = _epBackTop - figmaStatusBar; // 2
  static const double epTopBarToAvatar =
      _epAvatarTop - (_epBackTop + orderBackButtonSize); // 32

  /// Space ABOVE each label, from the field tops (labels 18 above them).
  static const double epAvatarToFirstLabel =
      _epFullNameFieldTop - epLabelBlock - (_epAvatarTop + epAvatarSize); // 24
  static const double epNameToEmailLabel =
      _epEmailFieldTop - epLabelBlock - (_epFullNameFieldTop + fieldHeight);
  // 16
  static const double epEmailToPhoneLabel =
      _epPhoneFieldTop - epLabelBlock - (_epEmailFieldTop + fieldHeight); // 15
  static const double epPhoneToAddressLabel =
      _epAddressFieldTop - epLabelBlock - (_epPhoneFieldTop + fieldHeight);
  // 15 (holds the "can't be changed" helper)
  static const double epAddressToCityRow =
      _epCityRowTop - (_epAddressFieldTop + fieldHeight); // 7
  static const double epCityToZipRow =
      _epZipRowTop - (_epCityRowTop + fieldHeight); // 7

  /// Update button bar (no grey panel): button 48 at Figma top 714.
  static const double epButtonBarHeight = designHeight - _epButtonTop; // 98

  // ───────────────────────── Settings screens (shared) ─────────────────────────
  /// Settings, Password Manager, Address, Add New Address: back button 40
  /// at x 23, Figma top 53; title Poppins 500 16 centred (bar padded 23
  /// on both sides).
  static const double _stBackTop = 53;
  static const double stBackLeft = 23;
  static const double stTopBarTop = _stBackTop - figmaStatusBar; // 9
  static const double _stTopBarBottom = _stBackTop + orderBackButtonSize; // 93

  /// Plain bottom button (no grey panel): 46 high, radius 4, white bar.
  static const double stButtonHeight = 46;
  static const double stButtonRadius = 4;
  static const double stButtonPaddingH = 25;
  static const double fontStButton = 14;

  /// Bar height = distance from the button's Figma top to the frame
  /// bottom (the button sits at the bar's top).
  static const double _stButtonTop = 720; // Password, Address, Add Address
  static const double _pmSettingsButtonTop = 733; // Payment Methods (settings)
  static const double stButtonBarHeight = designHeight - _stButtonTop; // 92
  static const double pmSettingsBarHeight =
      designHeight - _pmSettingsButtonTop; // 79

  // Settings list
  static const double _stFirstRowCenter = 135;
  static const double stRowHeight = 62; // divider included (bottom 1px)
  static const double stRowPaddingH = 25;
  static const double stRowIconLeft = 9;
  static const double stRowLabelLeft = 49;
  static const double stRowIconSize = 20;
  static const double stChevronSize = 16;
  static const double stDividerHeight = 1;
  static const double stTopBarToRows =
      _stFirstRowCenter - stRowHeight / 2 - _stTopBarBottom; // 11
  static const double fontSettingsRow = 12;

  // Payment Methods (settings mode): chevron on every row
  static const double pmChevronSize = 16;
  static const double pmChevronRight = 14;

  // Dialogs (assumed)
  static const double dialogRadius = 12;
  static const double dialogFieldGap = 16;

  // ───────────────────────── Password Manager ─────────────────────────
  static const double _pwCurrentFieldTop = 143;
  static const double _pwForgotTop = 204;
  static const double _pwNewFieldTop = 250;
  static const double _pwConfirmFieldTop = 335;

  /// Fields: symmetric 23 padding (329 at 375; Figma says 326).
  static const double pwPaddingH = 23;
  static const double pwFieldHeight = 44;
  static const double pwFieldRadius = 6;
  static const double pwEyeSize = 18;
  static const double pwEyeRight = 14;

  /// Labels: Poppins 12, line height 1.0 → 12 box, 2 inside the field
  /// edge (label x 25), 3 above the field (Figma 143 − 128 − 12).
  static const double pwLabelHeight = fontLabel * 1.0; // 12
  static const double pwLabelInset = 2;
  static const double pwLabelGap = 3;
  static const double _pwLabelBlock = pwLabelHeight + pwLabelGap; // 15
  static const double fontForgotSmall = 10;
  static const double pwForgotHeight = fontForgotSmall * lineHeight; // 15

  static const double pwTopBarToFirstLabel =
      _pwCurrentFieldTop - _pwLabelBlock - _stTopBarBottom; // 35
  static const double pwFieldToForgot =
      _pwForgotTop - (_pwCurrentFieldTop + pwFieldHeight); // 17
  static const double pwForgotToNewLabel =
      _pwNewFieldTop - _pwLabelBlock - (_pwForgotTop + pwForgotHeight); // 16
  static const double pwNewToConfirmLabel =
      _pwConfirmFieldTop - _pwLabelBlock - (_pwNewFieldTop + pwFieldHeight);
  // 26

  // ───────────────────────── Address ─────────────────────────
  static const double _adrFirstCardTop = 118;
  static const double adrPaddingH = 25;
  static const double adrTopBarToList =
      _adrFirstCardTop - _stTopBarBottom; // 25
  static const double adrCardGap = 20;
  static const double adrCardRadius = 8;
  static const double adrCardPadding = 16;
  static const double adrCardMinHeight = 100; // Figma "~100"
  static const double adrTypeToText = 10;
  static const double adrTextRight = 60; // from the card's right edge
  static const double adrActionInset = 14; // icons from top / right
  static const double adrActionSize = 16;
  static const double adrActionGap = 10;
  static const double adrListBottomPadding = 18; // assumed
  static const double fontAddressType = 10;
  static const double fontAddressText = 10;

  // ───────────────────────── Add New Address ─────────────────────────
  static const double _anTypeFieldTop = 156;
  static const double _anAddressFieldTop = 236;
  static const double _anCityRowTop = 291;
  static const double _anZipRowTop = 345;

  static const double anPaddingH = 38; // 299 at 375
  static const double anHalfGap = 19;

  /// Labels: Poppins 10 (line height 1.2 → 12 box), inset 8, 5 above the
  /// field (Figma 156 − 139 − 12 = 5; 236 − 219 − 12 = 5).
  static const double anLabelLineHeight = 1.2;
  static const double anLabelHeight = 10 * anLabelLineHeight; // 12
  static const double anLabelInset = 8;
  static const double anLabelGap = 5;
  static const double _anLabelBlock = anLabelHeight + anLabelGap; // 17

  static const double anTopBarToFirstLabel =
      _anTypeFieldTop - _anLabelBlock - _stTopBarBottom; // 46
  static const double anTypeToAddressLabel =
      _anAddressFieldTop - _anLabelBlock - (_anTypeFieldTop + fieldHeight);
  // 15
  static const double anAddressToCityRow =
      _anCityRowTop - (_anAddressFieldTop + fieldHeight); // 7
  static const double anCityToZipRow =
      _anZipRowTop - (_anCityRowTop + fieldHeight); // 6
  static const double anScrollBottomPadding = 18; // assumed

  /// Text inside both boxes (Lato, see AppTextStyles.deliveryBoxText).
  static const double fontDeliveryBox = 12;
  static const double deliveryBoxLineHeight = 1.4;
  static const double deliveryBoxLetterSpacing = 0.12;

  /// Text inset inside both boxes (Figma "~9 left, ~10 top").
  static const double deliveryBoxPaddingLeft = 9;
  static const double deliveryBoxPaddingTop = 10;
  static const double deliveryBoxPaddingRight = 9; // assumed (= left)
  static const double deliveryBoxPaddingBottom = 10; // assumed (= top)

  static const double fontCartName = 15;
  static const double fontCartPrice = 10;
  static const double fontCartQuantity = 16;
  static const double fontAddMore = 14;
  static const double fontProceed = 16;

  // ───────────────────────── Track Order ─────────────────────────
  static const double _toBackTop = 49;
  static const double toBackLeft = 23;
  static const double toBackSize = 45;
  static const double toBackIconSize = 16;
  static const double toTitleLeft = 85;
  static const double toBackTopInSafeArea = _toBackTop - figmaStatusBar; // 5
  static const double toRecenterSize = 40;
  static const double toRecenterRight = 23;
  static const double toRecenterIconSize = 20;

  /// Recenter button vertically centred with the back button.
  static const double toRecenterTopInSafeArea =
      toBackTopInSafeArea + (toBackSize - toRecenterSize) / 2; // 7.5
  static const double toMapButtonShadowBlur = 10; // assumed

  /// Sheet extents in px (converted to fractions of the screen height, so
  /// the collapsed sheet shows exactly the header on every phone).
  static const double toSheetMin = 157;
  static const double toSheetMax = 573;

  /// The expanded sheet never covers the back button: it stops this far
  /// below its bottom (assumed).
  static const double toSheetTopClearance = 16;
  static const double toSheetRadius = 24;
  static const double toSheetShadowBlur = 20;
  static const double toSheetShadowOffsetY = -4;
  static const double toHandleWidth = 60;
  static const double toHandleHeight = 5;
  static const double toHandleRadius = 3;
  static const double toHandleTop = 8;
  static const double toHandleToHeader = 20;
  static const double toSheetPaddingH = 23;

  // Header
  static const double toThumbSize = 64;
  static const double toThumbRadius = 8;
  static const double toThumbToText = 12;
  static const double toNameToOrdered = 4;
  static const double toOrderedToItems = 12;
  static const double toItemLineGap = 6;

  /// Header block min height, so the collapsed sheet (157) shows ONLY the
  /// header (Tracking_01) even with a single item line: the "min" text
  /// starts right at the collapsed edge (157 − 8 − 5 − 20 − 36 = 88).
  static const double toHeaderMinHeight =
      toSheetMin -
      toHandleTop -
      toHandleHeight -
      toHandleToHeader -
      toHeaderToRemaining;

  // Remaining time
  static const double toHeaderToRemaining = 36;
  static const double toRemainingToLabel = 4;

  // Timeline
  static const double toRemainingToTimeline = 30;
  static const double toTimelineExtraInset = 10;
  static const double toStepRowHeight = 47;
  static const double toStepIconSize = 16;
  static const double toStepLineWidth = 1.5;
  static const double toStepIconToText = 16;

  // Courier bar
  static const double toCourierBarHeight = 115;
  static const double toCourierBarPaddingLeft = 35;
  static const double toCourierBarPaddingRight = 23;
  static const double toCourierPhotoSize = 52;
  static const double toCourierPhotoToText = 12;
  static const double toCourierNameToRole = 2;

  /// Call button at x 238 (Figma), right after the text column.
  static const double _toCallLeft = 238;
  static const double toCourierTextWidth =
      _toCallLeft -
      toCourierBarPaddingLeft -
      toCourierPhotoSize -
      toCourierPhotoToText; // 139
  static const double toCallSize = 45;
  static const double toCallIconSize = 18;
  static const double toCallShadowBlur = 16;
  static const double toCallShadowOffsetY = 6;

  // Map markers / route
  static const double toCanteenMarkerSize = 56;
  static const double toCanteenIconSize = 26;
  static const double toDeliveryDotSize = 24;
  static const double toDeliveryCenterDot = 8; // assumed
  static const double toDeliveryMarkerBox = 72; // room for the pulse rings
  static const double toCourierMarkerSize = 18;
  static const double toCourierMarkerBorder = 3;
  static const double toCourierShadowBlur = 6; // assumed
  static const double toRouteWidth = 4;
  static const double toRouteBorderWidth = 7;
  static const double toRouteDash = 10; // fallback dashed line (assumed)
  static const double toRouteGap = 8;

  /// Camera fit padding (bottom = current sheet height + 20).
  static const double toFitTop = 120;
  static const double toFitSides = 40;
  static const double toFitAboveSheet = 20;

  /// Attribution sits this far above the sheet.
  static const double toAttributionGap = 4; // assumed

  static const double fontToTitle = 17;
  static const double fontToName = 18;
  static const double fontToOrdered = 14;
  static const double fontToItem = 13;
  static const double fontToRemaining = 30;
  static const double fontToEtaLabel = 14;
  static const double toEtaLetterSpacing = 0.5;
  static const double fontToStep = 13;
  static const double fontToCourierName = 18;
  static const double fontToCourierRole = 14;

  // ───────────────────────── AppImage ─────────────────────────
  /// Placeholder icon = this x the box's shorter side (assumed); unbounded
  /// boxes use [imagePlaceholderIconMax].
  static const double imagePlaceholderIconFactor = 0.4;
  static const double imagePlaceholderIconMax = 32;

  // ───────────────────────── Order status ─────────────────────────
  /// Profile History card: "Cancelled" label (Poppins 500 10 #F04C3B),
  /// right side of row 1.
  static const double fontCancelledLabel = 10;

  // ───────────────────────── Admin (Figma "Home" + drawer) ─────────────────────────
  // Figma tops include the 44px status bar: inside SafeArea use top − 44.
  static const double adminPaddingH = 16;
  static const double _adHeaderTop = 60;
  static const double adminHeaderTop = _adHeaderTop - figmaStatusBar; // 16

  /// Header row: menu button 40 · 10 · uni logo 48 · 8 · name · 8 · bell.
  static const double adminMenuButtonSize = 40;
  static const double adminMenuButtonRadius = 8;
  static const double adminMenuIconSize = 20;
  static const double adminMenuToLogo = 10;
  static const double adminLogoSize = 48;
  static const double adminLogoToName = 8;
  static const double adminNameToBell = 8; // assumed
  static const double adminBellSize = 24;
  static const double adminHeaderHeight = adminLogoSize; // 48
  static const double adminNameLineHeight = 1.4;

  /// Stat cards: top 148, two equal cards, gap 14, 129 high.
  static const double _adStatsTop = 148;
  static const double adminHeaderToStats =
      _adStatsTop - (_adHeaderTop + adminHeaderHeight); // 40
  static const double statCardGap = 14;
  static const double statCardHeight = 129;
  static const double statCardRadius = 8;
  static const double statCardPadding = 12;
  static const double statCardShadowBlur = 8;
  static const double statCardShadowOffsetY = 2; // assumed (as order cards)

  /// "New Orders" title top 305.
  static const double _adNewOrdersTop = 305;
  static const double adminStatsToTitle =
      _adNewOrdersTop - (_adStatsTop + statCardHeight); // 28
  static const double adminTitleToList = 12; // assumed
  static const double adminListBottom = 16; // assumed

  /// New order cards: white, radius 6, padding 12, 10 apart.
  static const double adminOrderCardGap = 10;
  static const double adminOrderCardRadius = 6;
  static const double adminOrderCardPadding = 12;
  static const double adminCardRowsToButtons = 10;
  static const double adminCardButtonHeight = 28;
  static const double adminCardButtonRadius = 6;
  static const double adminCardButtonGap = 14;

  // Drawer
  /// 78% of the screen width (290 on 375).
  static const double adminDrawerWidthFactor = 0.78;
  static const double drawerHeaderLeft = 20;
  static const double drawerLogoCircle = 48;
  static const double drawerLogoToText = 12;
  static const double _drItemsTop = 150;
  static const double drawerHeaderToItems =
      _drItemsTop - (_adHeaderTop + drawerLogoCircle); // 42
  static const double drawerItemLeft = 24;
  static const double drawerItemHeight = 44;
  static const double drawerIconSize = 20;
  static const double drawerIconToLabel = 14;
  static const double drawerDividerInset = 20;

  /// Divider 80 above the drawer bottom; Log Out row centred in those 80.
  static const double drawerDividerFromBottom = 80;

  // Admin font sizes
  static const double fontAdminName = 12;
  static const double fontStatLabel = 12;
  static const double fontStatValue = 28;
  static const double statValueLineHeight = 1.2; // assumed
  static const double fontAdminOrderId = 14;
  static const double fontAdminOrderTime = 11;
  static const double fontAdminCardButton = 11;
  static const double fontDrawerTitle = 16;
  static const double fontDrawerSubtitle = 11;
  static const double fontDrawerItem = 16;

  // ───────── Admin Categories (tab) ─────────
  // Top bar like the user Categories screen (assumed top 56) but with a
  // 40 back button; search top 112, grid / card / gaps as the user screen.
  static const double _admCatTopBarTop = 56; // assumed (= user Categories)
  static const double adminCatTopBarTop =
      _admCatTopBarTop - figmaStatusBar; // 12
  static const double adminCatTopBarToSearch =
      _catSearchTop - (_admCatTopBarTop + adminMenuButtonSize); // 16
  static const double adminPlusIconSize = 18; // greenplus.png
  static const double adminCatNameToCount = 8;

  // Product card edit button: greenEdit.png 14 in a 28 #CDE9E9 circle.
  static const double editButtonSize = 28;
  static const double editIconSize = 14;

  /// Discounted price: final price, then the struck-through old price.
  static const double oldPriceGap = 4; // assumed

  // ───────── "Adding New Category" dialog ─────────
  static const double categoryDialogWidth = 300;
  static const double categoryDialogRadius = 8;
  static const double categoryDialogPadding = 24;
  static const double categoryDialogGap = 24; // title → field → button
  static const double categoryFieldHeight = 48;
  static const double categoryFieldRadius = 6;
  static const double categoryDialogButtonHeight = 40;
  static const double categoryDialogButtonRadius = 4;

  // ───────── Add New Menu / Edit Menu ─────────
  static const double _mfTopBarTop = 56; // assumed (= Categories)
  static const double menuFormTopBarTop = _mfTopBarTop - figmaStatusBar; // 12
  static const double menuFormBackLeft = 23;
  static const double menuFormPaddingH = 22;
  static const double menuFormBarToSubtitle = 8;
  static const double menuFormSubtitleMaxWidth = 180;
  static const double menuFormSubtitleToPhoto = 24;
  static const double menuPhotoHeight = 160;
  static const double menuPhotoRadius = 4;
  static const double menuPhotoDash = 4;
  static const double menuPhotoDashGap = 3;
  static const double menuPhotoIconSize = 18;
  static const double menuPhotoIconToText = 6;
  static const double menuPhotoToFields = 14; // assumed (= group gap)
  static const double changeChipInset = 8; // assumed
  static const double changeChipPaddingH = 10; // assumed
  static const double changeChipPaddingV = 4; // assumed
  static const double changeChipRadius = 12; // assumed
  static const double menuFieldGroupGap = 14;
  static const double menuLabelHeight = 15; // 10px text, line box 15
  static const double menuLabelInset = 6;
  static const double menuLabelGap = 6;
  static const double menuFieldHeight = 48;
  static const double menuFieldRadius = 6;
  static const double menuDropdownIconSize = 22;
  static const double menuFieldsBottom = 24; // assumed, space above the bar
  static const double menuButtonPaddingH = 16;
  static const double _mfButtonTop = 714;
  static const double menuButtonBarHeight = designHeight - _mfButtonTop; // 98
  static const double menuDeleteRowHeight = 40; // assumed
  static const double menuButtonToDelete = 4; // assumed
  static const double selectErrorTop =
      8; // like a TextFormField error (assumed)

  // Admin categories / menu font sizes
  static const double fontAdminCatName = 10;
  static const double fontAdminCatCount = 14;
  static const double fontCategoryDialogTitle = 12;
  static const double fontCategoryDialogButton = 12;
  static const double fontMenuSubtitle = 10;
  static const double fontMenuLabel = 10;
  static const double fontMenuHint = 11;
  static const double fontPhotoLabel = 10;
  static const double fontChangeChip = 10; // assumed
  static const double fontDeleteItem = 14;
  static const double fontOldPrice = 11;

  // ───────── Admin Orders tab ─────────
  static const double _aoTopBarTop = 56; // assumed (= other admin bars)
  static const double _aoToggleTop = 133;
  static const double adminOrdersTopBarTop = _aoTopBarTop - figmaStatusBar;
  static const double adminOrdersBarToToggle =
      _aoToggleTop - (_aoTopBarTop + adminMenuButtonSize); // 37
  static const double adminOrdersToggleToList = 16; // assumed
  static const double adminOrdersPaddingH = 16;
  static const double adminOrderRowGap = 8; // assumed
  static const double adminOrderDetailsTop = 8;
  static const double adminOrderLabelGap = 8; // "Expected Delivery:" → date
  static const double adminOrderSmallLabelGap = 4; // assumed (row 3)

  // Status badge
  static const double statusBadgeWidth = 80;
  static const double statusBadgeHeight = 24;
  static const double statusBadgeRadius = 12;

  // ───────── Admin Order Summary ─────────
  // Top bar + Order ID like the user Order Summary (back 52, id 115).
  static const double aosRowsToCard = 8;
  static const double aosCardPadding = 12;
  static const double aosCardTitleToText = 6;
  static const double aosCardToInstructions = 16;
  static const double aosInstructionsLeft = 16;
  static const double aosInstructionsTitleToText = 8;
  static const double aosInstructionsToTotal = 24;
  static const double aosTotalGap = 40;
  static const double aosBottomPadding = 24; // assumed
  static const double fontAosCardTitle = 14;
  static const double fontAosCardText = 13;

  // ───────── Deals ─────────
  static const double dealsListTop = 16; // assumed (bar → first card)
  static const double dealCardPadding = 10;
  static const double dealCardRadius = 6;
  static const double dealImageSize = 64;
  static const double dealImageRadius = 6;
  static const double dealImageToText = 10;
  static const double dealTitleToItems = 2; // assumed
  static const double dealItemsToPrice = 4; // assumed
  static const double dealSwitchToEdit = 8; // assumed
  static const double dealPhotoHeight = 92;
  static const double dealFormSubtitleToFields = 24; // assumed
  static const double fontDealTitle = 14;
  static const double fontDealItems = 11;

  // Item picker sheet
  static const double pickerHeightFactor = 0.8; // assumed
  static const double pickerPadding = 16; // assumed
  static const double pickerHeaderHeight = 36; // assumed
  static const double pickerRowHeight = 44; // assumed

  // Home "Deals"
  static const double homeDealsTitleToList = 12; // assumed
  static const double homeDealCardWidth = 240;
  static const double homeDealCardHeight = 120;
  static const double homeDealCardPadding = 10;
  static const double homeDealCardRadius = 8;
  static const double homeDealImageSize = 100;
  static const double homeDealImageRadius = 8;
  static const double homeDealImageToText = 10;
  static const double homeDealSpacing = 12; // assumed
  static const double homeDealListPaddingV = 4; // assumed (shadow room)
  static const double fontHomeDealTitle = 13;
  static const double fontHomeDealItems = 10;
  static const double fontStatusBadge = 11;
  static const double fontAdminOrderSmall = 11;
  static const double fontViewDetails = 10;

  // ───────── Dashboard small stat cards ("20 RUNNING ORDERS") ─────────
  static const double smallStatTopGap = 14;
  static const double smallStatGap = 14; // assumed (= statCardGap)
  static const double smallStatHeight = 90;
  static const double smallStatRadius = 20;
  static const double smallStatShadowBlur = 10;
  static const double smallStatShadowOffsetY = 2; // assumed
  static const double smallStatPadding = 14;
  static const double smallStatNumberToLabel = 4;
  static const double fontSmallStatNumber = 34;
  static const double fontSmallStatLabel = 10;
  static const double smallStatLabelSpacing = 0.5;
  static const double smallStatNumberLineHeight = 1.0; // assumed (fits 90)
  static const double bellDotSize = 8;

  // ───────── Running Orders sheet ─────────
  static const double ordersSheetHeightFactor = 0.8;
  static const double ordersSheetRadius = 24;
  static const double sheetHandleWidthFigma = 60;
  static const double sheetHandleHeightFigma = 5;
  static const double sheetHandleRadiusFigma = 3;
  static const double ordersSheetHandleTop = 12;
  static const double ordersSheetHandleToTitle = 24;
  static const double ordersSheetPaddingH = 24;
  static const double ordersSheetTitleToList = 24; // assumed
  static const double ordersSheetRowGap = 24;
  static const double ordersSheetRowHeight = 102;
  static const double ordersSheetImageSize = 102;
  static const double ordersSheetImageRadius = 20;
  static const double ordersSheetImageToText = 14;
  static const double ordersSheetLineGap = 4;
  static const double ordersSheetButtonHeight = 30;
  static const double ordersSheetButtonRadius = 6;
  static const double ordersSheetButtonGap = 10;
  static const double ordersSheetButtonPaddingH = 12; // assumed
  static const double ordersSheetTotalToButtons = 8; // assumed (min gap)
  static const double ordersSheetBottom = 24; // assumed
  static const double fontOrdersSheetTitle = 17;
  static const double fontOrdersSheetText = 14;
  static const double fontOrdersSheetTotal = 18;
  static const double fontOrdersSheetButton = 12;

  // ───────── Notifications ─────────
  static const double adminLeftTitleGap = 12; // back button → title
  static const double notifBarToTabs = 16; // assumed
  static const double notifTabHeight = 44; // assumed
  static const double notifTabIndicatorExtra = 24; // text width + 24
  static const double notifTabIndicator = 2;
  static const double notifPaddingH = 24;
  static const double notifRowHeight = 76;
  static const double notifAvatarSize = 54;
  static const double notifAvatarToText = 12;
  static const double notifTextToTime = 6;
  static const double notifTextToImage = 12; // assumed
  static const double notifImageSize = 54;
  static const double notifImageRadius = 8;
  static const double fontNotifText = 13;
  static const double fontNotifTime = 10;

  // ───────── Reviews ─────────
  static const double reviewsBarToList = 24; // assumed
  static const double reviewsPaddingH = 24;
  static const double reviewGap = 18;
  static const double reviewAvatarSize = 43;
  static const double reviewAvatarToCard = 12;
  static const double reviewCardRadius = 12;
  static const double reviewCardPadding = 14;
  static const double reviewDateToTitle = 6;
  static const double reviewTitleToStars = 4;
  static const double reviewStarSize = 14;
  static const double reviewStarsToText = 8;
  static const double reviewMoreIconSize = 18;
  static const double fontReviewDate = 12;
  static const double fontReviewTitle = 13;
  static const double fontReviewText = 11;

  // ───────── Sample data seed (no Figma frame: all assumed) ─────────
  /// Dashboard "Setting up sample data..." banner, floating above the
  /// bottom of the tab (never moves the Figma layout).
  static const double seedBannerBottom = 16;
  static const double seedBannerPaddingH = 16;
  static const double seedBannerPaddingV = 10;
  static const double seedBannerRadius = 8;
  static const double seedBannerSpinner = 14;
  static const double seedBannerSpinnerStroke = 2;
  static const double seedBannerGap = 10;
  static const double fontSeedBanner = 12;

  /// ComingSoonBody: gap under its optional footer (assumed).
  static const double comingSoonFooterBottom = 24;

  // ───────── Admin Profile tab (Figma "Supplier profile") ─────────
  // Figma tops include the 44 status bar.
  static const double _apTopBarTop = 46; // assumed (= user Profile bar)
  static const double _apHeaderTop = 96;
  static const double apTopBarTop = _apTopBarTop - figmaStatusBar; // 2
  static const double apTopBarToHeader =
      _apHeaderTop - (_apTopBarTop + adminMenuButtonSize); // 10
  static const double apPencilSize = 22;
  static const double apPhotoSize = 96;
  static const double apPhotoLeft = 20;
  static const double _apInfoLeft = 126;
  static const double apPhotoToInfo =
      _apInfoLeft - apPhotoLeft - apPhotoSize; // 10
  static const double storeRingWidth = 2;
  static const double apInfoRight = 16;
  static const double apInfoLineGap = 6;
  static const double apAddressWidth = 181;
  static const double apDirectionSize = 22;
  static const double apDirectionRight = 23;
  static const double apRatingStar = 12;
  static const double apRatingToStar = 4;
  static const double apHeaderToList = 40;
  static const double apReviewBlockHeight = 158;
  static const double apReviewGap = 24;
  static const double apQuoteSize = 26;
  static const double apQuoteToText = 10;
  static const double apTextToName = 12;
  static const double apNameToDate = 2;
  static const double apReviewStar = 10;
  static const double apListBottom = 16; // assumed
  static const double fontApBusinessName = 16;
  static const double fontApRating = 11;
  static const double fontApContact = 11;
  static const double fontApAddress = 10;
  static const double apLatoLineHeight = 1.2; // assumed (no Figma value)
  static const double fontApReviewText = 13;
  static const double fontApReviewName = 13;
  static const double fontApReviewRating = 10;
  static const double fontApReviewDate = 11;

  // ───────── Admin Edit Profile (Figma "Edit Profile", Business Name) ─────────
  static const double _aepTopBarTop = 46; // assumed (= user Edit Profile)
  static const double _aepPhotoTop = 126;
  static const double aepPhotoSize = 94;
  static const double _aepFirstLabelTop = 261;
  static const double _aepFirstFieldTop = 274;
  static const double _aepEmailLabelTop = 350;
  static const double _aepAddressFieldTop = 541;
  static const double _aepButtonTop = 656;
  static const double aepTopBarTop = _aepTopBarTop - figmaStatusBar; // 2
  static const double aepTopBarToPhoto =
      _aepPhotoTop - (_aepTopBarTop + adminMenuButtonSize); // 40
  static const double aepPhotoToFirstLabel =
      _aepFirstLabelTop - (_aepPhotoTop + aepPhotoSize); // 41
  static const double aepLabelHeight =
      _aepFirstFieldTop - _aepFirstLabelTop; // 13 (label box, no gap)
  static const double aepLabelInset = 8;
  static const double aepFieldHeight = 48;
  static const double aepFieldRadius = 6;
  static const double aepFieldToNextLabel =
      _aepEmailLabelTop - (_aepFirstFieldTop + aepFieldHeight); // 28
  static const double aepAddressHeight = 82;
  static const int aepAddressLines = 4; // 4 lines of 17 + 2 x 7 = 82
  static const double aepAddressToButton =
      _aepButtonTop - (_aepAddressFieldTop + aepAddressHeight); // 33
  static const double aepPaddingH = 39;
  static const double aepButtonPaddingH = 37;
  static const double aepButtonHeight = 46;
  static const double aepButtonRadius = 6;
  static const double aepBadgeSize = 22;
  static const double aepBadgeIconSize = 13;
  static const double aepScrollBottom = 24; // assumed
  static const double fontAepLabel = 10;
  static const double aepLabelLineHeight = 1.3; // 13px box
  static const double fontAepField = 11;
  static const double fontAepButton = 16;

  // Admin Order Summary "Order Status" dropdown (Figma; gap assumed).
  static const double aosTotalToStatus = 24; // assumed
  static const double fontAosStatusValue = 12;
}
