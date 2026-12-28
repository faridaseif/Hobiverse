/// Spacing, radius and size tokens. Never hard-code numbers in widgets.
abstract class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

/// Corner radius tokens.
abstract class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 20.0;
  static const card = 18.0;
  static const pill = 100.0; // fully rounded ends
}

/// Fixed sizes for icons and controls.
abstract class AppSizes {
  // A browser window wider than this shows the app in a phone-sized frame.
  static const phoneFrameBreakpoint = 600.0;
  static const phoneFrameWidth = 430.0;

  static const buttonHeight = 48.0;
  static const spinner = 20.0;
  static const spinnerStroke = 2.0;
  static const stateIcon = 64.0;
  static const gridCardWidth = 220.0; // widest a grid card can be
  static const gridCardRatio = 0.75; // card width divided by height
  static const menuHeight = 320.0; // long dropdown lists scroll
  static const pageWidth = 600.0; // widest the browse page gets
  static const listingCardHeight = 264.0;
  static const listingCardWidth = 172.0; // in a horizontal row
  static const wideCardHeight = 132.0;
  static const wideCardPhoto = 132.0;
  static const categoryTileRatio = 0.82; // tile width divided by height
  static const heartButton = 32.0;
  static const roundButton = 40.0; // the light and dark toggle
  static const smallIcon = 18.0;
  static const avatarRadius = 10.0;
  static const profileAvatarRadius = 44.0; // the big photo on the profile
  static const chatAvatarRadius = 24.0; // in the Messages list
  static const bannerHeight = 176.0;
  static const smallFabHeight = 44.0; // the "List an Item" button
  static const categoryTileWidth = 105.0; // in the scrolling row
  static const categoryRowHeight = 126.0; // square photo plus name
  static const fabClearance = 88.0; // space under the last card
  static const cardElevation = 2.0;
  static const borderWidth = 2.0;
}
