// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'هوبيفيرس';

  @override
  String get tagline => 'لاقي هوايتك. لاقي ناسك. لاقي حاجتك.';

  @override
  String get somethingWentWrong => 'حصلت مشكلة.';

  @override
  String get tryAgain => 'حاول تاني';

  @override
  String get saveItem => 'احفظ';

  @override
  String get removeSaved => 'شيل من المحفوظات';

  @override
  String get priceFree => 'ببلاش';

  @override
  String get priceSwap => 'تبديل';

  @override
  String priceEgp(String price) {
    return '$price ج.م';
  }

  @override
  String get marketplace => 'السوق';

  @override
  String get searchListings => 'دوّر على حاجة أو هواية…';

  @override
  String get clearSearch => 'امسح البحث';

  @override
  String get filters => 'الفلاتر';

  @override
  String get allHobbies => 'الكل';

  @override
  String get maxPrice => 'أعلى سعر (ج.م)';

  @override
  String get invalidPrice => 'اكتب رقم من صفر أو أكتر';

  @override
  String get listingType => 'النوع';

  @override
  String get typeSell => 'للبيع';

  @override
  String get governorate => 'المحافظة';

  @override
  String get anyOption => 'الكل';

  @override
  String get applyFilters => 'اعرض النتايج';

  @override
  String get clearFilters => 'امسح الفلاتر';

  @override
  String get noListings => 'مفيش حاجة مطابقة لبحثك.';

  @override
  String get sellShort => 'بيع';

  @override
  String get heroTitle => 'اكتشف هوايتك الجاية!';

  @override
  String heroSubtitle(String price) {
    return 'أطقم البداية من $price';
  }

  @override
  String get explore => 'استكشف ←';

  @override
  String get categories => 'الأقسام';

  @override
  String get seeAll => 'شوف الكل ←';

  @override
  String get moreCategories => 'المزيد';

  @override
  String nearbyIn(String place) {
    return 'قريب منك في $place 📍';
  }

  @override
  String get nothingNearby => 'لسه مفيش حاجة قريبة.';

  @override
  String get freshListings => 'أحدث الإعلانات';

  @override
  String get showAsList => 'اعرض كقائمة';

  @override
  String get showAsGrid => 'اعرض كشبكة';

  @override
  String get listItem => 'اعرض حاجة';

  @override
  String get sellerFallback => 'البائع';

  @override
  String get createListingTitle => 'اعرض حاجة';

  @override
  String get back => 'رجوع';

  @override
  String get share => 'مشاركة';

  @override
  String get copiedToShare => 'اتنسخ. الزقه عشان تشاركه.';

  @override
  String get statusReserved => 'محجوز';

  @override
  String get conditionBrandNew => 'جديد';

  @override
  String get conditionLikeNew => 'كأنه جديد';

  @override
  String get conditionGood => 'كويس';

  @override
  String get conditionFair => 'مقبول';

  @override
  String postedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'اتنشر من $days يوم',
      few: 'اتنشر من $days أيام',
      two: 'اتنشر من يومين',
      one: 'اتنشر امبارح',
      zero: 'اتنشر النهارده',
    );
    return '$_temp0';
  }

  @override
  String get noReviews => 'لسه مفيش تقييمات';

  @override
  String ratingSummary(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rating ($count تقييم)',
      few: '$rating ($count تقييمات)',
      two: '$rating (تقييمين)',
      one: '$rating (تقييم واحد)',
    );
    return '$_temp0';
  }

  @override
  String reviewsOf(String name) {
    return 'تقييمات $name';
  }

  @override
  String get follow => 'متابعة';

  @override
  String get orTradeFor => 'عايز يبدّل بـ:';

  @override
  String get itemDetails => 'تفاصيل الحاجة';

  @override
  String get category => 'القسم';

  @override
  String get condition => 'الحالة';

  @override
  String get location => 'المكان';

  @override
  String get moreLikeThis => 'حاجات شبه دي';

  @override
  String get messageSeller => 'ابعت رسالة';

  @override
  String get offerSwap => 'اعرض تبديل';

  @override
  String get requestItem => 'اطلب الحاجة';

  @override
  String get edit => 'تعديل';

  @override
  String get markAsSold => 'علّم إنه اتباع';

  @override
  String get markedAsSold => 'اتعلّم إنه اتباع.';

  @override
  String get deleteListing => 'امسح الإعلان';

  @override
  String get deleteListingQuestion => 'تمسح الإعلان ده؟';

  @override
  String get deleteListingWarning => 'مش هتقدر ترجّعه.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'امسح';

  @override
  String get listingDeleted => 'الإعلان اتمسح.';

  @override
  String get listingGone => 'الحاجة دي مبقتش متاحة.';

  @override
  String get chooseItemToOffer => 'اختار حاجة من حاجاتك';

  @override
  String get chooseItemFirst => 'اختار حاجة تعرضها الأول.';

  @override
  String get noItemsToOffer => 'معندكش حاجات متاحة. اكتب رسالة بدل كده.';

  @override
  String get offerMessage => 'رسالة (اختياري)';

  @override
  String get sendOffer => 'ابعت العرض';

  @override
  String get offerSent => 'عرض التبديل اتبعت!';

  @override
  String get tradeOnly => 'تبديل بس';

  @override
  String get markAsSwapped => 'علّم إنه اتبدل';

  @override
  String get markAsGiven => 'علّم إنه اتوهب';

  @override
  String get markedAsSwapped => 'اتعلّم إنه اتبدل.';

  @override
  String get markedAsGiven => 'اتعلّم إنه اتوهب.';

  @override
  String get completed => 'خلصت';

  @override
  String get you => 'أنت';

  @override
  String get yourListing => 'إعلانك';

  @override
  String get yourReviews => 'تقييماتك';

  @override
  String get darkMode => 'الوضع الغامق';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get myListings => 'إعلاناتي';

  @override
  String get savedTitle => 'المحفوظات';

  @override
  String get myOffers => 'عروضي';

  @override
  String get statusActive => 'متاحة';

  @override
  String get noListingsOfMine => 'لسه ما أعلنتش عن أي حاجة';

  @override
  String get nothingInTab => 'مفيش حاجة هنا لسه.';

  @override
  String get noSavedListings => 'مفيش حاجات محفوظة لسه.';

  @override
  String get removedFromSaved => 'اتشالت من المحفوظات.';

  @override
  String get undo => 'تراجع';

  @override
  String get received => 'وصلتلك';

  @override
  String get sent => 'بعتها';

  @override
  String get noOffersReceived => 'لسه موصلكش أي عروض.';

  @override
  String get noOffersSent => 'لسه ما بعتش أي عروض.';

  @override
  String get theirItem => 'حاجتهم';

  @override
  String get yourItem => 'حاجتك';

  @override
  String get noItemOffered => 'مفيش حاجة معروضة';

  @override
  String get statusPending => 'مستني الرد';

  @override
  String get statusAccepted => 'مقبول';

  @override
  String get statusDeclined => 'مرفوض';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get accept => 'اقبل';

  @override
  String get decline => 'ارفض';

  @override
  String get cancelOffer => 'الغي العرض';

  @override
  String get acceptSwapQuestion => 'تقبل التبديل ده؟';

  @override
  String get acceptSwapWarning =>
      'الحاجتين هيتحجزوا، وباقي العروض المستنية عليهم هتترفض.';

  @override
  String get editListing => 'تعديل الإعلان';

  @override
  String get photos => 'الصور';

  @override
  String get addPhotos => 'ضيف صور';

  @override
  String get camera => 'الكاميرا';

  @override
  String get gallery => 'المعرض';

  @override
  String get coverPhoto => 'الغلاف';

  @override
  String get removePhoto => 'شيل الصورة';

  @override
  String get photoRequired => 'ضيف صورة واحدة على الأقل';

  @override
  String get photoFailed => 'معرفناش نضيف الصورة.';

  @override
  String get titleLabel => 'العنوان';

  @override
  String get titleHint => 'مثلاً: كاميرا كانون بالعدسة';

  @override
  String get titleLength => 'اكتب من 5 لـ 60 حرف';

  @override
  String get categoryRequired => 'اختار القسم';

  @override
  String get priceLabel => 'السعر';

  @override
  String get currency => 'ج.م';

  @override
  String get priceRequired => 'اكتب سعر أكبر من صفر';

  @override
  String get tradeForLabel => 'عايز تبدّل بإيه';

  @override
  String get tradeForHint => 'مثلاً: ليجو Creator أو Architecture';

  @override
  String get tradeForRequired => 'اكتب عايز تبدّل بإيه';

  @override
  String get freeInfo => 'الناس تقدر تطلب الحاجة دي ببلاش';

  @override
  String get conditionNew => 'جديد';

  @override
  String get conditionRequired => 'اختار الحالة';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get descriptionHint => 'أي حاجة الناس لازم تعرفها (اختياري)';

  @override
  String get publishListing => 'انشر الإعلان';

  @override
  String get saveChanges => 'احفظ التعديلات';

  @override
  String get listingLive => 'إعلانك اتنشر!';

  @override
  String get discardChanges => 'تتجاهل التعديلات؟';

  @override
  String get discardWarning => 'اللي غيّرته هيضيع.';

  @override
  String get discard => 'تجاهل';

  @override
  String get whoGotIt => 'مين اللي أخدها؟';

  @override
  String get outsideHobiverse => 'حد من برّه هوبيفيرس';

  @override
  String get noOneAsked => 'لسه محدش بعتلك عن الحاجة دي.';

  @override
  String rateName(String name) {
    return 'قيّم $name';
  }

  @override
  String get leaveReview => 'اكتب تقييم';

  @override
  String get reviewComment => 'تعليق (اختياري)';

  @override
  String get submitReview => 'ابعت التقييم';

  @override
  String get reviewSent => 'التقييم اتبعت. شكراً!';

  @override
  String starCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      few: '$count نجوم',
      two: 'نجمتين',
      one: 'نجمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get memberFallback => 'عضو في هوبيفيرس';

  @override
  String get myPurchases => 'مشترياتي';

  @override
  String get noPurchases => 'لسه ما اشتريتش حاجة';

  @override
  String get requestToBuy => 'اطلب تشتري';

  @override
  String get requestSent => 'الطلب اتبعت';

  @override
  String get requestDelivered => 'طلبك اتبعت لصاحب الحاجة.';

  @override
  String get sendRequest => 'ابعت الطلب';

  @override
  String get offerTypeBuy => 'شراء';

  @override
  String get acceptRequestQuestion => 'تقبل الطلب ده؟';

  @override
  String get acceptRequestWarning =>
      'الحاجة هتتحجز للشخص ده، وباقي الطلبات المستنية عليها هتترفض.';

  @override
  String get reservedForYou => 'محجوزة ليك، لسه ما استلمتهاش';

  @override
  String get onboardingTitle => 'إيه اللي بتحبه؟';

  @override
  String get onboardingSubtitle =>
      'اختار كام هواية وهنملا الصفحة الرئيسية بحاجات هتعجبك.';

  @override
  String onboardingSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اخترت $count هواية',
      many: 'اخترت $count هواية',
      few: 'اخترت $count هوايات',
      two: 'اخترت هوايتين',
      one: 'اخترت هواية واحدة',
      zero: 'لسه ما اخترتش',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingSaved => 'تم حفظ هواياتك.';

  @override
  String get noHobbies => 'لا توجد هوايات لعرضها حاليًا.';

  @override
  String get discoverTitle => 'اكتشف هواية';

  @override
  String get discoverSubtitle =>
      'أدلة للمبتدئين فيها أول الخطوات والتكلفة الحقيقية.';

  @override
  String get difficultyEasy => 'سهلة';

  @override
  String get difficultyMedium => 'متوسطة';

  @override
  String get difficultyHard => 'صعبة';

  @override
  String costRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get noGuides => 'لا توجد أدلة في هذا المستوى حاليًا.';

  @override
  String get noGuideYet => 'لا يوجد دليل لهذه الهواية حتى الآن.';

  @override
  String get guideFirstSteps => 'أول الخطوات';

  @override
  String get guideWhatYouNeed => 'هتحتاج إيه';

  @override
  String get guideLevel => 'المستوى';

  @override
  String get guideCost => 'تكلفة البداية';

  @override
  String get guideItems => 'الأدوات';

  @override
  String get essential => 'أساسي';

  @override
  String get niceToHave => 'إضافي';

  @override
  String aboutPrice(String price) {
    return 'حوالي $price';
  }

  @override
  String get buildStarterKit => 'جهّز طقم البداية';

  @override
  String get visitCommunity => 'زور المجتمع';

  @override
  String get starterKitTitle => 'طقم البداية';

  @override
  String get starterKitIntro =>
      'اختار هواية وميزانية، وهنجهزلك طقم من منتجات حقيقية في السوق.';

  @override
  String get kitHobby => 'الهواية';

  @override
  String get kitHobbyRequired => 'اختار هواية';

  @override
  String get kitBudget => 'الميزانية (جنيه)';

  @override
  String get kitBudgetInvalid => 'اكتب ميزانية أكبر من صفر';

  @override
  String get kitBuild => 'جهّز الطقم';

  @override
  String kitTotal(String total, String budget) {
    return '$total من $budget';
  }

  @override
  String kitLeft(String amount) {
    return 'متبقي $amount';
  }

  @override
  String get kitFound => 'موجود في السوق';

  @override
  String get kitStillNeeded => 'لسه محتاجه';

  @override
  String get kitNotListed => 'مش موجود في السوق في حدود ميزانيتك حاليًا';

  @override
  String get kitNothingFits =>
      'مفيش حاجة في السوق مناسبة للميزانية دي حاليًا. جرّب ميزانية أعلى.';

  @override
  String get kitNoItems => 'الهواية دي لسه مالهاش قائمة بداية.';

  @override
  String get kitStartHint => 'الطقم بتاعك هيظهر هنا.';

  @override
  String get feedEditHobbies => 'عدّل هواياتي';

  @override
  String get feedPickTitle => 'قولنا بتحب إيه';

  @override
  String get feedPickBody =>
      'اختار هواياتك عشان تشوف منتجات ومجتمعات وفعاليات مناسبة ليك.';

  @override
  String get feedPickButton => 'اختار هواياتك';

  @override
  String get feedDiscoverBody => 'أدلة للمبتدئين';

  @override
  String get feedKitBody => 'ابدأ بميزانية بسيطة';

  @override
  String get feedForYou => 'مختارة ليك';

  @override
  String get feedNoListings => 'لا توجد منتجات لهواياتك حتى الآن.';

  @override
  String get feedCommunities => 'مجتمعاتك';

  @override
  String get feedUpcomingEvents => 'فعاليات قادمة';

  @override
  String get feedNoEvents => 'لا توجد فعاليات قادمة حاليًا.';

  @override
  String get feedFromCommunity => 'من المجتمع';

  @override
  String get feedNoPosts => 'لا توجد منشورات حتى الآن.';

  @override
  String get eventWorkshop => 'ورشة';

  @override
  String get eventMeetup => 'لقاء';

  @override
  String eventSpotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $count مكان',
      many: 'فاضل $count مكان',
      few: 'فاضل $count أماكن',
      two: 'فاضل مكانين',
      one: 'فاضل مكان واحد',
      zero: 'كامل العدد',
    );
    return '$_temp0';
  }

  @override
  String get logIn => 'سجّل دخول';

  @override
  String get signUp => 'اعمل حساب';

  @override
  String get logOut => 'سجّل خروج';

  @override
  String get welcomeBack => 'أهلاً بيك تاني';

  @override
  String get joinHobiverse => 'انضم لهوبيفيرس';

  @override
  String get email => 'الإيميل';

  @override
  String get password => 'كلمة السر';

  @override
  String get confirmPassword => 'أكّد كلمة السر';

  @override
  String get fullName => 'الاسم بالكامل';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get noAccountYet => 'جديد هنا؟ اعمل حساب';

  @override
  String get haveAccount => 'عندك حساب؟ سجّل دخول';

  @override
  String get enterValidEmail => 'اكتب إيميل صحيح';

  @override
  String get passwordTooShort => 'استخدم 6 حروف على الأقل';

  @override
  String get passwordsDontMatch => 'كلمتين السر مش زي بعض';

  @override
  String get enterYourName => 'اكتب اسمك';

  @override
  String get usernameRule => 'من 3 لـ 20 حرف إنجليزي أو رقم أو _';

  @override
  String get confirmEmailSent =>
      'بعتنالك لينك. افتحه من نفس الجهاز عشان تأكد إيميلك. مش لاقيه؟ بص في الـ Spam كمان.';

  @override
  String get confirmEmailTitle => 'شوف إيميلك';

  @override
  String get confirmEmailHelp =>
      'اكتب الإيميل اللي سجّلت بيه وهنبعتلك لينك جديد. لو أكدته قبل كده، سجّل دخول على طول.';

  @override
  String get sendNewLink => 'ابعت لينك جديد';

  @override
  String sendAgainIn(int seconds) {
    return 'ابعت تاني بعد $seconds ث';
  }

  @override
  String get newLinkSent => 'لو الحساب ده لسه محتاج تأكيد، هيوصلك لينك جديد.';

  @override
  String get backToLogIn => 'ارجع لتسجيل الدخول';

  @override
  String get linkExpired =>
      'لينك التأكيد ده انتهى أو اتستخدم قبل كده. لو أكدت إيميلك قبل كده، سجّل دخول على طول.';

  @override
  String get emailConfirmedLogIn => 'إيميلك اتأكد. سجّل دخول عشان تكمّل.';

  @override
  String get emailConfirmedWelcome => 'إيميلك اتأكد. أهلاً بيك في Hobiverse!';

  @override
  String get sessionExpired => 'جلستك انتهت. سجّل دخول تاني عشان تكمّل.';

  @override
  String get logOutQuestion => 'عايز تسجّل خروج من هوبيفيرس؟';

  @override
  String get showPassword => 'اظهر كلمة السر';

  @override
  String get hidePassword => 'اخفي كلمة السر';

  @override
  String get profileTitle => 'البروفايل';

  @override
  String get editProfile => 'عدّل البروفايل';

  @override
  String get bio => 'عنك';

  @override
  String get bioTooLong => 'خليها أقل من 160 حرف';

  @override
  String get changePhoto => 'غيّر الصورة';

  @override
  String get profileSaved => 'البروفايل اتحفظ';

  @override
  String get profileNotFound => 'مش لاقيين البروفايل بتاعك.';

  @override
  String get notSet => 'مش محدد';

  @override
  String get statListings => 'الإعلانات';

  @override
  String get statRating => 'التقييم';

  @override
  String statReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييم',
      few: '$count تقييمات',
      two: 'تقييمين',
      one: 'تقييم واحد',
      zero: 'لسه مفيش تقييمات',
    );
    return '$_temp0';
  }

  @override
  String get memberSince => 'عضو من';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String get locationOff => 'شغّل الموقع على موبايلك وجرّب تاني.';

  @override
  String get locationDenied =>
      'اسمح لهوبيفيرس باستخدام موقعك من إعدادات الموبايل.';

  @override
  String locationFound(String place) {
    return 'لقيناك في $place';
  }

  @override
  String get messagesTitle => 'الرسايل';

  @override
  String get noChatsYet =>
      'مفيش محادثات لسه. دوس على رسالة في أي إعلان عشان تبدأ.';

  @override
  String get sayHello => 'مفيش رسايل لسه. قول أهلاً!';

  @override
  String get typeMessage => 'اكتب رسالة…';

  @override
  String get sendMessage => 'ابعت';

  @override
  String aboutListing(String title) {
    return 'بخصوص: $title';
  }

  @override
  String get hobiverseUser => 'مستخدم هوبيفيرس';

  @override
  String get noMessagesInChat => 'محادثة جديدة';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get markAllRead => 'علّم الكل كمقروء';

  @override
  String get noNotifications => 'مفيش إشعارات لسه.';

  @override
  String get notificationDeleted => 'الإشعار اتمسح';

  @override
  String notifMessage(String name) {
    return '$name بعتلك رسالة';
  }

  @override
  String notifOffer(String name) {
    return 'تحديث على عرض من $name';
  }

  @override
  String notifComment(String name) {
    return '$name سابلك تعليق';
  }

  @override
  String notifLike(String name) {
    return '$name عمل لايك على البوست بتاعك';
  }

  @override
  String notifFollow(String name) {
    return '$name بدأ يتابعك';
  }

  @override
  String notifRsvp(String name) {
    return '$name هيحضر الإيفنت بتاعك';
  }

  @override
  String notifReview(String name) {
    return '$name كتبلك تقييم';
  }

  @override
  String get communitiesTitle => 'المجتمعات';

  @override
  String get communitySearchHint => 'دوّر على مجتمع…';

  @override
  String get communityFilterAll => 'الكل';

  @override
  String get communityFilterJoined => 'مجتمعاتي';

  @override
  String get communityJoin => 'انضم';

  @override
  String get communityJoined => 'منضم';

  @override
  String get communityLeave => 'اخرج';

  @override
  String communityMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      few: '$count أعضاء',
      two: 'عضوين',
      one: 'عضو واحد',
      zero: 'مفيش أعضاء',
    );
    return '$_temp0';
  }

  @override
  String communityPostCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منشور',
      few: '$count منشورات',
      two: 'منشورين',
      one: 'منشور واحد',
      zero: 'مفيش منشورات',
    );
    return '$_temp0';
  }

  @override
  String get communityTabPosts => 'المنشورات';

  @override
  String get communityTabQuestions => 'الأسئلة';

  @override
  String get communityTabMembers => 'الأعضاء';

  @override
  String get communityNoResults => 'مفيش مجتمعات بالاسم ده.';

  @override
  String get communityNoJoined => 'لسه ما انضمتش لأي مجتمع.';

  @override
  String get communityNoPosts => 'مفيش منشورات لسه. كن أول واحد يشارك!';

  @override
  String get communityNoQuestions => 'مفيش أسئلة لسه. اسأل المجتمع!';

  @override
  String get communityNoMembers => 'مفيش أعضاء لسه.';

  @override
  String get communityNotFound => 'المجتمع ده مبقاش موجود.';

  @override
  String communityJoinedMessage(String name) {
    return 'انضميت لمجتمع $name.';
  }

  @override
  String communityLeftMessage(String name) {
    return 'خرجت من مجتمع $name.';
  }

  @override
  String get communitySignInNeeded => 'سجّل دخول عشان تعمل كده.';

  @override
  String get communityTypeDiscussion => 'نقاش';

  @override
  String get communityTypeQuestion => 'سؤال';

  @override
  String get communityTypeShowcase => 'عرض مشروع';

  @override
  String communityLikeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إعجاب',
      few: '$count إعجابات',
      two: 'إعجابين',
      one: 'إعجاب واحد',
    );
    return '$_temp0';
  }

  @override
  String communityCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تعليق',
      few: '$count تعليقات',
      two: 'تعليقين',
      one: 'تعليق واحد',
    );
    return '$_temp0';
  }

  @override
  String get communityNewPost => 'منشور جديد';

  @override
  String get communityEditPost => 'تعديل المنشور';

  @override
  String get communityPostType => 'نوع المنشور';

  @override
  String get communityTypeHelp =>
      'الترشيحات بتتحط في النقاش. شارك مشاريعك اللي خلصتها كعرض مشروع.';

  @override
  String get communityPostTitle => 'العنوان (اختياري)';

  @override
  String get communityPostBody => 'عايز تشارك إيه؟';

  @override
  String get communityTextRequired => 'اكتب حاجة الأول.';

  @override
  String communityTextTooLong(int max) {
    return 'طويل أوي: $max حرف بالكتير.';
  }

  @override
  String communityPhotoLimit(int count) {
    return 'تقدر تضيف لحد $count صور.';
  }

  @override
  String get communityPhotosLocked => 'الصور مينفعش تتغير بعد النشر.';

  @override
  String get communityPublish => 'انشر';

  @override
  String get communityPosted => 'منشورك اتنشر.';

  @override
  String get communityPostUpdated => 'المنشور اتعدّل.';

  @override
  String get communityPostDeleted => 'المنشور اتمسح.';

  @override
  String get communityDeletePostQuestion => 'تمسح المنشور ده؟';

  @override
  String get communityDeletePostWarning =>
      'التعليقات والإعجابات بتاعته هتتمسح كمان، ومينفعش ترجعها.';

  @override
  String get communityPostNotFound => 'المنشور ده اتمسح.';

  @override
  String get communityLike => 'إعجاب';

  @override
  String get communityUnlike => 'إلغاء الإعجاب';

  @override
  String get communityMoreActions => 'اختيارات تانية';

  @override
  String get communityCommentsTitle => 'التعليقات';

  @override
  String get communityAnswersTitle => 'الإجابات';

  @override
  String get communityNoComments => 'مفيش تعليقات لسه. ابدأ الكلام!';

  @override
  String get communityNoAnswers => 'مفيش إجابات لسه. ساعد بإجابة!';

  @override
  String get communityWriteComment => 'اكتب تعليق…';

  @override
  String get communityWriteAnswer => 'اكتب إجابة…';

  @override
  String get communityReply => 'رد';

  @override
  String communityReplyingTo(String name) {
    return 'بترد على $name';
  }

  @override
  String get communityCancelReply => 'إلغاء الرد';

  @override
  String get communitySend => 'ابعت';

  @override
  String get communityEditComment => 'تعديل التعليق';

  @override
  String get communityDeleteCommentQuestion => 'تمسح التعليق ده؟';

  @override
  String get communityDeleteCommentWarning =>
      'الردود عليه هتتمسح كمان، ومينفعش ترجعها.';

  @override
  String get communityCommentDeleted => 'التعليق اتمسح.';

  @override
  String get communityBestAnswer => 'أفضل إجابة';

  @override
  String get communityMarkBest => 'اختارها أفضل إجابة';

  @override
  String get communityUnmarkBest => 'شيل أفضل إجابة';

  @override
  String get communityNotAllowed => 'مينفعش تعمل كده.';

  @override
  String get communityInvalidReply => 'تقدر ترد على التعليقات الأساسية بس.';

  @override
  String get communityFollowing => 'بتتابعه';

  @override
  String get communityUnfollow => 'إلغاء المتابعة';

  @override
  String get communityFollowers => 'المتابِعين';

  @override
  String communityFollowerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متابِع',
      few: '$count متابِعين',
      two: 'متابِعين اتنين',
      one: 'متابِع واحد',
      zero: 'مفيش متابِعين',
    );
    return '$_temp0';
  }

  @override
  String communityFollowingCount(int count) {
    return 'بيتابع $count';
  }

  @override
  String get communityNoFollowers => 'مفيش متابِعين لسه.';

  @override
  String get communityNoFollowing => 'مش بيتابع حد لسه.';

  @override
  String communityNowFollowing(String name) {
    return 'انت بتتابع $name دلوقتي.';
  }

  @override
  String communityUnfollowed(String name) {
    return 'لغيت متابعة $name.';
  }

  @override
  String communityNoMemberPosts(String name) {
    return '$name لسه ما نشرش حاجة.';
  }

  @override
  String get communityMyPage => 'صفحتي في المجتمعات';

  @override
  String get eventsTitle => 'الفعاليات';

  @override
  String get eventsAll => 'الكل';

  @override
  String get eventsWorkshops => 'ورش';

  @override
  String get eventsMeetups => 'لقاءات';

  @override
  String get eventTypeWorkshop => 'ورشة';

  @override
  String get eventTypeMeetup => 'لقاء';

  @override
  String get eventsHobby => 'الهواية';

  @override
  String get eventsAnyHobby => 'أي هواية';

  @override
  String get eventsAllEgypt => 'كل مصر';

  @override
  String get eventsNone => 'مفيش فعاليات جاية بالفلاتر دي.';

  @override
  String get eventsCreate => 'اعمل فعالية';

  @override
  String eventGoingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رايحين',
      one: 'واحد رايح',
    );
    return '$_temp0';
  }

  @override
  String get eventFull => 'كامل العدد';

  @override
  String get eventYouAreGoing => 'انت رايح';

  @override
  String get eventRsvp => 'أنا رايح';

  @override
  String get eventCancelRsvp => 'إلغاء الحجز';

  @override
  String get eventRsvpDone => 'نشوفك هناك!';

  @override
  String get eventRsvpCancelled => 'حجزك اتلغى.';

  @override
  String get eventFullError => 'للأسف الفعالية دي كاملة العدد.';

  @override
  String eventOrganizedBy(String name) {
    return 'تنظيم $name';
  }

  @override
  String get eventWhen => 'إمتى';

  @override
  String get eventWhere => 'فين';

  @override
  String get eventPrice => 'السعر';

  @override
  String get eventPlaces => 'الأماكن';

  @override
  String get eventNoLimit => 'من غير حد';

  @override
  String eventCapacityLine(int going, int capacity) {
    return '$going من $capacity أماكن اتحجزت';
  }

  @override
  String get eventAbout => 'عن الفعالية';

  @override
  String get eventAttendees => 'مين رايح';

  @override
  String get eventNoAttendees => 'محدش رايح لسه. كن أول واحد!';

  @override
  String get eventNotFound => 'الفعالية دي اتلغت.';

  @override
  String get eventDeleteAction => 'إلغاء الفعالية';

  @override
  String get eventDeleteQuestion => 'تلغي الفعالية دي؟';

  @override
  String get eventDeleteWarning => 'هتتمسح عند كل اللي رايحين، ومينفعش ترجعها.';

  @override
  String get eventDeleted => 'الفعالية اتلغت.';

  @override
  String eventTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get eventFormType => 'النوع';

  @override
  String get eventFormTitle => 'العنوان';

  @override
  String get eventFormDescription => 'الوصف (اختياري)';

  @override
  String get eventFormVenue => 'عنوان المكان';

  @override
  String get eventFormDate => 'التاريخ';

  @override
  String get eventFormStart => 'بتبدأ الساعة';

  @override
  String get eventFormEnd => 'بتخلص الساعة (اختياري)';

  @override
  String get eventFormCapacity => 'عدد الأماكن (اختياري)';

  @override
  String get eventFormCapacityHelp => 'سيبه فاضي لو مفيش حد.';

  @override
  String get eventFormPrice => 'السعر (جنيه)';

  @override
  String get eventFormPriceHelp => '0 يعني مجاني.';

  @override
  String get eventFormPhoto => 'صورة (اختياري)';

  @override
  String get eventFormGroupHelp =>
      'مجموعات الهوايات المحلية بتتعمل كلقاءات. اكتب في الوصف بتتقابلوا كل قد إيه.';

  @override
  String get eventRequired => 'مطلوب';

  @override
  String get eventPickOne => 'اختار واحد';

  @override
  String get eventWholeNumber => 'اكتب رقم صحيح أكبر من 0';

  @override
  String get eventEndBeforeStart => 'النهاية لازم تكون بعد البداية.';

  @override
  String get eventStartInPast => 'اختار وقت في المستقبل.';

  @override
  String get eventPublish => 'انشر الفعالية';

  @override
  String get eventCreated => 'فعاليتك اتنشرت.';

  @override
  String get eventInvalid => 'في بيانات مش صح. راجع الفورم.';

  @override
  String get communityReport => 'إبلاغ';

  @override
  String get communityReportPost => 'بلّغ عن البوست ده';

  @override
  String get communityReportComment => 'بلّغ عن التعليق ده';

  @override
  String get communityReportEvent => 'بلّغ عن الفعالية دي';

  @override
  String get communityReportMember => 'بلّغ عن العضو ده';

  @override
  String get communityReportHelp =>
      'المشرفين هيراجعوه، والشخص مش هيعرف مين بلّغ.';

  @override
  String get communityReportReason => 'السبب';

  @override
  String get communityReportSpam => 'سبام';

  @override
  String get communityReportScam => 'نصب أو احتيال';

  @override
  String get communityReportInappropriate => 'محتوى غير لائق';

  @override
  String get communityReportHarassment => 'تحرش أو تنمر';

  @override
  String get communityReportOther => 'حاجة تانية';

  @override
  String get communityReportDetails => 'تفاصيل (اختياري)';

  @override
  String get communityReportSend => 'ابعت البلاغ';

  @override
  String get communityReportSent => 'شكراً. بلاغك وصل للمشرفين.';

  @override
  String get communityReportAlreadySent => 'انت بلّغت عن ده قبل كده.';

  @override
  String get otherLanguage => 'English';

  @override
  String get language => 'اللغة';

  @override
  String get errorWrongLogin => 'الإيميل أو كلمة السر غلط.';

  @override
  String get errorEmailUsed => 'الإيميل ده عليه حساب بالفعل.';

  @override
  String get errorEmailNotConfirmed => 'أكد إيميلك الأول. بص على الإنبوكس.';

  @override
  String get errorTooManyEmails => 'محاولات كتير. استنى شوية وجرّب تاني.';

  @override
  String get errorEmailRefused => 'مش قادرين نبعت إيميلات للعنوان ده.';

  @override
  String get errorNoConnection => 'مفيش اتصال. اتأكد من النت وجرّب تاني.';

  @override
  String get errorUsernameTaken => 'اسم المستخدم ده محجوز.';

  @override
  String get errorSignInFirst => 'سجّل دخول الأول.';

  @override
  String get errorOfferPending => 'عندك عرض مستني رد على الإعلان ده.';

  @override
  String get errorListingUnavailable => 'الحاجة دي مبقتش متاحة.';

  @override
  String get errorDealClosed => 'الصفقة دي خلصت ومينفعش تتغير.';

  @override
  String get errorAlreadyReviewed => 'قيّمت الصفقة دي قبل كده.';

  @override
  String get errorReviewAfterDeal => 'تقدر تقيّم بعد ما الصفقة تتم.';

  @override
  String get errorNotAllowed => 'مش مسموحلك تعمل كده.';

  @override
  String get myEvents => 'فعالياتي';

  @override
  String get myEventsNone => 'لسه مش رايح أي فعالية.';

  @override
  String get message => 'رسالة';

  @override
  String get memberListings => 'حاجات للبيع أو البدل';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMarketplace => 'السوق';

  @override
  String get navCommunities => 'المجتمعات';

  @override
  String get navMessages => 'الرسايل';

  @override
  String get navProfile => 'البروفايل';

  @override
  String feedMorning(String name) {
    return 'صباح الخير يا $name';
  }

  @override
  String feedAfternoon(String name) {
    return 'مساء الخير يا $name';
  }

  @override
  String feedEvening(String name) {
    return 'مساء النور يا $name';
  }

  @override
  String feedClubs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مجتمع',
      few: '$count مجتمعات',
      two: 'مجتمعين',
      one: 'مجتمع واحد',
    );
    return '$_temp0';
  }

  @override
  String feedEventsSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فعالية الأسبوع ده',
      few: '$count فعاليات الأسبوع ده',
      two: 'فعاليتين الأسبوع ده',
      one: 'فعالية واحدة الأسبوع ده',
      zero: 'مفيش فعاليات الأسبوع ده',
    );
    return '$_temp0';
  }

  @override
  String feedAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إجابة',
      few: '$count إجابات',
      two: 'إجابتين',
      one: 'إجابة واحدة',
      zero: 'كن أول واحد يجاوب',
    );
    return '$_temp0';
  }

  @override
  String get feedTryNew => 'جرّب حاجة جديدة';

  @override
  String get feedNextUp => 'الجاي قريب';

  @override
  String get eventPreviewTitle => 'الفعالية بتاعتك';

  @override
  String get eventPreviewVenue => 'مكان حلو';

  @override
  String get dealDone => 'تمت الصفقة';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get loadingMore => 'جارٍ التحميل…';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get sendPhoto => 'إرسال صورة';

  @override
  String get eventEdit => 'تعديل الفعالية';

  @override
  String get eventSaved => 'تم حفظ التغييرات.';

  @override
  String eventCapacityTooLow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصًا سيحضرون بالفعل',
      few: '$count أشخاص سيحضرون بالفعل',
      two: 'شخصان سيحضران بالفعل',
      one: 'شخص واحد سيحضر بالفعل',
    );
    return '$_temp0';
  }

  @override
  String get draftSave => 'احفظ مسودة';

  @override
  String get draftSaved => 'المسودة اتحفظت على الجهاز ده.';

  @override
  String get draftFailed => 'المسودة ماتحفظتش.';

  @override
  String get draftKeepTitle => 'تحفظها كمسودة؟';

  @override
  String get draftKeepText => 'تقدر تكمّلها بعدين من صفحتك الشخصية.';

  @override
  String get draftsTitle => 'مسوداتي';

  @override
  String get draftsEmpty =>
      'مفيش مسودات لسه. المنشورات والفعاليات والإعلانات اللي ماخلصتش هتظهر هنا.';

  @override
  String get draftUntitled => 'من غير عنوان';

  @override
  String get draftPost => 'منشور';

  @override
  String get draftEvent => 'فعالية';

  @override
  String get draftListing => 'إعلان';

  @override
  String get draftDeleteQuestion => 'تمسح المسودة دي؟';

  @override
  String get checklistsTitle => 'قوائمي';

  @override
  String get checklistsEmpty =>
      'مفيش قوائم لسه. اعمل واحدة، أو احفظ طقم بداية كقائمة.';

  @override
  String get checklistNew => 'قائمة جديدة';

  @override
  String get checklistRename => 'غيّر الاسم';

  @override
  String get checklistDelete => 'امسح القائمة';

  @override
  String get checklistTitle => 'العنوان';

  @override
  String get checklistRequired => 'ماينفعش يكون فاضي';

  @override
  String get checklistSave => 'احفظ';

  @override
  String get checklistDeleteQuestion => 'تمسح القائمة دي وكل اللي فيها؟';

  @override
  String get checklistEmpty =>
      'القائمة دي فاضية. ضيف الخامات والأدوات اللي محتاجها.';

  @override
  String get checklistGone => 'القائمة دي اتمسحت.';

  @override
  String get checklistAddItem => 'ضيف حاجة';

  @override
  String get checklistEditItem => 'عدّل';

  @override
  String get checklistItemName => 'خامة أو أداة';

  @override
  String get checklistItemPrice => 'السعر التقريبي (جنيه، اختياري)';

  @override
  String get checklistDeleteItem => 'تمسح الحاجة دي؟';

  @override
  String get checklistOpenListing => 'افتحها في السوق';

  @override
  String checklistProgress(int done, int total) {
    return 'خلص $done من $total';
  }

  @override
  String checklistCostLeft(String amount) {
    return 'لسه هتشتري بحوالي $amount (تقدير)';
  }

  @override
  String get kitSaveChecklist => 'احفظه كقائمة';

  @override
  String kitChecklistTitle(String hobby) {
    return 'طقم بداية: $hobby';
  }

  @override
  String get mapCredit => '© المساهمون في OpenStreetMap';

  @override
  String get locationNotFound => 'معرفناش نحدد مكانك. اختار المحافظة بدالها.';

  @override
  String get eventPinAdd => 'حدد المكان على الخريطة (اختياري)';

  @override
  String get eventPinSet => 'المكان محدد على الخريطة';

  @override
  String get eventPinHelp => 'الكل هيشوفه. اختار مكان عام، مش بيتك.';

  @override
  String get eventPinRemove => 'شيل العلامة';

  @override
  String get pickPlaceTitle => 'المكان فين؟';

  @override
  String get pickPlaceHint => 'دوس على الخريطة عشان تحط العلامة.';

  @override
  String get pickPlaceDone => 'استخدم المكان ده';

  @override
  String get eventsMap => 'فعاليات قريبة منك';

  @override
  String get eventOpenMap => 'افتحه على الخريطة';

  @override
  String get mapAround => 'حول';

  @override
  String get mapMyLocation => 'مكاني';

  @override
  String get mapAnyDistance => 'أي مسافة';

  @override
  String get mapNoEvents =>
      'مفيش فعاليات متعلّمة على الخريطة هنا. جرّب مسافة أكبر.';

  @override
  String mapKmAway(String distance) {
    return 'على بعد $distance كم';
  }

  @override
  String mapWithin(String distance) {
    return 'لحد $distance كم';
  }

  @override
  String mapWithoutPin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فعالية من غير علامة على الخريطة',
      few: '$count فعاليات من غير علامة على الخريطة',
      two: 'فعاليتين من غير علامة على الخريطة',
      one: 'فعالية واحدة من غير علامة على الخريطة',
    );
    return '$_temp0';
  }

  @override
  String get aiLimit =>
      'وصلت للحد اليومي لطلبات الذكاء الاصطناعي. جرّب تاني بكرة.';

  @override
  String get aiRefused => 'الذكاء الاصطناعي مقدرش يساعد في النص ده.';

  @override
  String get aiNotFound => 'ده اتمسح أو مبقاش متاح.';

  @override
  String get aiUnavailable =>
      'الذكاء الاصطناعي مش متاح دلوقتي. جرّب تاني بعدين.';

  @override
  String get aiNotice =>
      'إجاباتك بتتبعت لخدمة ذكاء اصطناعي، فبلاش تكتب بيانات خاصة.';

  @override
  String get aiMadeBy => 'اقتراحات من الذكاء الاصطناعي، وممكن تغلط.';

  @override
  String get seeTranslation => 'شوف الترجمة';

  @override
  String get seeOriginal => 'شوف الأصل';

  @override
  String get translating => 'بنترجم…';

  @override
  String get skillLevel => 'خبرتك';

  @override
  String get skillBeginner => 'مبتدئ';

  @override
  String get skillSome => 'متوسطة';

  @override
  String get skillExperienced => 'خبير';

  @override
  String get aiPreferences => 'حاجة تانية تحب تقولها؟ (اختياري)';

  @override
  String get aiPreferencesLong => 'خليها أقل من 300 حرف';

  @override
  String get finderTitle => 'لاقيلي هواية';

  @override
  String get finderBody => 'جاوب على خمس أسئلة وخد تلات أفكار.';

  @override
  String get finderInterests => 'بتحب إيه؟';

  @override
  String get finderInterestsRequired => 'اختار حاجة واحدة على الأقل';

  @override
  String get finderHands => 'شغل الإيد';

  @override
  String get finderOutdoors => 'الخروج والطبيعة';

  @override
  String get finderCalm => 'الهدوء';

  @override
  String get finderPeople => 'مقابلة ناس';

  @override
  String get finderActive => 'الحركة';

  @override
  String get finderTech => 'التكنولوجيا';

  @override
  String get finderMusic => 'المزيكا';

  @override
  String get finderArt => 'الفن والتصميم';

  @override
  String get finderFood => 'الأكل';

  @override
  String get finderPuzzles => 'حل الألغاز';

  @override
  String get finderHours => 'وقتك الفاضي في الأسبوع';

  @override
  String get finderFind => 'لاقي هواياتي';

  @override
  String get finderResults => 'هوايات تناسبك';

  @override
  String get finderFirstStep => 'ابدأ بده';

  @override
  String get finderOpenGuide => 'دليل المبتدئين';

  @override
  String get finderNextEvents => 'قريب';

  @override
  String get finderNoEvents => 'مفيش أحداث للهواية دي لسه.';

  @override
  String get finderForSale => 'في السوق';

  @override
  String get finderNoListings => 'مفيش حاجة معروضة للهواية دي لسه.';

  @override
  String get plannerTitle => 'مخطط العدة';

  @override
  String get plannerBody => 'خد عدة متفصلة على مستواك وميزانيتك وذوقك.';

  @override
  String get plannerPlan => 'خطط عدتي';

  @override
  String plannerEssentialCost(String amount) {
    return 'الأساسيات تكلف حوالي $amount لو اشتريتها كلها جديدة';
  }

  @override
  String get plannerEstimates =>
      'الأسعار اللي قبلها «حوالي» تقديرات من الذكاء الاصطناعي. أسعار السوق من البايعين نفسهم.';

  @override
  String get plannerNotListed => 'لسه مفيش إعلان مناسب';

  @override
  String finderHoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String get notificationOpen => 'افتح';

  @override
  String notifEventReminder(String name) {
    return 'فاضل أقل من يوم على إيفنت $name';
  }

  @override
  String get notifSettingsTitle => 'إعدادات الإشعارات';

  @override
  String get notifSettingsIntro =>
      'اختار الموبايل يبلغك بإيه. القايمة اللي جوه التطبيق بتعرض كل حاجة.';

  @override
  String get notifSettingsMessages => 'الرسايل';

  @override
  String get notifSettingsOffers => 'العروض والتقييمات';

  @override
  String get notifSettingsCommunity => 'التعليقات واللايكات والمتابعين';

  @override
  String get notifSettingsEvents => 'الإيفنتات والتذكيرات';

  @override
  String get notifSettingsOnlyPhone =>
      'الإعدادات دي بيستخدمها تطبيق Hobiverse على موبايلات أندرويد.';

  @override
  String get notifSettingsBlocked =>
      'الإشعارات مقفولة لـ Hobiverse على الموبايل ده. افتحها من إعدادات الموبايل، من التطبيقات.';
}
