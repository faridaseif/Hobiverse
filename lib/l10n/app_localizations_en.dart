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
  String get starterKitsSoon => 'Starter kits are coming soon.';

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
  String get followSoon => 'Following is coming soon.';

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
  String get chatSoon => 'Chat coming soon';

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
  String get testAs => 'Test as';

  @override
  String nowTestingAs(String name) {
    return 'Now testing as $name';
  }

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
  String eventSpotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots left',
      one: '1 spot left',
    );
    return '$_temp0';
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
}
