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
  // Tablets, browsers and phones held sideways.
  static const wideWindow = 600.0; // from here the tabs move to the side
  static const twoPanels = 720.0; // from here a page is split in two
  static const widePageWidth = 1040.0; // widest a page with a grid gets

  static const buttonHeight = 48.0;
  static const spinner = 20.0;
  static const spinnerStroke = 2.0;
  static const gridCardWidth = 220.0; // widest a grid card can be
  static const gridCardRatio = 0.75; // card width divided by height
  static const menuHeight = 320.0; // long dropdown lists scroll
  static const pageWidth = 600.0; // widest a form or a reading page gets
  static const gridTileWidth = 200.0; // about this wide, 2 or more in a row
  static const listingCardHeight = 264.0;
  static const tallCardHeight = 288.0; // the staggered marketplace grid
  static const shortCardHeight = 228.0;
  static const listingCardWidth = 172.0; // in a horizontal row
  static const wideCardHeight = 132.0;
  static const wideCardPhoto = 132.0;
  static const categoryTileRatio = 0.82; // tile width divided by height
  static const heartButton = 32.0;
  static const roundButton = 40.0; // the light and dark toggle
  static const badgeIcon = 12.0; // inside a tiny round badge
  static const smallIcon = 18.0;
  static const avatarRadius = 10.0;
  static const replyAvatar = 16.0;
  static const profileAvatarRadius = 44.0; // the big photo on the profile
  static const chatPhoto = 200.0; // a photo in a chat bubble
  static const chatAvatarRadius = 24.0; // in the Messages list
  static const bannerHeight = 176.0;
  static const placePillWidth = 132.0; // beside the marketplace search
  static const smallFabHeight = 44.0; // the "List an Item" button
  static const categoryTileWidth = 105.0; // in the scrolling row
  static const categoryRowHeight = 126.0; // square photo plus name
  static const fabClearance = 88.0; // space under the last card
  static const cardElevation = 2.0;
  static const borderWidth = 2.0;
  static const tabLine = 4.0; // under the open tab

  static const mapPin = 48.0;
  static const smallMap = 180.0; // on an event's page

  // The hobby club shapes.
  static const patch = 72.0; // a club patch in a row
  static const patchLarge = 104.0; // on a club's page
  static const patchSmall = 44.0; // a patch stuck on a photo
  static const patchTile = 84.0; // the patch with its name
  static const patchRowHeight = 104.0;
  static const notch = 9.0; // the bites in a ticket
  static const ticketStub = 76.0; // the date end of a ticket
  static const ticketWidth = 292.0; // in a horizontal row
  static const ticketHeight = 128.0;
  static const ticketPhoto = 168.0; // on the big ticket
  static const ticketHero = 210.0; // the photo on an event's page
  static const spine = 14.0; // the stitched edge of a note
  static const showcaseRatio = 1.15; // photo width divided by height
}
