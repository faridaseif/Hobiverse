import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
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

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you love?'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a few hobbies and we\'ll fill your feed with things you\'ll like.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing picked yet} =1{1 hobby picked} other{{count} hobbies picked}}'**
  String onboardingSelected(int count);

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingSaved.
  ///
  /// In en, this message translates to:
  /// **'Your hobbies are saved.'**
  String get onboardingSaved;

  /// No description provided for @noHobbies.
  ///
  /// In en, this message translates to:
  /// **'No hobbies to show yet.'**
  String get noHobbies;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover a hobby'**
  String get discoverTitle;

  /// No description provided for @discoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Beginner guides with first steps and real costs.'**
  String get discoverSubtitle;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @costRange.
  ///
  /// In en, this message translates to:
  /// **'{min} – {max}'**
  String costRange(String min, String max);

  /// No description provided for @noGuides.
  ///
  /// In en, this message translates to:
  /// **'No guides at this level yet.'**
  String get noGuides;

  /// No description provided for @noGuideYet.
  ///
  /// In en, this message translates to:
  /// **'There is no guide for this hobby yet.'**
  String get noGuideYet;

  /// No description provided for @guideFirstSteps.
  ///
  /// In en, this message translates to:
  /// **'First steps'**
  String get guideFirstSteps;

  /// No description provided for @guideWhatYouNeed.
  ///
  /// In en, this message translates to:
  /// **'What you need'**
  String get guideWhatYouNeed;

  /// No description provided for @guideLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get guideLevel;

  /// No description provided for @guideCost.
  ///
  /// In en, this message translates to:
  /// **'Starting cost'**
  String get guideCost;

  /// No description provided for @guideItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get guideItems;

  /// No description provided for @essential.
  ///
  /// In en, this message translates to:
  /// **'Essential'**
  String get essential;

  /// No description provided for @niceToHave.
  ///
  /// In en, this message translates to:
  /// **'Nice to have'**
  String get niceToHave;

  /// No description provided for @aboutPrice.
  ///
  /// In en, this message translates to:
  /// **'about {price}'**
  String aboutPrice(String price);

  /// No description provided for @buildStarterKit.
  ///
  /// In en, this message translates to:
  /// **'Build a starter kit'**
  String get buildStarterKit;

  /// No description provided for @visitCommunity.
  ///
  /// In en, this message translates to:
  /// **'Visit the community'**
  String get visitCommunity;

  /// No description provided for @starterKitTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter kit'**
  String get starterKitTitle;

  /// No description provided for @starterKitIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a hobby and a budget. We\'ll build a kit from real items on the marketplace.'**
  String get starterKitIntro;

  /// No description provided for @kitHobby.
  ///
  /// In en, this message translates to:
  /// **'Hobby'**
  String get kitHobby;

  /// No description provided for @kitHobbyRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick a hobby'**
  String get kitHobbyRequired;

  /// No description provided for @kitBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget (EGP)'**
  String get kitBudget;

  /// No description provided for @kitBudgetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a budget above 0'**
  String get kitBudgetInvalid;

  /// No description provided for @kitBuild.
  ///
  /// In en, this message translates to:
  /// **'Build my kit'**
  String get kitBuild;

  /// No description provided for @kitTotal.
  ///
  /// In en, this message translates to:
  /// **'{total} of {budget}'**
  String kitTotal(String total, String budget);

  /// No description provided for @kitLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String kitLeft(String amount);

  /// No description provided for @kitFound.
  ///
  /// In en, this message translates to:
  /// **'Found on the marketplace'**
  String get kitFound;

  /// No description provided for @kitStillNeeded.
  ///
  /// In en, this message translates to:
  /// **'Still needed'**
  String get kitStillNeeded;

  /// No description provided for @kitNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not on the marketplace within your budget yet'**
  String get kitNotListed;

  /// No description provided for @kitNothingFits.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the marketplace fits this budget yet. Try a higher budget.'**
  String get kitNothingFits;

  /// No description provided for @kitNoItems.
  ///
  /// In en, this message translates to:
  /// **'This hobby has no starter list yet.'**
  String get kitNoItems;

  /// No description provided for @kitStartHint.
  ///
  /// In en, this message translates to:
  /// **'Your kit will appear here.'**
  String get kitStartHint;

  /// No description provided for @feedEditHobbies.
  ///
  /// In en, this message translates to:
  /// **'Edit my hobbies'**
  String get feedEditHobbies;

  /// No description provided for @feedPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you love'**
  String get feedPickTitle;

  /// No description provided for @feedPickBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your hobbies to get items, communities and events made for you.'**
  String get feedPickBody;

  /// No description provided for @feedPickButton.
  ///
  /// In en, this message translates to:
  /// **'Pick hobbies'**
  String get feedPickButton;

  /// No description provided for @feedDiscoverBody.
  ///
  /// In en, this message translates to:
  /// **'Guides for beginners'**
  String get feedDiscoverBody;

  /// No description provided for @feedKitBody.
  ///
  /// In en, this message translates to:
  /// **'Start on a budget'**
  String get feedKitBody;

  /// No description provided for @feedForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedForYou;

  /// No description provided for @feedNoListings.
  ///
  /// In en, this message translates to:
  /// **'No items for your hobbies yet.'**
  String get feedNoListings;

  /// No description provided for @feedCommunities.
  ///
  /// In en, this message translates to:
  /// **'Your communities'**
  String get feedCommunities;

  /// No description provided for @feedUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming events'**
  String get feedUpcomingEvents;

  /// No description provided for @feedNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events yet.'**
  String get feedNoEvents;

  /// No description provided for @feedFromCommunity.
  ///
  /// In en, this message translates to:
  /// **'From the community'**
  String get feedFromCommunity;

  /// No description provided for @feedNoPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts yet.'**
  String get feedNoPosts;

  /// No description provided for @eventWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get eventWorkshop;

  /// No description provided for @eventMeetup.
  ///
  /// In en, this message translates to:
  /// **'Meetup'**
  String get eventMeetup;

  /// No description provided for @eventSpotsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Full} =1{1 spot left} other{{count} spots left}}'**
  String eventSpotsLeft(int count);

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @joinHobiverse.
  ///
  /// In en, this message translates to:
  /// **'Join Hobiverse'**
  String get joinHobiverse;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get noAccountYet;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccount;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @usernameRule.
  ///
  /// In en, this message translates to:
  /// **'3–20 letters, numbers or _'**
  String get usernameRule;

  /// No description provided for @confirmEmailSent.
  ///
  /// In en, this message translates to:
  /// **'We sent you a link. Open it on this device to confirm your email. Nothing there? Look in the spam folder too.'**
  String get confirmEmailSent;

  /// No description provided for @confirmEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get confirmEmailTitle;

  /// No description provided for @confirmEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you signed up with and we\'ll send a new link. If you already confirmed it, just log in.'**
  String get confirmEmailHelp;

  /// No description provided for @sendNewLink.
  ///
  /// In en, this message translates to:
  /// **'Send a new link'**
  String get sendNewLink;

  /// No description provided for @sendAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {seconds} s'**
  String sendAgainIn(int seconds);

  /// No description provided for @newLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If this account still needs confirming, a new link is on its way.'**
  String get newLinkSent;

  /// No description provided for @backToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogIn;

  /// No description provided for @linkExpired.
  ///
  /// In en, this message translates to:
  /// **'This confirmation link has expired or was already used. If you confirmed your email before, just log in.'**
  String get linkExpired;

  /// No description provided for @emailConfirmedLogIn.
  ///
  /// In en, this message translates to:
  /// **'Your email is confirmed. Log in to continue.'**
  String get emailConfirmedLogIn;

  /// No description provided for @emailConfirmedWelcome.
  ///
  /// In en, this message translates to:
  /// **'Your email is confirmed. Welcome to Hobiverse!'**
  String get emailConfirmedWelcome;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Log in again to continue.'**
  String get sessionExpired;

  /// No description provided for @logOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out of Hobiverse?'**
  String get logOutQuestion;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get bio;

  /// No description provided for @bioTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 160 characters'**
  String get bioTooLong;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your profile.'**
  String get profileNotFound;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @statListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get statListings;

  /// No description provided for @statRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get statRating;

  /// No description provided for @statReviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reviews yet} =1{1 review} other{{count} reviews}}'**
  String statReviews(int count);

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get memberSince;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location on your phone, then try again.'**
  String get locationOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow Hobiverse to use your location in your phone settings.'**
  String get locationDenied;

  /// No description provided for @locationFound.
  ///
  /// In en, this message translates to:
  /// **'Found you in {place}'**
  String locationFound(String place);

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet. Tap Message on a listing to start one.'**
  String get noChatsYet;

  /// No description provided for @sayHello.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hello!'**
  String get sayHello;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get typeMessage;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendMessage;

  /// No description provided for @aboutListing.
  ///
  /// In en, this message translates to:
  /// **'About: {title}'**
  String aboutListing(String title);

  /// No description provided for @hobiverseUser.
  ///
  /// In en, this message translates to:
  /// **'Hobiverse user'**
  String get hobiverseUser;

  /// No description provided for @noMessagesInChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get noMessagesInChat;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @notificationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationDeleted;

  /// No description provided for @notifMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a message'**
  String notifMessage(String name);

  /// No description provided for @notifOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer update from {name}'**
  String notifOffer(String name);

  /// No description provided for @notifComment.
  ///
  /// In en, this message translates to:
  /// **'{name} left you a comment'**
  String notifComment(String name);

  /// No description provided for @notifLike.
  ///
  /// In en, this message translates to:
  /// **'{name} liked your post'**
  String notifLike(String name);

  /// No description provided for @notifFollow.
  ///
  /// In en, this message translates to:
  /// **'{name} started following you'**
  String notifFollow(String name);

  /// No description provided for @notifRsvp.
  ///
  /// In en, this message translates to:
  /// **'{name} is going to your event'**
  String notifRsvp(String name);

  /// No description provided for @notifReview.
  ///
  /// In en, this message translates to:
  /// **'{name} left you a review'**
  String notifReview(String name);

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

  /// No description provided for @otherLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get otherLanguage;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @errorWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorWrongLogin;

  /// No description provided for @errorEmailUsed.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account.'**
  String get errorEmailUsed;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first. Check your inbox.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @errorTooManyEmails.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a while and try again.'**
  String get errorTooManyEmails;

  /// No description provided for @errorEmailRefused.
  ///
  /// In en, this message translates to:
  /// **'We can\'t send emails to this address.'**
  String get errorEmailRefused;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errorNoConnection;

  /// No description provided for @errorUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is taken.'**
  String get errorUsernameTaken;

  /// No description provided for @errorSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Please sign in first.'**
  String get errorSignInFirst;

  /// No description provided for @errorOfferPending.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending offer on this listing.'**
  String get errorOfferPending;

  /// No description provided for @errorListingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer available.'**
  String get errorListingUnavailable;

  /// No description provided for @errorDealClosed.
  ///
  /// In en, this message translates to:
  /// **'This deal is closed and cannot be changed.'**
  String get errorDealClosed;

  /// No description provided for @errorAlreadyReviewed.
  ///
  /// In en, this message translates to:
  /// **'You already reviewed this deal.'**
  String get errorAlreadyReviewed;

  /// No description provided for @errorReviewAfterDeal.
  ///
  /// In en, this message translates to:
  /// **'You can review after the deal is done.'**
  String get errorReviewAfterDeal;

  /// No description provided for @errorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do this.'**
  String get errorNotAllowed;

  /// No description provided for @myEvents.
  ///
  /// In en, this message translates to:
  /// **'My events'**
  String get myEvents;

  /// No description provided for @myEventsNone.
  ///
  /// In en, this message translates to:
  /// **'You\'re not going to any events yet.'**
  String get myEventsNone;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @memberListings.
  ///
  /// In en, this message translates to:
  /// **'Items for sale or swap'**
  String get memberListings;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navHome;

  /// No description provided for @navMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get navMarketplace;

  /// No description provided for @navCommunities.
  ///
  /// In en, this message translates to:
  /// **'Communities'**
  String get navCommunities;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @feedMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String feedMorning(String name);

  /// No description provided for @feedAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String feedAfternoon(String name);

  /// No description provided for @feedEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String feedEvening(String name);

  /// No description provided for @feedClubs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 community} other{{count} communities}}'**
  String feedClubs(int count);

  /// No description provided for @feedEventsSoon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no events this week} =1{1 event this week} other{{count} events this week}}'**
  String feedEventsSoon(int count);

  /// No description provided for @feedAnswers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Be the first to answer} =1{1 answer} other{{count} answers}}'**
  String feedAnswers(int count);

  /// No description provided for @feedTryNew.
  ///
  /// In en, this message translates to:
  /// **'Try something new'**
  String get feedTryNew;

  /// No description provided for @feedNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get feedNextUp;

  /// No description provided for @eventPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your event'**
  String get eventPreviewTitle;

  /// No description provided for @eventPreviewVenue.
  ///
  /// In en, this message translates to:
  /// **'Somewhere nice'**
  String get eventPreviewVenue;

  /// No description provided for @dealDone.
  ///
  /// In en, this message translates to:
  /// **'Deal done'**
  String get dealDone;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @loadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingMore;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @sendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get sendPhoto;

  /// No description provided for @eventEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEdit;

  /// No description provided for @eventSaved.
  ///
  /// In en, this message translates to:
  /// **'Your changes are saved.'**
  String get eventSaved;

  /// No description provided for @eventCapacityTooLow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person is already going} other{{count} people are already going}}'**
  String eventCapacityTooLow(int count);

  /// No description provided for @draftSave.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get draftSave;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device.'**
  String get draftSaved;

  /// No description provided for @draftFailed.
  ///
  /// In en, this message translates to:
  /// **'The draft could not be saved.'**
  String get draftFailed;

  /// No description provided for @draftKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as a draft?'**
  String get draftKeepTitle;

  /// No description provided for @draftKeepText.
  ///
  /// In en, this message translates to:
  /// **'You can go on with it later from your profile.'**
  String get draftKeepText;

  /// No description provided for @draftsTitle.
  ///
  /// In en, this message translates to:
  /// **'My drafts'**
  String get draftsTitle;

  /// No description provided for @draftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No drafts yet. Unfinished posts, events and listings appear here.'**
  String get draftsEmpty;

  /// No description provided for @draftUntitled.
  ///
  /// In en, this message translates to:
  /// **'No title yet'**
  String get draftUntitled;

  /// No description provided for @draftPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get draftPost;

  /// No description provided for @draftEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get draftEvent;

  /// No description provided for @draftListing.
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get draftListing;

  /// No description provided for @draftDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this draft?'**
  String get draftDeleteQuestion;

  /// No description provided for @checklistsTitle.
  ///
  /// In en, this message translates to:
  /// **'My checklists'**
  String get checklistsTitle;

  /// No description provided for @checklistsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No checklists yet. Make one, or save a starter kit as a checklist.'**
  String get checklistsEmpty;

  /// No description provided for @checklistNew.
  ///
  /// In en, this message translates to:
  /// **'New checklist'**
  String get checklistNew;

  /// No description provided for @checklistRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get checklistRename;

  /// No description provided for @checklistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete checklist'**
  String get checklistDelete;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get checklistTitle;

  /// No description provided for @checklistRequired.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be empty'**
  String get checklistRequired;

  /// No description provided for @checklistSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get checklistSave;

  /// No description provided for @checklistDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this checklist and everything on it?'**
  String get checklistDeleteQuestion;

  /// No description provided for @checklistEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this list yet. Add the materials and tools you need.'**
  String get checklistEmpty;

  /// No description provided for @checklistGone.
  ///
  /// In en, this message translates to:
  /// **'This checklist was deleted.'**
  String get checklistGone;

  /// No description provided for @checklistAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get checklistAddItem;

  /// No description provided for @checklistEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get checklistEditItem;

  /// No description provided for @checklistItemName.
  ///
  /// In en, this message translates to:
  /// **'Material or tool'**
  String get checklistItemName;

  /// No description provided for @checklistItemPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated price (EGP, optional)'**
  String get checklistItemPrice;

  /// No description provided for @checklistDeleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get checklistDeleteItem;

  /// No description provided for @checklistOpenListing.
  ///
  /// In en, this message translates to:
  /// **'Open in the marketplace'**
  String get checklistOpenListing;

  /// No description provided for @checklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String checklistProgress(int done, int total);

  /// No description provided for @checklistCostLeft.
  ///
  /// In en, this message translates to:
  /// **'Still to buy: about {amount} (estimate)'**
  String checklistCostLeft(String amount);

  /// No description provided for @kitSaveChecklist.
  ///
  /// In en, this message translates to:
  /// **'Save as a checklist'**
  String get kitSaveChecklist;

  /// No description provided for @kitChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'{hobby} starter kit'**
  String kitChecklistTitle(String hobby);

  /// No description provided for @mapCredit.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapCredit;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your location. Choose a governorate instead.'**
  String get locationNotFound;

  /// No description provided for @eventPinAdd.
  ///
  /// In en, this message translates to:
  /// **'Pin the place on the map (optional)'**
  String get eventPinAdd;

  /// No description provided for @eventPinSet.
  ///
  /// In en, this message translates to:
  /// **'Pinned on the map'**
  String get eventPinSet;

  /// No description provided for @eventPinHelp.
  ///
  /// In en, this message translates to:
  /// **'Everyone can see it. Choose a public place, not your home.'**
  String get eventPinHelp;

  /// No description provided for @eventPinRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the pin'**
  String get eventPinRemove;

  /// No description provided for @pickPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where is it?'**
  String get pickPlaceTitle;

  /// No description provided for @pickPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to place the pin.'**
  String get pickPlaceHint;

  /// No description provided for @pickPlaceDone.
  ///
  /// In en, this message translates to:
  /// **'Use this place'**
  String get pickPlaceDone;

  /// No description provided for @eventsMap.
  ///
  /// In en, this message translates to:
  /// **'Events near you'**
  String get eventsMap;

  /// No description provided for @eventOpenMap.
  ///
  /// In en, this message translates to:
  /// **'See it on the map'**
  String get eventOpenMap;

  /// No description provided for @mapAround.
  ///
  /// In en, this message translates to:
  /// **'Around'**
  String get mapAround;

  /// No description provided for @mapMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapMyLocation;

  /// No description provided for @mapAnyDistance.
  ///
  /// In en, this message translates to:
  /// **'Any distance'**
  String get mapAnyDistance;

  /// No description provided for @mapNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events with a pin here. Try a longer distance.'**
  String get mapNoEvents;

  /// No description provided for @mapKmAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} km away'**
  String mapKmAway(String distance);

  /// No description provided for @mapWithin.
  ///
  /// In en, this message translates to:
  /// **'Within {distance} km'**
  String mapWithin(String distance);

  /// No description provided for @mapWithoutPin.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event has no pin yet} other{{count} events have no pin yet}}'**
  String mapWithoutPin(int count);

  /// No description provided for @aiLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s limit for AI requests. Try again tomorrow.'**
  String get aiLimit;

  /// No description provided for @aiRefused.
  ///
  /// In en, this message translates to:
  /// **'The AI couldn\'t help with this text.'**
  String get aiRefused;

  /// No description provided for @aiNotFound.
  ///
  /// In en, this message translates to:
  /// **'This was deleted, or isn\'t available any more.'**
  String get aiNotFound;

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI isn\'t available right now. Try again later.'**
  String get aiUnavailable;

  /// No description provided for @aiNotice.
  ///
  /// In en, this message translates to:
  /// **'Your answers are sent to an AI service. Leave out private details.'**
  String get aiNotice;

  /// No description provided for @aiMadeBy.
  ///
  /// In en, this message translates to:
  /// **'Suggested by AI, so it can be wrong.'**
  String get aiMadeBy;

  /// No description provided for @seeTranslation.
  ///
  /// In en, this message translates to:
  /// **'See translation'**
  String get seeTranslation;

  /// No description provided for @seeOriginal.
  ///
  /// In en, this message translates to:
  /// **'See original'**
  String get seeOriginal;

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translating;

  /// No description provided for @skillLevel.
  ///
  /// In en, this message translates to:
  /// **'Your experience'**
  String get skillLevel;

  /// No description provided for @skillBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get skillBeginner;

  /// No description provided for @skillSome.
  ///
  /// In en, this message translates to:
  /// **'Some'**
  String get skillSome;

  /// No description provided for @skillExperienced.
  ///
  /// In en, this message translates to:
  /// **'Experienced'**
  String get skillExperienced;

  /// No description provided for @aiPreferences.
  ///
  /// In en, this message translates to:
  /// **'Anything else? (optional)'**
  String get aiPreferences;

  /// No description provided for @aiPreferencesLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 300 characters'**
  String get aiPreferencesLong;

  /// No description provided for @finderTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a hobby for me'**
  String get finderTitle;

  /// No description provided for @finderBody.
  ///
  /// In en, this message translates to:
  /// **'Answer five questions and get three ideas.'**
  String get finderBody;

  /// No description provided for @finderInterests.
  ///
  /// In en, this message translates to:
  /// **'What do you enjoy?'**
  String get finderInterests;

  /// No description provided for @finderInterestsRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get finderInterestsRequired;

  /// No description provided for @finderHands.
  ///
  /// In en, this message translates to:
  /// **'Making things by hand'**
  String get finderHands;

  /// No description provided for @finderOutdoors.
  ///
  /// In en, this message translates to:
  /// **'Being outdoors'**
  String get finderOutdoors;

  /// No description provided for @finderCalm.
  ///
  /// In en, this message translates to:
  /// **'Slowing down'**
  String get finderCalm;

  /// No description provided for @finderPeople.
  ///
  /// In en, this message translates to:
  /// **'Meeting people'**
  String get finderPeople;

  /// No description provided for @finderActive.
  ///
  /// In en, this message translates to:
  /// **'Being active'**
  String get finderActive;

  /// No description provided for @finderTech.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get finderTech;

  /// No description provided for @finderMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get finderMusic;

  /// No description provided for @finderArt.
  ///
  /// In en, this message translates to:
  /// **'Art and design'**
  String get finderArt;

  /// No description provided for @finderFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get finderFood;

  /// No description provided for @finderPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Solving problems'**
  String get finderPuzzles;

  /// No description provided for @finderHours.
  ///
  /// In en, this message translates to:
  /// **'Free time a week'**
  String get finderHours;

  /// No description provided for @finderFind.
  ///
  /// In en, this message translates to:
  /// **'Find my hobbies'**
  String get finderFind;

  /// No description provided for @finderResults.
  ///
  /// In en, this message translates to:
  /// **'Hobbies for you'**
  String get finderResults;

  /// No description provided for @finderFirstStep.
  ///
  /// In en, this message translates to:
  /// **'Try this first'**
  String get finderFirstStep;

  /// No description provided for @finderOpenGuide.
  ///
  /// In en, this message translates to:
  /// **'Beginner guide'**
  String get finderOpenGuide;

  /// No description provided for @finderNextEvents.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get finderNextEvents;

  /// No description provided for @finderNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events for this hobby yet.'**
  String get finderNoEvents;

  /// No description provided for @finderForSale.
  ///
  /// In en, this message translates to:
  /// **'On the marketplace'**
  String get finderForSale;

  /// No description provided for @finderNoListings.
  ///
  /// In en, this message translates to:
  /// **'Nothing listed for this hobby yet.'**
  String get finderNoListings;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Kit planner'**
  String get plannerTitle;

  /// No description provided for @plannerBody.
  ///
  /// In en, this message translates to:
  /// **'Get a kit planned for your level, budget and taste.'**
  String get plannerBody;

  /// No description provided for @plannerPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan my kit'**
  String get plannerPlan;

  /// No description provided for @plannerEssentialCost.
  ///
  /// In en, this message translates to:
  /// **'Essentials cost about {amount} if you buy them all new'**
  String plannerEssentialCost(String amount);

  /// No description provided for @plannerEstimates.
  ///
  /// In en, this message translates to:
  /// **'Prices with “about” are AI estimates. Prices on marketplace items are the sellers\' own.'**
  String get plannerEstimates;

  /// No description provided for @plannerNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not matched to a listing yet'**
  String get plannerNotListed;

  /// No description provided for @finderHoursCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String finderHoursCount(int count);

  /// No description provided for @notificationOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationOpen;

  /// No description provided for @notifEventReminder.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s event is less than a day away'**
  String notifEventReminder(String name);

  /// No description provided for @notifSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notifSettingsTitle;

  /// No description provided for @notifSettingsIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose what your phone tells you about. The list in the app always shows everything.'**
  String get notifSettingsIntro;

  /// No description provided for @notifSettingsMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notifSettingsMessages;

  /// No description provided for @notifSettingsOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers and reviews'**
  String get notifSettingsOffers;

  /// No description provided for @notifSettingsCommunity.
  ///
  /// In en, this message translates to:
  /// **'Comments, likes and followers'**
  String get notifSettingsCommunity;

  /// No description provided for @notifSettingsEvents.
  ///
  /// In en, this message translates to:
  /// **'Events and reminders'**
  String get notifSettingsEvents;

  /// No description provided for @notifSettingsOnlyPhone.
  ///
  /// In en, this message translates to:
  /// **'These are used by the Hobiverse app on Android phones.'**
  String get notifSettingsOnlyPhone;

  /// No description provided for @notifSettingsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Hobiverse on this phone. Turn them on in your phone\'s settings, under Apps.'**
  String get notifSettingsBlocked;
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
