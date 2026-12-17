import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hobiverse'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Find your hobby. Find your people. Find your stuff.'**
  String get tagline;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @saveItem.
  ///
  /// In en, this message translates to:
  /// **'Save item'**
  String get saveItem;

  /// No description provided for @removeSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeSaved;

  /// No description provided for @priceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get priceFree;

  /// No description provided for @priceSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get priceSwap;

  /// No description provided for @priceEgp.
  ///
  /// In en, this message translates to:
  /// **'EGP {price}'**
  String priceEgp(String price);

  /// No description provided for @marketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplace;

  /// No description provided for @searchListings.
  ///
  /// In en, this message translates to:
  /// **'Search items, hobbies…'**
  String get searchListings;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @allHobbies.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allHobbies;

  /// No description provided for @maxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max price (EGP)'**
  String get maxPrice;

  /// No description provided for @invalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, 0 or more'**
  String get invalidPrice;

  /// No description provided for @listingType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get listingType;

  /// No description provided for @typeSell.
  ///
  /// In en, this message translates to:
  /// **'For sale'**
  String get typeSell;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// No description provided for @anyOption.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get anyOption;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get applyFilters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noListings.
  ///
  /// In en, this message translates to:
  /// **'No items match your search.'**
  String get noListings;

  /// No description provided for @sellShort.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sellShort;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover your next hobby!'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Starter kits from {price}'**
  String heroSubtitle(String price);

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore →'**
  String get explore;

  /// No description provided for @starterKitsSoon.
  ///
  /// In en, this message translates to:
  /// **'Starter kits are coming soon.'**
  String get starterKitsSoon;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all →'**
  String get seeAll;

  /// No description provided for @moreCategories.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreCategories;

  /// No description provided for @nearbyIn.
  ///
  /// In en, this message translates to:
  /// **'Nearby in {place} 📍'**
  String nearbyIn(String place);

  /// No description provided for @nothingNearby.
  ///
  /// In en, this message translates to:
  /// **'Nothing nearby yet.'**
  String get nothingNearby;

  /// No description provided for @freshListings.
  ///
  /// In en, this message translates to:
  /// **'Fresh listings'**
  String get freshListings;

  /// No description provided for @showAsList.
  ///
  /// In en, this message translates to:
  /// **'Show as list'**
  String get showAsList;

  /// No description provided for @showAsGrid.
  ///
  /// In en, this message translates to:
  /// **'Show as grid'**
  String get showAsGrid;

  /// No description provided for @listItem.
  ///
  /// In en, this message translates to:
  /// **'List an Item'**
  String get listItem;

  /// No description provided for @sellerFallback.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerFallback;

  /// No description provided for @createListingTitle.
  ///
  /// In en, this message translates to:
  /// **'List an item'**
  String get createListingTitle;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copiedToShare.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it to share.'**
  String get copiedToShare;

  /// No description provided for @statusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get statusReserved;

  /// No description provided for @conditionBrandNew.
  ///
  /// In en, this message translates to:
  /// **'Brand new'**
  String get conditionBrandNew;

  /// No description provided for @conditionLikeNew.
  ///
  /// In en, this message translates to:
  /// **'Like new'**
  String get conditionLikeNew;

  /// No description provided for @conditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get conditionGood;

  /// No description provided for @conditionFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get conditionFair;

  /// No description provided for @postedAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Posted today} =1{Posted yesterday} other{Posted {days} days ago}}'**
  String postedAgo(int days);

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @ratingSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{rating} (1 review)} other{{rating} ({count} reviews)}}'**
  String ratingSummary(int count, String rating);

  /// No description provided for @reviewsOf.
  ///
  /// In en, this message translates to:
  /// **'Reviews of {name}'**
  String reviewsOf(String name);

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @followSoon.
  ///
  /// In en, this message translates to:
  /// **'Following is coming soon.'**
  String get followSoon;

  /// No description provided for @orTradeFor.
  ///
  /// In en, this message translates to:
  /// **'Looking to trade for:'**
  String get orTradeFor;

  /// No description provided for @itemDetails.
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get itemDetails;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @moreLikeThis.
  ///
  /// In en, this message translates to:
  /// **'More like this'**
  String get moreLikeThis;

  /// No description provided for @messageSeller.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageSeller;

  /// No description provided for @chatSoon.
  ///
  /// In en, this message translates to:
  /// **'Chat coming soon'**
  String get chatSoon;

  /// No description provided for @offerSwap.
  ///
  /// In en, this message translates to:
  /// **'Offer a Swap'**
  String get offerSwap;

  /// No description provided for @requestItem.
  ///
  /// In en, this message translates to:
  /// **'Request item'**
  String get requestItem;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @markAsSold.
  ///
  /// In en, this message translates to:
  /// **'Mark as sold'**
  String get markAsSold;

  /// No description provided for @markedAsSold.
  ///
  /// In en, this message translates to:
  /// **'Marked as sold.'**
  String get markedAsSold;

  /// No description provided for @deleteListing.
  ///
  /// In en, this message translates to:
  /// **'Delete listing'**
  String get deleteListing;

  /// No description provided for @deleteListingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this listing?'**
  String get deleteListingQuestion;

  /// No description provided for @deleteListingWarning.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteListingWarning;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @listingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Listing deleted.'**
  String get listingDeleted;

  /// No description provided for @listingGone.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer available.'**
  String get listingGone;

  /// No description provided for @chooseItemToOffer.
  ///
  /// In en, this message translates to:
  /// **'Choose one of your items'**
  String get chooseItemToOffer;

  /// No description provided for @chooseItemFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose an item to offer first.'**
  String get chooseItemFirst;

  /// No description provided for @noItemsToOffer.
  ///
  /// In en, this message translates to:
  /// **'You have no active items. Write a message instead.'**
  String get noItemsToOffer;

  /// No description provided for @offerMessage.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get offerMessage;

  /// No description provided for @sendOffer.
  ///
  /// In en, this message translates to:
  /// **'Send offer'**
  String get sendOffer;

  /// No description provided for @offerSent.
  ///
  /// In en, this message translates to:
  /// **'Swap offer sent!'**
  String get offerSent;

  /// No description provided for @tradeOnly.
  ///
  /// In en, this message translates to:
  /// **'Trade only'**
  String get tradeOnly;

  /// No description provided for @markAsSwapped.
  ///
  /// In en, this message translates to:
  /// **'Mark as swapped'**
  String get markAsSwapped;

  /// No description provided for @markAsGiven.
  ///
  /// In en, this message translates to:
  /// **'Mark as given away'**
  String get markAsGiven;

  /// No description provided for @markedAsSwapped.
  ///
  /// In en, this message translates to:
  /// **'Marked as swapped.'**
  String get markedAsSwapped;

  /// No description provided for @markedAsGiven.
  ///
  /// In en, this message translates to:
  /// **'Marked as given away.'**
  String get markedAsGiven;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @yourListing.
  ///
  /// In en, this message translates to:
  /// **'Your listing'**
  String get yourListing;

  /// No description provided for @yourReviews.
  ///
  /// In en, this message translates to:
  /// **'Your reviews'**
  String get yourReviews;

  /// No description provided for @testAs.
  ///
  /// In en, this message translates to:
  /// **'Test as'**
  String get testAs;

  /// No description provided for @nowTestingAs.
  ///
  /// In en, this message translates to:
  /// **'Now testing as {name}'**
  String nowTestingAs(String name);

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get lightMode;

  /// No description provided for @myListings.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get myListings;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @myOffers.
  ///
  /// In en, this message translates to:
  /// **'My offers'**
  String get myOffers;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @noListingsOfMine.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t listed anything yet'**
  String get noListingsOfMine;

  /// No description provided for @nothingInTab.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get nothingInTab;

  /// No description provided for @noSavedListings.
  ///
  /// In en, this message translates to:
  /// **'No saved items yet.'**
  String get noSavedListings;

  /// No description provided for @removedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved.'**
  String get removedFromSaved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @noOffersReceived.
  ///
  /// In en, this message translates to:
  /// **'No offers received yet.'**
  String get noOffersReceived;

  /// No description provided for @noOffersSent.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t sent any offers yet.'**
  String get noOffersSent;

  /// No description provided for @theirItem.
  ///
  /// In en, this message translates to:
  /// **'Their item'**
  String get theirItem;

  /// No description provided for @yourItem.
  ///
  /// In en, this message translates to:
  /// **'Your item'**
  String get yourItem;

  /// No description provided for @noItemOffered.
  ///
  /// In en, this message translates to:
  /// **'No item offered'**
  String get noItemOffered;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @cancelOffer.
  ///
  /// In en, this message translates to:
  /// **'Cancel offer'**
  String get cancelOffer;

  /// No description provided for @acceptSwapQuestion.
  ///
  /// In en, this message translates to:
  /// **'Accept this swap?'**
  String get acceptSwapQuestion;

  /// No description provided for @acceptSwapWarning.
  ///
  /// In en, this message translates to:
  /// **'Both items will be reserved. Other pending offers on them will be declined.'**
  String get acceptSwapWarning;

  /// No description provided for @editListing.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get editListing;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo'**
  String get photoRequired;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add the photo.'**
  String get photoFailed;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Canon camera with lens'**
  String get titleHint;

  /// No description provided for @titleLength.
  ///
  /// In en, this message translates to:
  /// **'Use 5 to 60 characters'**
  String get titleLength;

  /// No description provided for @categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get categoryRequired;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currency;

  /// No description provided for @priceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a price above 0'**
  String get priceRequired;

  /// No description provided for @tradeForLabel.
  ///
  /// In en, this message translates to:
  /// **'Looking to trade for'**
  String get tradeForLabel;

  /// No description provided for @tradeForHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. LEGO Creator or Architecture'**
  String get tradeForHint;

  /// No description provided for @tradeForRequired.
  ///
  /// In en, this message translates to:
  /// **'Say what you want in return'**
  String get tradeForRequired;

  /// No description provided for @freeInfo.
  ///
  /// In en, this message translates to:
  /// **'People can request this item for free'**
  String get freeInfo;

  /// No description provided for @conditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get conditionNew;

  /// No description provided for @conditionRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the condition'**
  String get conditionRequired;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Anything people should know (optional)'**
  String get descriptionHint;

  /// No description provided for @publishListing.
  ///
  /// In en, this message translates to:
  /// **'Publish listing'**
  String get publishListing;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @listingLive.
  ///
  /// In en, this message translates to:
  /// **'Your listing is live!'**
  String get listingLive;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChanges;

  /// No description provided for @discardWarning.
  ///
  /// In en, this message translates to:
  /// **'What you changed will be lost.'**
  String get discardWarning;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @whoGotIt.
  ///
  /// In en, this message translates to:
  /// **'Who got it?'**
  String get whoGotIt;

  /// No description provided for @outsideHobiverse.
  ///
  /// In en, this message translates to:
  /// **'Someone outside Hobiverse'**
  String get outsideHobiverse;

  /// No description provided for @noOneAsked.
  ///
  /// In en, this message translates to:
  /// **'No one has messaged you about this item yet.'**
  String get noOneAsked;

  /// No description provided for @rateName.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String rateName(String name);

  /// No description provided for @leaveReview.
  ///
  /// In en, this message translates to:
  /// **'Leave a review'**
  String get leaveReview;

  /// No description provided for @reviewComment.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get reviewComment;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get submitReview;

  /// No description provided for @reviewSent.
  ///
  /// In en, this message translates to:
  /// **'Review sent. Thank you!'**
  String get reviewSent;

  /// No description provided for @starCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String starCount(int count);

  /// No description provided for @memberFallback.
  ///
  /// In en, this message translates to:
  /// **'Hobiverse member'**
  String get memberFallback;

  /// No description provided for @myPurchases.
  ///
  /// In en, this message translates to:
  /// **'My purchases'**
  String get myPurchases;

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'Nothing bought yet'**
  String get noPurchases;

  /// No description provided for @requestToBuy.
  ///
  /// In en, this message translates to:
  /// **'Request to buy'**
  String get requestToBuy;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSent;

  /// No description provided for @requestDelivered.
  ///
  /// In en, this message translates to:
  /// **'Your request was sent to the owner.'**
  String get requestDelivered;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @offerTypeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get offerTypeBuy;

  /// No description provided for @acceptRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Accept this request?'**
  String get acceptRequestQuestion;

  /// No description provided for @acceptRequestWarning.
  ///
  /// In en, this message translates to:
  /// **'The item will be reserved for this person. Other pending requests on it will be declined.'**
  String get acceptRequestWarning;

  /// No description provided for @reservedForYou.
  ///
  /// In en, this message translates to:
  /// **'Reserved for you, not handed over yet'**
  String get reservedForYou;

  /// No description provided for @communitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Communities'**
  String get communitiesTitle;

  /// No description provided for @communitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search communities…'**
  String get communitySearchHint;

  /// No description provided for @communityFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get communityFilterAll;

  /// No description provided for @communityFilterJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get communityFilterJoined;

  /// No description provided for @communityJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get communityJoin;

  /// No description provided for @communityJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get communityJoined;

  /// No description provided for @communityLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get communityLeave;

  /// No description provided for @communityMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No members} =1{1 member} other{{count} members}}'**
  String communityMemberCount(int count);

  /// No description provided for @communityPostCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No posts} =1{1 post} other{{count} posts}}'**
  String communityPostCount(int count);

  /// No description provided for @communityTabPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get communityTabPosts;

  /// No description provided for @communityTabQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get communityTabQuestions;

  /// No description provided for @communityTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get communityTabMembers;

  /// No description provided for @communityNoResults.
  ///
  /// In en, this message translates to:
  /// **'No communities match your search.'**
  String get communityNoResults;

  /// No description provided for @communityNoJoined.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t joined a community yet.'**
  String get communityNoJoined;

  /// No description provided for @communityNoPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts yet. Be the first to share!'**
  String get communityNoPosts;

  /// No description provided for @communityNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions yet. Ask the community!'**
  String get communityNoQuestions;

  /// No description provided for @communityNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get communityNoMembers;

  /// No description provided for @communityNotFound.
  ///
  /// In en, this message translates to:
  /// **'This community doesn\'t exist anymore.'**
  String get communityNotFound;

  /// No description provided for @communityJoinedMessage.
  ///
  /// In en, this message translates to:
  /// **'You joined {name}.'**
  String communityJoinedMessage(String name);

  /// No description provided for @communityLeftMessage.
  ///
  /// In en, this message translates to:
  /// **'You left {name}.'**
  String communityLeftMessage(String name);

  /// No description provided for @communitySignInNeeded.
  ///
  /// In en, this message translates to:
  /// **'Sign in to do this.'**
  String get communitySignInNeeded;

  /// No description provided for @communityTypeDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get communityTypeDiscussion;

  /// No description provided for @communityTypeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get communityTypeQuestion;

  /// No description provided for @communityTypeShowcase.
  ///
  /// In en, this message translates to:
  /// **'Showcase'**
  String get communityTypeShowcase;

  /// No description provided for @communityLikeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 like} other{{count} likes}}'**
  String communityLikeCount(int count);

  /// No description provided for @communityCommentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String communityCommentCount(int count);

  /// No description provided for @communityNewPost.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get communityNewPost;

  /// No description provided for @communityEditPost.
  ///
  /// In en, this message translates to:
  /// **'Edit post'**
  String get communityEditPost;

  /// No description provided for @communityPostType.
  ///
  /// In en, this message translates to:
  /// **'Post type'**
  String get communityPostType;

  /// No description provided for @communityTypeHelp.
  ///
  /// In en, this message translates to:
  /// **'Recommendations go under Discussion. Share finished projects as a Showcase.'**
  String get communityTypeHelp;

  /// No description provided for @communityPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get communityPostTitle;

  /// No description provided for @communityPostBody.
  ///
  /// In en, this message translates to:
  /// **'What do you want to share?'**
  String get communityPostBody;

  /// No description provided for @communityTextRequired.
  ///
  /// In en, this message translates to:
  /// **'Write something first.'**
  String get communityTextRequired;

  /// No description provided for @communityTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long: {max} characters at most.'**
  String communityTextTooLong(int max);

  /// No description provided for @communityPhotoLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {count} photos.'**
  String communityPhotoLimit(int count);

  /// No description provided for @communityPhotosLocked.
  ///
  /// In en, this message translates to:
  /// **'Photos can\'t be changed after posting.'**
  String get communityPhotosLocked;

  /// No description provided for @communityPublish.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get communityPublish;

  /// No description provided for @communityPosted.
  ///
  /// In en, this message translates to:
  /// **'Your post is live.'**
  String get communityPosted;

  /// No description provided for @communityPostUpdated.
  ///
  /// In en, this message translates to:
  /// **'Post updated.'**
  String get communityPostUpdated;

  /// No description provided for @communityPostDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted.'**
  String get communityPostDeleted;

  /// No description provided for @communityDeletePostQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get communityDeletePostQuestion;

  /// No description provided for @communityDeletePostWarning.
  ///
  /// In en, this message translates to:
  /// **'Its comments and likes will be deleted too. This can\'t be undone.'**
  String get communityDeletePostWarning;

  /// No description provided for @communityPostNotFound.
  ///
  /// In en, this message translates to:
  /// **'This post was deleted.'**
  String get communityPostNotFound;

  /// No description provided for @communityLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get communityLike;

  /// No description provided for @communityUnlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get communityUnlike;

  /// No description provided for @communityMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get communityMoreActions;

  /// No description provided for @communityCommentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get communityCommentsTitle;

  /// No description provided for @communityAnswersTitle.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get communityAnswersTitle;

  /// No description provided for @communityNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet. Start the conversation!'**
  String get communityNoComments;

  /// No description provided for @communityNoAnswers.
  ///
  /// In en, this message translates to:
  /// **'No answers yet. Help out!'**
  String get communityNoAnswers;

  /// No description provided for @communityWriteComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get communityWriteComment;

  /// No description provided for @communityWriteAnswer.
  ///
  /// In en, this message translates to:
  /// **'Write an answer…'**
  String get communityWriteAnswer;

  /// No description provided for @communityReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get communityReply;

  /// No description provided for @communityReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String communityReplyingTo(String name);

  /// No description provided for @communityCancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get communityCancelReply;

  /// No description provided for @communitySend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get communitySend;

  /// No description provided for @communityEditComment.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get communityEditComment;

  /// No description provided for @communityDeleteCommentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get communityDeleteCommentQuestion;

  /// No description provided for @communityDeleteCommentWarning.
  ///
  /// In en, this message translates to:
  /// **'Its replies will be deleted too. This can\'t be undone.'**
  String get communityDeleteCommentWarning;

  /// No description provided for @communityCommentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Comment deleted.'**
  String get communityCommentDeleted;

  /// No description provided for @communityBestAnswer.
  ///
  /// In en, this message translates to:
  /// **'Best answer'**
  String get communityBestAnswer;

  /// No description provided for @communityMarkBest.
  ///
  /// In en, this message translates to:
  /// **'Mark as best answer'**
  String get communityMarkBest;

  /// No description provided for @communityUnmarkBest.
  ///
  /// In en, this message translates to:
  /// **'Remove best answer'**
  String get communityUnmarkBest;

  /// No description provided for @communityNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do that.'**
  String get communityNotAllowed;

  /// No description provided for @communityInvalidReply.
  ///
  /// In en, this message translates to:
  /// **'You can only reply to a top-level comment.'**
  String get communityInvalidReply;

  /// No description provided for @communityFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get communityFollowing;

  /// No description provided for @communityUnfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get communityUnfollow;

  /// No description provided for @communityFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get communityFollowers;

  /// No description provided for @communityFollowerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follower} other{{count} followers}}'**
  String communityFollowerCount(int count);

  /// No description provided for @communityFollowingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} following'**
  String communityFollowingCount(int count);

  /// No description provided for @communityNoFollowers.
  ///
  /// In en, this message translates to:
  /// **'No followers yet.'**
  String get communityNoFollowers;

  /// No description provided for @communityNoFollowing.
  ///
  /// In en, this message translates to:
  /// **'Not following anyone yet.'**
  String get communityNoFollowing;

  /// No description provided for @communityNowFollowing.
  ///
  /// In en, this message translates to:
  /// **'You\'re following {name}.'**
  String communityNowFollowing(String name);

  /// No description provided for @communityUnfollowed.
  ///
  /// In en, this message translates to:
  /// **'You unfollowed {name}.'**
  String communityUnfollowed(String name);

  /// No description provided for @communityNoMemberPosts.
  ///
  /// In en, this message translates to:
  /// **'{name} hasn\'t posted yet.'**
  String communityNoMemberPosts(String name);

  /// No description provided for @communityMyPage.
  ///
  /// In en, this message translates to:
  /// **'My community page'**
  String get communityMyPage;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @eventsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get eventsAll;

  /// No description provided for @eventsWorkshops.
  ///
  /// In en, this message translates to:
  /// **'Workshops'**
  String get eventsWorkshops;

  /// No description provided for @eventsMeetups.
  ///
  /// In en, this message translates to:
  /// **'Meetups'**
  String get eventsMeetups;

  /// No description provided for @eventTypeWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get eventTypeWorkshop;

  /// No description provided for @eventTypeMeetup.
  ///
  /// In en, this message translates to:
  /// **'Meetup'**
  String get eventTypeMeetup;

  /// No description provided for @eventsHobby.
  ///
  /// In en, this message translates to:
  /// **'Hobby'**
  String get eventsHobby;

  /// No description provided for @eventsAnyHobby.
  ///
  /// In en, this message translates to:
  /// **'Any hobby'**
  String get eventsAnyHobby;

  /// No description provided for @eventsAllEgypt.
  ///
  /// In en, this message translates to:
  /// **'All Egypt'**
  String get eventsAllEgypt;

  /// No description provided for @eventsNone.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events match your filters.'**
  String get eventsNone;

  /// No description provided for @eventsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get eventsCreate;

  /// No description provided for @eventGoingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} going'**
  String eventGoingCount(int count);

  /// No description provided for @eventSpotsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot left} other{{count} spots left}}'**
  String eventSpotsLeft(int count);

  /// No description provided for @eventFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get eventFull;

  /// No description provided for @eventYouAreGoing.
  ///
  /// In en, this message translates to:
  /// **'You\'re going'**
  String get eventYouAreGoing;

  /// No description provided for @eventRsvp.
  ///
  /// In en, this message translates to:
  /// **'I\'m going'**
  String get eventRsvp;

  /// No description provided for @eventCancelRsvp.
  ///
  /// In en, this message translates to:
  /// **'Cancel my RSVP'**
  String get eventCancelRsvp;

  /// No description provided for @eventRsvpDone.
  ///
  /// In en, this message translates to:
  /// **'See you there!'**
  String get eventRsvpDone;

  /// No description provided for @eventRsvpCancelled.
  ///
  /// In en, this message translates to:
  /// **'Your RSVP was cancelled.'**
  String get eventRsvpCancelled;

  /// No description provided for @eventFullError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this event is full.'**
  String get eventFullError;

  /// No description provided for @eventOrganizedBy.
  ///
  /// In en, this message translates to:
  /// **'Organized by {name}'**
  String eventOrganizedBy(String name);

  /// No description provided for @eventWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get eventWhen;

  /// No description provided for @eventWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get eventWhere;

  /// No description provided for @eventPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get eventPrice;

  /// No description provided for @eventPlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get eventPlaces;

  /// No description provided for @eventNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get eventNoLimit;

  /// No description provided for @eventCapacityLine.
  ///
  /// In en, this message translates to:
  /// **'{going} of {capacity} places taken'**
  String eventCapacityLine(int going, int capacity);

  /// No description provided for @eventAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get eventAbout;

  /// No description provided for @eventAttendees.
  ///
  /// In en, this message translates to:
  /// **'Who\'s going'**
  String get eventAttendees;

  /// No description provided for @eventNoAttendees.
  ///
  /// In en, this message translates to:
  /// **'Nobody is going yet. Be the first!'**
  String get eventNoAttendees;

  /// No description provided for @eventNotFound.
  ///
  /// In en, this message translates to:
  /// **'This event was cancelled.'**
  String get eventNotFound;

  /// No description provided for @eventDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel event'**
  String get eventDeleteAction;

  /// No description provided for @eventDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this event?'**
  String get eventDeleteQuestion;

  /// No description provided for @eventDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'It will be deleted for everyone who is going. This can\'t be undone.'**
  String get eventDeleteWarning;

  /// No description provided for @eventDeleted.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled.'**
  String get eventDeleted;

  /// No description provided for @eventTimeRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String eventTimeRange(String start, String end);

  /// No description provided for @eventFormType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get eventFormType;

  /// No description provided for @eventFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get eventFormTitle;

  /// No description provided for @eventFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get eventFormDescription;

  /// No description provided for @eventFormVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue address'**
  String get eventFormVenue;

  /// No description provided for @eventFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventFormDate;

  /// No description provided for @eventFormStart.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get eventFormStart;

  /// No description provided for @eventFormEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends at (optional)'**
  String get eventFormEnd;

  /// No description provided for @eventFormCapacity.
  ///
  /// In en, this message translates to:
  /// **'Places (optional)'**
  String get eventFormCapacity;

  /// No description provided for @eventFormCapacityHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no limit.'**
  String get eventFormCapacityHelp;

  /// No description provided for @eventFormPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (EGP)'**
  String get eventFormPrice;

  /// No description provided for @eventFormPriceHelp.
  ///
  /// In en, this message translates to:
  /// **'0 means free.'**
  String get eventFormPriceHelp;

  /// No description provided for @eventFormPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get eventFormPhoto;

  /// No description provided for @eventFormGroupHelp.
  ///
  /// In en, this message translates to:
  /// **'Local hobby groups are meetups. Mention how often you meet in the description.'**
  String get eventFormGroupHelp;

  /// No description provided for @eventRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get eventRequired;

  /// No description provided for @eventPickOne.
  ///
  /// In en, this message translates to:
  /// **'Choose one'**
  String get eventPickOne;

  /// No description provided for @eventWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number above 0'**
  String get eventWholeNumber;

  /// No description provided for @eventEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get eventEndBeforeStart;

  /// No description provided for @eventStartInPast.
  ///
  /// In en, this message translates to:
  /// **'Pick a time in the future.'**
  String get eventStartInPast;

  /// No description provided for @eventPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish event'**
  String get eventPublish;

  /// No description provided for @eventCreated.
  ///
  /// In en, this message translates to:
  /// **'Your event is published.'**
  String get eventCreated;

  /// No description provided for @eventInvalid.
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Check the form.'**
  String get eventInvalid;

  /// No description provided for @communityReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get communityReport;

  /// No description provided for @communityReportPost.
  ///
  /// In en, this message translates to:
  /// **'Report this post'**
  String get communityReportPost;

  /// No description provided for @communityReportComment.
  ///
  /// In en, this message translates to:
  /// **'Report this comment'**
  String get communityReportComment;

  /// No description provided for @communityReportEvent.
  ///
  /// In en, this message translates to:
  /// **'Report this event'**
  String get communityReportEvent;

  /// No description provided for @communityReportMember.
  ///
  /// In en, this message translates to:
  /// **'Report this member'**
  String get communityReportMember;

  /// No description provided for @communityReportHelp.
  ///
  /// In en, this message translates to:
  /// **'Moderators will review it. The person won\'t know who reported them.'**
  String get communityReportHelp;

  /// No description provided for @communityReportReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get communityReportReason;

  /// No description provided for @communityReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get communityReportSpam;

  /// No description provided for @communityReportScam.
  ///
  /// In en, this message translates to:
  /// **'Scam or fraud'**
  String get communityReportScam;

  /// No description provided for @communityReportInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get communityReportInappropriate;

  /// No description provided for @communityReportHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or bullying'**
  String get communityReportHarassment;

  /// No description provided for @communityReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get communityReportOther;

  /// No description provided for @communityReportDetails.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get communityReportDetails;

  /// No description provided for @communityReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get communityReportSend;

  /// No description provided for @communityReportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Your report was sent to the moderators.'**
  String get communityReportSent;

  /// No description provided for @communityReportAlreadySent.
  ///
  /// In en, this message translates to:
  /// **'You already reported this.'**
  String get communityReportAlreadySent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
