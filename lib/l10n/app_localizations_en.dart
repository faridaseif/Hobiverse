// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hobiverse';

  @override
  String get tagline => 'Find your hobby. Find your people. Find your stuff.';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get saveItem => 'Save item';

  @override
  String get removeSaved => 'Remove from saved';

  @override
  String get priceFree => 'Free';

  @override
  String get priceSwap => 'Swap';

  @override
  String priceEgp(String price) {
    return 'EGP $price';
  }

  @override
  String get marketplace => 'Marketplace';

  @override
  String get searchListings => 'Search items, hobbies…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filters => 'Filters';

  @override
  String get allHobbies => 'All';

  @override
  String get maxPrice => 'Max price (EGP)';

  @override
  String get invalidPrice => 'Enter a number, 0 or more';

  @override
  String get listingType => 'Type';

  @override
  String get typeSell => 'For sale';

  @override
  String get governorate => 'Governorate';

  @override
  String get anyOption => 'Any';

  @override
  String get applyFilters => 'Show results';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noListings => 'No items match your search.';

  @override
  String get sellShort => 'Sell';

  @override
  String get heroTitle => 'Discover your next hobby!';

  @override
  String heroSubtitle(String price) {
    return 'Starter kits from $price';
  }

  @override
  String get explore => 'Explore →';

  @override
  String get categories => 'Categories';

  @override
  String get seeAll => 'See all →';

  @override
  String get moreCategories => 'More';

  @override
  String nearbyIn(String place) {
    return 'Nearby in $place 📍';
  }

  @override
  String get nothingNearby => 'Nothing nearby yet.';

  @override
  String get freshListings => 'Fresh listings';

  @override
  String get showAsList => 'Show as list';

  @override
  String get showAsGrid => 'Show as grid';

  @override
  String get listItem => 'List an Item';

  @override
  String get sellerFallback => 'Seller';

  @override
  String get createListingTitle => 'List an item';

  @override
  String get back => 'Back';

  @override
  String get share => 'Share';

  @override
  String get copiedToShare => 'Copied. Paste it to share.';

  @override
  String get statusReserved => 'Reserved';

  @override
  String get conditionBrandNew => 'Brand new';

  @override
  String get conditionLikeNew => 'Like new';

  @override
  String get conditionGood => 'Good';

  @override
  String get conditionFair => 'Fair';

  @override
  String postedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Posted $days days ago',
      one: 'Posted yesterday',
      zero: 'Posted today',
    );
    return '$_temp0';
  }

  @override
  String get noReviews => 'No reviews yet';

  @override
  String ratingSummary(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rating ($count reviews)',
      one: '$rating (1 review)',
    );
    return '$_temp0';
  }

  @override
  String reviewsOf(String name) {
    return 'Reviews of $name';
  }

  @override
  String get follow => 'Follow';

  @override
  String get orTradeFor => 'Looking to trade for:';

  @override
  String get itemDetails => 'Item details';

  @override
  String get category => 'Category';

  @override
  String get condition => 'Condition';

  @override
  String get location => 'Location';

  @override
  String get moreLikeThis => 'More like this';

  @override
  String get messageSeller => 'Message';

  @override
  String get offerSwap => 'Offer a Swap';

  @override
  String get requestItem => 'Request item';

  @override
  String get edit => 'Edit';

  @override
  String get markAsSold => 'Mark as sold';

  @override
  String get markedAsSold => 'Marked as sold.';

  @override
  String get deleteListing => 'Delete listing';

  @override
  String get deleteListingQuestion => 'Delete this listing?';

  @override
  String get deleteListingWarning => 'This cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get listingDeleted => 'Listing deleted.';

  @override
  String get listingGone => 'This item is no longer available.';

  @override
  String get chooseItemToOffer => 'Choose one of your items';

  @override
  String get chooseItemFirst => 'Choose an item to offer first.';

  @override
  String get noItemsToOffer =>
      'You have no active items. Write a message instead.';

  @override
  String get offerMessage => 'Message (optional)';

  @override
  String get sendOffer => 'Send offer';

  @override
  String get offerSent => 'Swap offer sent!';

  @override
  String get tradeOnly => 'Trade only';

  @override
  String get markAsSwapped => 'Mark as swapped';

  @override
  String get markAsGiven => 'Mark as given away';

  @override
  String get markedAsSwapped => 'Marked as swapped.';

  @override
  String get markedAsGiven => 'Marked as given away.';

  @override
  String get completed => 'Completed';

  @override
  String get you => 'You';

  @override
  String get yourListing => 'Your listing';

  @override
  String get yourReviews => 'Your reviews';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get lightMode => 'Light mode';

  @override
  String get myListings => 'My listings';

  @override
  String get savedTitle => 'Saved';

  @override
  String get myOffers => 'My offers';

  @override
  String get statusActive => 'Active';

  @override
  String get noListingsOfMine => 'You haven\'t listed anything yet';

  @override
  String get nothingInTab => 'Nothing here yet.';

  @override
  String get noSavedListings => 'No saved items yet.';

  @override
  String get removedFromSaved => 'Removed from saved.';

  @override
  String get undo => 'Undo';

  @override
  String get received => 'Received';

  @override
  String get sent => 'Sent';

  @override
  String get noOffersReceived => 'No offers received yet.';

  @override
  String get noOffersSent => 'You haven\'t sent any offers yet.';

  @override
  String get theirItem => 'Their item';

  @override
  String get yourItem => 'Your item';

  @override
  String get noItemOffered => 'No item offered';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get cancelOffer => 'Cancel offer';

  @override
  String get acceptSwapQuestion => 'Accept this swap?';

  @override
  String get acceptSwapWarning =>
      'Both items will be reserved. Other pending offers on them will be declined.';

  @override
  String get editListing => 'Edit listing';

  @override
  String get photos => 'Photos';

  @override
  String get addPhotos => 'Add photos';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get coverPhoto => 'Cover';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoRequired => 'Add at least one photo';

  @override
  String get photoFailed => 'Could not add the photo.';

  @override
  String get titleLabel => 'Title';

  @override
  String get titleHint => 'e.g. Canon camera with lens';

  @override
  String get titleLength => 'Use 5 to 60 characters';

  @override
  String get categoryRequired => 'Choose a category';

  @override
  String get priceLabel => 'Price';

  @override
  String get currency => 'EGP';

  @override
  String get priceRequired => 'Enter a price above 0';

  @override
  String get tradeForLabel => 'Looking to trade for';

  @override
  String get tradeForHint => 'e.g. LEGO Creator or Architecture';

  @override
  String get tradeForRequired => 'Say what you want in return';

  @override
  String get freeInfo => 'People can request this item for free';

  @override
  String get conditionNew => 'New';

  @override
  String get conditionRequired => 'Choose the condition';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get descriptionHint => 'Anything people should know (optional)';

  @override
  String get publishListing => 'Publish listing';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get listingLive => 'Your listing is live!';

  @override
  String get discardChanges => 'Discard changes?';

  @override
  String get discardWarning => 'What you changed will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get whoGotIt => 'Who got it?';

  @override
  String get outsideHobiverse => 'Someone outside Hobiverse';

  @override
  String get noOneAsked => 'No one has messaged you about this item yet.';

  @override
  String rateName(String name) {
    return 'Rate $name';
  }

  @override
  String get leaveReview => 'Leave a review';

  @override
  String get reviewComment => 'Comment (optional)';

  @override
  String get submitReview => 'Submit review';

  @override
  String get reviewSent => 'Review sent. Thank you!';

  @override
  String starCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get memberFallback => 'Hobiverse member';

  @override
  String get myPurchases => 'My purchases';

  @override
  String get noPurchases => 'Nothing bought yet';

  @override
  String get requestToBuy => 'Request to buy';

  @override
  String get requestSent => 'Request sent';

  @override
  String get requestDelivered => 'Your request was sent to the owner.';

  @override
  String get sendRequest => 'Send request';

  @override
  String get offerTypeBuy => 'Buy';

  @override
  String get acceptRequestQuestion => 'Accept this request?';

  @override
  String get acceptRequestWarning =>
      'The item will be reserved for this person. Other pending requests on it will be declined.';

  @override
  String get reservedForYou => 'Reserved for you, not handed over yet';

  @override
  String get onboardingTitle => 'What do you love?';

  @override
  String get onboardingSubtitle =>
      'Pick a few hobbies and we\'ll fill your feed with things you\'ll like.';

  @override
  String onboardingSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hobbies picked',
      one: '1 hobby picked',
      zero: 'Nothing picked yet',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSaved => 'Your hobbies are saved.';

  @override
  String get noHobbies => 'No hobbies to show yet.';

  @override
  String get discoverTitle => 'Discover a hobby';

  @override
  String get discoverSubtitle =>
      'Beginner guides with first steps and real costs.';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String costRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get noGuides => 'No guides at this level yet.';

  @override
  String get noGuideYet => 'There is no guide for this hobby yet.';

  @override
  String get guideFirstSteps => 'First steps';

  @override
  String get guideWhatYouNeed => 'What you need';

  @override
  String get guideLevel => 'Level';

  @override
  String get guideCost => 'Starting cost';

  @override
  String get guideItems => 'Items';

  @override
  String get essential => 'Essential';

  @override
  String get niceToHave => 'Nice to have';

  @override
  String aboutPrice(String price) {
    return 'about $price';
  }

  @override
  String get buildStarterKit => 'Build a starter kit';

  @override
  String get visitCommunity => 'Visit the community';

  @override
  String get starterKitTitle => 'Starter kit';

  @override
  String get starterKitIntro =>
      'Pick a hobby and a budget. We\'ll build a kit from real items on the marketplace.';

  @override
  String get kitHobby => 'Hobby';

  @override
  String get kitHobbyRequired => 'Pick a hobby';

  @override
  String get kitBudget => 'Budget (EGP)';

  @override
  String get kitBudgetInvalid => 'Enter a budget above 0';

  @override
  String get kitBuild => 'Build my kit';

  @override
  String kitTotal(String total, String budget) {
    return '$total of $budget';
  }

  @override
  String kitLeft(String amount) {
    return '$amount left';
  }

  @override
  String get kitFound => 'Found on the marketplace';

  @override
  String get kitStillNeeded => 'Still needed';

  @override
  String get kitNotListed => 'Not on the marketplace within your budget yet';

  @override
  String get kitNothingFits =>
      'Nothing on the marketplace fits this budget yet. Try a higher budget.';

  @override
  String get kitNoItems => 'This hobby has no starter list yet.';

  @override
  String get kitStartHint => 'Your kit will appear here.';

  @override
  String get feedEditHobbies => 'Edit my hobbies';

  @override
  String get feedPickTitle => 'Tell us what you love';

  @override
  String get feedPickBody =>
      'Pick your hobbies to get items, communities and events made for you.';

  @override
  String get feedPickButton => 'Pick hobbies';

  @override
  String get feedDiscoverBody => 'Guides for beginners';

  @override
  String get feedKitBody => 'Start on a budget';

  @override
  String get feedForYou => 'For you';

  @override
  String get feedNoListings => 'No items for your hobbies yet.';

  @override
  String get feedCommunities => 'Your communities';

  @override
  String get feedUpcomingEvents => 'Upcoming events';

  @override
  String get feedNoEvents => 'No upcoming events yet.';

  @override
  String get feedFromCommunity => 'From the community';

  @override
  String get feedNoPosts => 'No posts yet.';

  @override
  String get eventWorkshop => 'Workshop';

  @override
  String get eventMeetup => 'Meetup';

  @override
  String eventSpotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots left',
      one: '1 spot left',
      zero: 'Full',
    );
    return '$_temp0';
  }

  @override
  String get logIn => 'Log in';

  @override
  String get signUp => 'Create account';

  @override
  String get logOut => 'Log out';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get joinHobiverse => 'Join Hobiverse';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get fullName => 'Full name';

  @override
  String get username => 'Username';

  @override
  String get noAccountYet => 'New here? Create an account';

  @override
  String get haveAccount => 'Already have an account? Log in';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'Use at least 6 characters';

  @override
  String get passwordsDontMatch => 'The passwords don\'t match';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get usernameRule => '3–20 letters, numbers or _';

  @override
  String get confirmEmailSent =>
      'We sent you a link. Open it on this device to confirm your email. Nothing there? Look in the spam folder too.';

  @override
  String get confirmEmailTitle => 'Check your email';

  @override
  String get confirmEmailHelp =>
      'Enter the email you signed up with and we\'ll send a new link. If you already confirmed it, just log in.';

  @override
  String get sendNewLink => 'Send a new link';

  @override
  String sendAgainIn(int seconds) {
    return 'Send again in $seconds s';
  }

  @override
  String get newLinkSent =>
      'If this account still needs confirming, a new link is on its way.';

  @override
  String get backToLogIn => 'Back to log in';

  @override
  String get linkExpired =>
      'This confirmation link has expired or was already used. If you confirmed your email before, just log in.';

  @override
  String get emailConfirmedLogIn =>
      'Your email is confirmed. Log in to continue.';

  @override
  String get emailConfirmedWelcome =>
      'Your email is confirmed. Welcome to Hobiverse!';

  @override
  String get sessionExpired =>
      'Your session has ended. Log in again to continue.';

  @override
  String get logOutQuestion => 'Log out of Hobiverse?';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get bio => 'About you';

  @override
  String get bioTooLong => 'Keep it under 160 characters';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileNotFound => 'We couldn\'t find your profile.';

  @override
  String get notSet => 'Not set';

  @override
  String get statListings => 'Listings';

  @override
  String get statRating => 'Rating';

  @override
  String statReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews yet',
    );
    return '$_temp0';
  }

  @override
  String get memberSince => 'Member since';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationOff => 'Turn on location on your phone, then try again.';

  @override
  String get locationDenied =>
      'Allow Hobiverse to use your location in your phone settings.';

  @override
  String locationFound(String place) {
    return 'Found you in $place';
  }

  @override
  String get messagesTitle => 'Messages';

  @override
  String get noChatsYet =>
      'No chats yet. Tap Message on a listing to start one.';

  @override
  String get sayHello => 'No messages yet. Say hello!';

  @override
  String get typeMessage => 'Write a message…';

  @override
  String get sendMessage => 'Send';

  @override
  String aboutListing(String title) {
    return 'About: $title';
  }

  @override
  String get hobiverseUser => 'Hobiverse user';

  @override
  String get noMessagesInChat => 'New chat';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get notificationDeleted => 'Notification deleted';

  @override
  String notifMessage(String name) {
    return '$name sent you a message';
  }

  @override
  String notifOffer(String name) {
    return 'Offer update from $name';
  }

  @override
  String notifComment(String name) {
    return '$name left you a comment';
  }

  @override
  String notifLike(String name) {
    return '$name liked your post';
  }

  @override
  String notifFollow(String name) {
    return '$name started following you';
  }

  @override
  String notifRsvp(String name) {
    return '$name is going to your event';
  }

  @override
  String notifReview(String name) {
    return '$name left you a review';
  }

  @override
  String get communitiesTitle => 'Communities';

  @override
  String get communitySearchHint => 'Search communities…';

  @override
  String get communityFilterAll => 'All';

  @override
  String get communityFilterJoined => 'Joined';

  @override
  String get communityJoin => 'Join';

  @override
  String get communityJoined => 'Joined';

  @override
  String get communityLeave => 'Leave';

  @override
  String communityMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
      zero: 'No members',
    );
    return '$_temp0';
  }

  @override
  String communityPostCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
      zero: 'No posts',
    );
    return '$_temp0';
  }

  @override
  String get communityTabPosts => 'Posts';

  @override
  String get communityTabQuestions => 'Questions';

  @override
  String get communityTabMembers => 'Members';

  @override
  String get communityNoResults => 'No communities match your search.';

  @override
  String get communityNoJoined => 'You haven\'t joined a community yet.';

  @override
  String get communityNoPosts => 'No posts yet. Be the first to share!';

  @override
  String get communityNoQuestions => 'No questions yet. Ask the community!';

  @override
  String get communityNoMembers => 'No members yet.';

  @override
  String get communityNotFound => 'This community doesn\'t exist anymore.';

  @override
  String communityJoinedMessage(String name) {
    return 'You joined $name.';
  }

  @override
  String communityLeftMessage(String name) {
    return 'You left $name.';
  }

  @override
  String get communitySignInNeeded => 'Sign in to do this.';

  @override
  String get communityTypeDiscussion => 'Discussion';

  @override
  String get communityTypeQuestion => 'Question';

  @override
  String get communityTypeShowcase => 'Showcase';

  @override
  String communityLikeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
    );
    return '$_temp0';
  }

  @override
  String communityCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get communityNewPost => 'New post';

  @override
  String get communityEditPost => 'Edit post';

  @override
  String get communityPostType => 'Post type';

  @override
  String get communityTypeHelp =>
      'Recommendations go under Discussion. Share finished projects as a Showcase.';

  @override
  String get communityPostTitle => 'Title (optional)';

  @override
  String get communityPostBody => 'What do you want to share?';

  @override
  String get communityTextRequired => 'Write something first.';

  @override
  String communityTextTooLong(int max) {
    return 'Too long: $max characters at most.';
  }

  @override
  String communityPhotoLimit(int count) {
    return 'You can add up to $count photos.';
  }

  @override
  String get communityPhotosLocked => 'Photos can\'t be changed after posting.';

  @override
  String get communityPublish => 'Post';

  @override
  String get communityPosted => 'Your post is live.';

  @override
  String get communityPostUpdated => 'Post updated.';

  @override
  String get communityPostDeleted => 'Post deleted.';

  @override
  String get communityDeletePostQuestion => 'Delete this post?';

  @override
  String get communityDeletePostWarning =>
      'Its comments and likes will be deleted too. This can\'t be undone.';

  @override
  String get communityPostNotFound => 'This post was deleted.';

  @override
  String get communityLike => 'Like';

  @override
  String get communityUnlike => 'Unlike';

  @override
  String get communityMoreActions => 'More actions';

  @override
  String get communityCommentsTitle => 'Comments';

  @override
  String get communityAnswersTitle => 'Answers';

  @override
  String get communityNoComments => 'No comments yet. Start the conversation!';

  @override
  String get communityNoAnswers => 'No answers yet. Help out!';

  @override
  String get communityWriteComment => 'Write a comment…';

  @override
  String get communityWriteAnswer => 'Write an answer…';

  @override
  String get communityReply => 'Reply';

  @override
  String communityReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get communityCancelReply => 'Cancel reply';

  @override
  String get communitySend => 'Send';

  @override
  String get communityEditComment => 'Edit comment';

  @override
  String get communityDeleteCommentQuestion => 'Delete this comment?';

  @override
  String get communityDeleteCommentWarning =>
      'Its replies will be deleted too. This can\'t be undone.';

  @override
  String get communityCommentDeleted => 'Comment deleted.';

  @override
  String get communityBestAnswer => 'Best answer';

  @override
  String get communityMarkBest => 'Mark as best answer';

  @override
  String get communityUnmarkBest => 'Remove best answer';

  @override
  String get communityNotAllowed => 'You can\'t do that.';

  @override
  String get communityInvalidReply =>
      'You can only reply to a top-level comment.';

  @override
  String get communityFollowing => 'Following';

  @override
  String get communityUnfollow => 'Unfollow';

  @override
  String get communityFollowers => 'Followers';

  @override
  String communityFollowerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count followers',
      one: '1 follower',
    );
    return '$_temp0';
  }

  @override
  String communityFollowingCount(int count) {
    return '$count following';
  }

  @override
  String get communityNoFollowers => 'No followers yet.';

  @override
  String get communityNoFollowing => 'Not following anyone yet.';

  @override
  String communityNowFollowing(String name) {
    return 'You\'re following $name.';
  }

  @override
  String communityUnfollowed(String name) {
    return 'You unfollowed $name.';
  }

  @override
  String communityNoMemberPosts(String name) {
    return '$name hasn\'t posted yet.';
  }

  @override
  String get communityMyPage => 'My community page';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsAll => 'All';

  @override
  String get eventsWorkshops => 'Workshops';

  @override
  String get eventsMeetups => 'Meetups';

  @override
  String get eventTypeWorkshop => 'Workshop';

  @override
  String get eventTypeMeetup => 'Meetup';

  @override
  String get eventsHobby => 'Hobby';

  @override
  String get eventsAnyHobby => 'Any hobby';

  @override
  String get eventsAllEgypt => 'All Egypt';

  @override
  String get eventsNone => 'No upcoming events match your filters.';

  @override
  String get eventsCreate => 'Create event';

  @override
  String eventGoingCount(int count) {
    return '$count going';
  }

  @override
  String get eventFull => 'Full';

  @override
  String get eventYouAreGoing => 'You\'re going';

  @override
  String get eventRsvp => 'I\'m going';

  @override
  String get eventCancelRsvp => 'Cancel my RSVP';

  @override
  String get eventRsvpDone => 'See you there!';

  @override
  String get eventRsvpCancelled => 'Your RSVP was cancelled.';

  @override
  String get eventFullError => 'Sorry, this event is full.';

  @override
  String eventOrganizedBy(String name) {
    return 'Organized by $name';
  }

  @override
  String get eventWhen => 'When';

  @override
  String get eventWhere => 'Where';

  @override
  String get eventPrice => 'Price';

  @override
  String get eventPlaces => 'Places';

  @override
  String get eventNoLimit => 'No limit';

  @override
  String eventCapacityLine(int going, int capacity) {
    return '$going of $capacity places taken';
  }

  @override
  String get eventAbout => 'About';

  @override
  String get eventAttendees => 'Who\'s going';

  @override
  String get eventNoAttendees => 'Nobody is going yet. Be the first!';

  @override
  String get eventNotFound => 'This event was cancelled.';

  @override
  String get eventDeleteAction => 'Cancel event';

  @override
  String get eventDeleteQuestion => 'Cancel this event?';

  @override
  String get eventDeleteWarning =>
      'It will be deleted for everyone who is going. This can\'t be undone.';

  @override
  String get eventDeleted => 'Event cancelled.';

  @override
  String eventTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get eventFormType => 'Type';

  @override
  String get eventFormTitle => 'Title';

  @override
  String get eventFormDescription => 'Description (optional)';

  @override
  String get eventFormVenue => 'Venue address';

  @override
  String get eventFormDate => 'Date';

  @override
  String get eventFormStart => 'Starts at';

  @override
  String get eventFormEnd => 'Ends at (optional)';

  @override
  String get eventFormCapacity => 'Places (optional)';

  @override
  String get eventFormCapacityHelp => 'Leave empty for no limit.';

  @override
  String get eventFormPrice => 'Price (EGP)';

  @override
  String get eventFormPriceHelp => '0 means free.';

  @override
  String get eventFormPhoto => 'Photo (optional)';

  @override
  String get eventFormGroupHelp =>
      'Local hobby groups are meetups. Mention how often you meet in the description.';

  @override
  String get eventRequired => 'Required';

  @override
  String get eventPickOne => 'Choose one';

  @override
  String get eventWholeNumber => 'Enter a whole number above 0';

  @override
  String get eventEndBeforeStart => 'The end must be after the start.';

  @override
  String get eventStartInPast => 'Pick a time in the future.';

  @override
  String get eventPublish => 'Publish event';

  @override
  String get eventCreated => 'Your event is published.';

  @override
  String get eventInvalid => 'Some details are not valid. Check the form.';

  @override
  String get communityReport => 'Report';

  @override
  String get communityReportPost => 'Report this post';

  @override
  String get communityReportComment => 'Report this comment';

  @override
  String get communityReportEvent => 'Report this event';

  @override
  String get communityReportMember => 'Report this member';

  @override
  String get communityReportHelp =>
      'Moderators will review it. The person won\'t know who reported them.';

  @override
  String get communityReportReason => 'Reason';

  @override
  String get communityReportSpam => 'Spam';

  @override
  String get communityReportScam => 'Scam or fraud';

  @override
  String get communityReportInappropriate => 'Inappropriate content';

  @override
  String get communityReportHarassment => 'Harassment or bullying';

  @override
  String get communityReportOther => 'Something else';

  @override
  String get communityReportDetails => 'Details (optional)';

  @override
  String get communityReportSend => 'Send report';

  @override
  String get communityReportSent =>
      'Thanks. Your report was sent to the moderators.';

  @override
  String get communityReportAlreadySent => 'You already reported this.';

  @override
  String get otherLanguage => 'العربية';

  @override
  String get language => 'Language';

  @override
  String get errorWrongLogin => 'Wrong email or password.';

  @override
  String get errorEmailUsed => 'This email already has an account.';

  @override
  String get errorEmailNotConfirmed =>
      'Confirm your email first. Check your inbox.';

  @override
  String get errorTooManyEmails =>
      'Too many tries. Wait a while and try again.';

  @override
  String get errorEmailRefused => 'We can\'t send emails to this address.';

  @override
  String get errorNoConnection =>
      'No connection. Check your internet and try again.';

  @override
  String get errorUsernameTaken => 'This username is taken.';

  @override
  String get errorSignInFirst => 'Please sign in first.';

  @override
  String get errorOfferPending =>
      'You already have a pending offer on this listing.';

  @override
  String get errorListingUnavailable => 'This item is no longer available.';

  @override
  String get errorDealClosed => 'This deal is closed and cannot be changed.';

  @override
  String get errorAlreadyReviewed => 'You already reviewed this deal.';

  @override
  String get errorReviewAfterDeal => 'You can review after the deal is done.';

  @override
  String get errorNotAllowed => 'You are not allowed to do this.';

  @override
  String get myEvents => 'My events';

  @override
  String get myEventsNone => 'You\'re not going to any events yet.';

  @override
  String get message => 'Message';

  @override
  String get memberListings => 'Items for sale or swap';

  @override
  String get navHome => 'Feed';

  @override
  String get navMarketplace => 'Marketplace';

  @override
  String get navCommunities => 'Communities';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String feedMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String feedAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String feedEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String feedClubs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count communities',
      one: '1 community',
    );
    return '$_temp0';
  }

  @override
  String feedEventsSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events this week',
      one: '1 event this week',
      zero: 'no events this week',
    );
    return '$_temp0';
  }

  @override
  String feedAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers',
      one: '1 answer',
      zero: 'Be the first to answer',
    );
    return '$_temp0';
  }

  @override
  String get feedTryNew => 'Try something new';

  @override
  String get feedNextUp => 'Next up';

  @override
  String get eventPreviewTitle => 'Your event';

  @override
  String get eventPreviewVenue => 'Somewhere nice';

  @override
  String get dealDone => 'Deal done';

  @override
  String get showMore => 'Show more';

  @override
  String get loadingMore => 'Loading…';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get sendPhoto => 'Send a photo';

  @override
  String get eventEdit => 'Edit event';

  @override
  String get eventSaved => 'Your changes are saved.';

  @override
  String eventCapacityTooLow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are already going',
      one: '1 person is already going',
    );
    return '$_temp0';
  }

  @override
  String get draftSave => 'Save draft';

  @override
  String get draftSaved => 'Draft saved on this device.';

  @override
  String get draftFailed => 'The draft could not be saved.';

  @override
  String get draftKeepTitle => 'Save as a draft?';

  @override
  String get draftKeepText => 'You can go on with it later from your profile.';

  @override
  String get draftsTitle => 'My drafts';

  @override
  String get draftsEmpty =>
      'No drafts yet. Unfinished posts, events and listings appear here.';

  @override
  String get draftUntitled => 'No title yet';

  @override
  String get draftPost => 'Post';

  @override
  String get draftEvent => 'Event';

  @override
  String get draftListing => 'Listing';

  @override
  String get draftDeleteQuestion => 'Delete this draft?';

  @override
  String get checklistsTitle => 'My checklists';

  @override
  String get checklistsEmpty =>
      'No checklists yet. Make one, or save a starter kit as a checklist.';

  @override
  String get checklistNew => 'New checklist';

  @override
  String get checklistRename => 'Rename';

  @override
  String get checklistDelete => 'Delete checklist';

  @override
  String get checklistTitle => 'Title';

  @override
  String get checklistRequired => 'This can\'t be empty';

  @override
  String get checklistSave => 'Save';

  @override
  String get checklistDeleteQuestion =>
      'Delete this checklist and everything on it?';

  @override
  String get checklistEmpty =>
      'Nothing on this list yet. Add the materials and tools you need.';

  @override
  String get checklistGone => 'This checklist was deleted.';

  @override
  String get checklistAddItem => 'Add item';

  @override
  String get checklistEditItem => 'Edit item';

  @override
  String get checklistItemName => 'Material or tool';

  @override
  String get checklistItemPrice => 'Estimated price (EGP, optional)';

  @override
  String get checklistDeleteItem => 'Delete this item?';

  @override
  String get checklistOpenListing => 'Open in the marketplace';

  @override
  String checklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String checklistCostLeft(String amount) {
    return 'Still to buy: about $amount (estimate)';
  }

  @override
  String get kitSaveChecklist => 'Save as a checklist';

  @override
  String kitChecklistTitle(String hobby) {
    return '$hobby starter kit';
  }

  @override
  String get mapCredit => '© OpenStreetMap contributors';

  @override
  String get locationNotFound =>
      'We couldn\'t find your location. Choose a governorate instead.';

  @override
  String get eventPinAdd => 'Pin the place on the map (optional)';

  @override
  String get eventPinSet => 'Pinned on the map';

  @override
  String get eventPinHelp =>
      'Everyone can see it. Choose a public place, not your home.';

  @override
  String get eventPinRemove => 'Remove the pin';

  @override
  String get pickPlaceTitle => 'Where is it?';

  @override
  String get pickPlaceHint => 'Tap the map to place the pin.';

  @override
  String get pickPlaceDone => 'Use this place';

  @override
  String get eventsMap => 'Events near you';

  @override
  String get eventOpenMap => 'See it on the map';

  @override
  String get mapAround => 'Around';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapAnyDistance => 'Any distance';

  @override
  String get mapNoEvents => 'No events with a pin here. Try a longer distance.';

  @override
  String mapKmAway(String distance) {
    return '$distance km away';
  }

  @override
  String mapWithin(String distance) {
    return 'Within $distance km';
  }

  @override
  String mapWithoutPin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events have no pin yet',
      one: '1 event has no pin yet',
    );
    return '$_temp0';
  }

  @override
  String get aiLimit =>
      'You\'ve reached today\'s limit for AI requests. Try again tomorrow.';

  @override
  String get aiRefused => 'The AI couldn\'t help with this text.';

  @override
  String get aiNotFound => 'This was deleted, or isn\'t available any more.';

  @override
  String get aiUnavailable =>
      'The AI isn\'t available right now. Try again later.';

  @override
  String get aiNotice =>
      'Your answers are sent to an AI service. Leave out private details.';

  @override
  String get aiMadeBy => 'Suggested by AI, so it can be wrong.';

  @override
  String get seeTranslation => 'See translation';

  @override
  String get seeOriginal => 'See original';

  @override
  String get translating => 'Translating…';

  @override
  String get skillLevel => 'Your experience';

  @override
  String get skillBeginner => 'Beginner';

  @override
  String get skillSome => 'Some';

  @override
  String get skillExperienced => 'Experienced';

  @override
  String get aiPreferences => 'Anything else? (optional)';

  @override
  String get aiPreferencesLong => 'Keep it under 300 characters';

  @override
  String get finderTitle => 'Find a hobby for me';

  @override
  String get finderBody => 'Answer five questions and get three ideas.';

  @override
  String get finderInterests => 'What do you enjoy?';

  @override
  String get finderInterestsRequired => 'Pick at least one';

  @override
  String get finderHands => 'Making things by hand';

  @override
  String get finderOutdoors => 'Being outdoors';

  @override
  String get finderCalm => 'Slowing down';

  @override
  String get finderPeople => 'Meeting people';

  @override
  String get finderActive => 'Being active';

  @override
  String get finderTech => 'Technology';

  @override
  String get finderMusic => 'Music';

  @override
  String get finderArt => 'Art and design';

  @override
  String get finderFood => 'Food';

  @override
  String get finderPuzzles => 'Solving problems';

  @override
  String get finderHours => 'Free time a week';

  @override
  String get finderFind => 'Find my hobbies';

  @override
  String get finderResults => 'Hobbies for you';

  @override
  String get finderFirstStep => 'Try this first';

  @override
  String get finderOpenGuide => 'Beginner guide';

  @override
  String get finderNextEvents => 'Coming up';

  @override
  String get finderNoEvents => 'No events for this hobby yet.';

  @override
  String get finderForSale => 'On the marketplace';

  @override
  String get finderNoListings => 'Nothing listed for this hobby yet.';

  @override
  String get plannerTitle => 'Kit planner';

  @override
  String get plannerBody =>
      'Get a kit planned for your level, budget and taste.';

  @override
  String get plannerPlan => 'Plan my kit';

  @override
  String plannerEssentialCost(String amount) {
    return 'Essentials cost about $amount if you buy them all new';
  }

  @override
  String get plannerEstimates =>
      'Prices with “about” are AI estimates. Prices on marketplace items are the sellers\' own.';

  @override
  String get plannerNotListed => 'Not matched to a listing yet';

  @override
  String finderHoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get notificationOpen => 'Open';

  @override
  String notifEventReminder(String name) {
    return '$name\'s event is less than a day away';
  }

  @override
  String get notifSettingsTitle => 'Notification settings';

  @override
  String get notifSettingsIntro =>
      'Choose what your phone tells you about. The list in the app always shows everything.';

  @override
  String get notifSettingsMessages => 'Messages';

  @override
  String get notifSettingsOffers => 'Offers and reviews';

  @override
  String get notifSettingsCommunity => 'Comments, likes and followers';

  @override
  String get notifSettingsEvents => 'Events and reminders';

  @override
  String get notifSettingsOnlyPhone =>
      'These are used by the Hobiverse app on Android phones.';

  @override
  String get notifSettingsBlocked =>
      'Notifications are off for Hobiverse on this phone. Turn them on in your phone\'s settings, under Apps.';
}
