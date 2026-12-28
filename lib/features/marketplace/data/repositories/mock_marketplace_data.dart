// Owner: M1. Sample data for the mock repository.
import '../../../../core/constants/enums.dart';
import '../models/governorate_option.dart';
import '../models/hobby_option.dart';
import '../models/listing.dart';
import '../models/listing_image.dart';
import '../models/review.dart';
import '../models/offer.dart';

// Fake user ids. Farida is signed in unless you pick someone else.
const mockFarida = 'user-farida';
const mockSalma = 'user-salma';
const mockNour = 'user-nour';
const mockOmar = 'user-omar';
const mockMariam = 'user-mariam';
const mockYoussef = 'user-youssef';

/// Display names for the fake users, the same as in M4's mock profiles.
const mockSellerNames = {
  mockFarida: 'Farida Seif',
  mockSalma: 'Salma Adel',
  mockNour: 'Nour Hassan',
  mockOmar: 'Omar Khaled',
  mockMariam: 'Mariam Fathy',
  mockYoussef: 'Youssef Ali',
};

// Governorate ids follow the order in supabase/seed.sql.
const _cairo = 1;
const _giza = 2;
const _alexandria = 3;
const _dakahlia = 5;
const _ismailia = 13;

// Hobby ids are "hobby-" + the slug in supabase/seed.sql.
Listing _listing(
  int number,
  String seller,
  String hobby,
  ListingType type,
  ListingCondition condition,
  int governorate,
  String title,
  String description, {
  double? price,
  String? swapFor,
  String? photo, // file name in assets/images/listings
  ListingStatus status = ListingStatus.active,
  String? buyer,
}) {
  // A higher number means a newer listing.
  final createdAt = DateTime(2026, 11, number);
  return Listing(
    id: 'listing-$number',
    sellerId: seller,
    hobbyId: 'hobby-$hobby',
    type: type,
    condition: condition,
    status: status,
    title: title,
    description: description,
    price: price,
    swapFor: swapFor,
    governorateId: governorate,
    lat: null,
    lng: null,
    createdAt: createdAt,
    buyerId: buyer,
    images: [
      if (photo != null)
        ListingImage(
          id: 'image-$number',
          listingId: 'listing-$number',
          path: 'assets/images/listings/$photo.jpg',
          position: 0,
          createdAt: createdAt,
        ),
    ],
  );
}

/// The 27 governorates, in the same order as supabase/seed.sql.
List<GovernorateOption> mockGovernorates() {
  const names = [
    ['Cairo', 'القاهرة'],
    ['Giza', 'الجيزة'],
    ['Alexandria', 'الإسكندرية'],
    ['Qalyubia', 'القليوبية'],
    ['Dakahlia', 'الدقهلية'],
    ['Sharqia', 'الشرقية'],
    ['Gharbia', 'الغربية'],
    ['Monufia', 'المنوفية'],
    ['Beheira', 'البحيرة'],
    ['Kafr El Sheikh', 'كفر الشيخ'],
    ['Damietta', 'دمياط'],
    ['Port Said', 'بورسعيد'],
    ['Ismailia', 'الإسماعيلية'],
    ['Suez', 'السويس'],
    ['North Sinai', 'شمال سيناء'],
    ['South Sinai', 'جنوب سيناء'],
    ['Red Sea', 'البحر الأحمر'],
    ['Matrouh', 'مطروح'],
    ['New Valley', 'الوادي الجديد'],
    ['Faiyum', 'الفيوم'],
    ['Beni Suef', 'بني سويف'],
    ['Minya', 'المنيا'],
    ['Asyut', 'أسيوط'],
    ['Sohag', 'سوهاج'],
    ['Qena', 'قنا'],
    ['Luxor', 'الأقصر'],
    ['Aswan', 'أسوان'],
  ];
  return [
    for (var i = 0; i < names.length; i++)
      GovernorateOption(id: i + 1, nameEn: names[i][0], nameAr: names[i][1]),
  ];
}

/// The same hobbies as supabase/seed.sql, with fake ids.
List<HobbyOption> mockHobbies() {
  const names = {
    'art': ['Art', 'الرسم والفن'],
    'baking': ['Baking', 'الخبز'],
    'crafts': ['Crafts', 'الحرف اليدوية'],
    'crochet': ['Crochet', 'الكروشيه'],
    'gaming': ['Gaming', 'الألعاب'],
    'lego': ['LEGO', 'ليجو'],
    'music': ['Music', 'الموسيقى'],
    'photography': ['Photography', 'التصوير'],
    'plants': ['Plants', 'النباتات'],
    'sports': ['Sports', 'الرياضة'],
  };
  return [
    for (final slug in names.keys)
      HobbyOption(
        id: 'hobby-$slug',
        slug: slug,
        nameEn: names[slug]![0],
        nameAr: names[slug]![1],
      ),
  ];
}

/// Sample listings from around Egypt, with prices in EGP.
List<Listing> mockListings() {
  return [
    _listing(
        1,
        mockNour,
        'photography',
        ListingType.sell,
        ListingCondition.good,
        _cairo,
        'Canon EOS 700D with 18-55mm lens',
        'Two batteries, charger and bag. Used for one year in Nasr City.',
        price: 9500,
        photo: 'canon'),
    _listing(
        2,
        mockOmar,
        'music',
        ListingType.sell,
        ListingCondition.likeNew,
        _alexandria,
        'Yamaha F310 acoustic guitar',
        'Barely played, comes with a soft case. Pickup from Smouha.',
        price: 4200,
        photo: 'guitar'),
    _listing(
        3,
        mockFarida,
        'crochet',
        ListingType.giveaway,
        ListingCondition.good,
        _cairo,
        'Leftover cotton yarn bundle',
        'About 15 small balls in mixed colours. Free to a beginner.',
        photo: 'cotton_yarn'),
    _listing(
        4,
        mockFarida,
        'gaming',
        ListingType.swap,
        ListingCondition.good,
        _cairo,
        'PS4 game: The Last of Us Part II',
        'Disc in perfect condition.',
        swapFor: 'Another PS4 story game',
        photo: 'last_of_us'),
    _listing(
        5,
        mockYoussef,
        'gaming',
        ListingType.swap,
        ListingCondition.likeNew,
        _giza,
        'PS4 game: God of War',
        'Finished it, looking for something new.',
        swapFor: 'The Last of Us or Spider-Man',
        photo: 'god_of_war'),
    _listing(
        6,
        mockNour,
        'plants',
        ListingType.giveaway,
        ListingCondition.good,
        _dakahlia,
        'Pothos cuttings',
        'Rooted cuttings in water. Bring your own pot.',
        photo: 'pothos'),
    _listing(7, mockSalma, 'art', ListingType.sell, ListingCondition.brandNew,
        _cairo, 'Winsor & Newton watercolour set (24)', 'Unopened gift.',
        price: 850, photo: 'colorset'),
    _listing(
        8,
        mockOmar,
        'lego',
        ListingType.swap,
        ListingCondition.good,
        _alexandria,
        'LEGO Creator 3-in-1 set',
        'All pieces counted, with instructions.',
        swapFor: 'Any LEGO Technic set',
        photo: 'lego_creator'),
    _listing(9, mockFarida, 'baking', ListingType.sell, ListingCondition.fair,
        _cairo, 'Stand mixer, 5 litre bowl', 'Works well, some scratches.',
        price: 2300, photo: 'mixer'),
    _listing(10, mockYoussef, 'sports', ListingType.sell, ListingCondition.good,
        _ismailia, 'Pair of padel rackets', 'With a can of balls.',
        price: 1800, photo: 'padel'),
    _listing(11, mockOmar, 'crafts', ListingType.sell, ListingCondition.good,
        _giza, 'Resin art starter kit', 'Moulds, pigments and half the resin.',
        price: 600,
        status: ListingStatus.sold,
        buyer: mockMariam,
        photo: 'resin_kit'),
    _listing(12, mockSalma, 'lego', ListingType.swap, ListingCondition.likeNew,
        _cairo, 'LEGO Technic racing car', 'Built once.',
        swapFor: 'LEGO Creator or Architecture', photo: 'lego_car'),
  ];
}

/// One offer waiting for Farida and one that Salma sent.
List<Offer> mockOffers() {
  return [
    Offer(
      id: 'offer-1',
      listingId: 'listing-4', // Farida's game
      type: OfferType.swap,
      offererId: mockYoussef,
      offeredListingId: 'listing-5',
      message: 'My God of War for your game?',
      status: OfferStatus.pending,
      createdAt: DateTime(2026, 11, 20),
    ),
    Offer(
      id: 'offer-2',
      listingId: 'listing-8', // Omar's LEGO
      type: OfferType.swap,
      offererId: mockSalma,
      offeredListingId: 'listing-12',
      message: 'Would you take my Technic car?',
      status: OfferStatus.pending,
      createdAt: DateTime(2026, 11, 22),
    ),
  ];
}

/// Sample reviews.
List<Review> mockReviews() {
  return [
    Review(
      id: 'review-1',
      reviewerId: mockMariam,
      revieweeId: mockOmar,
      listingId: 'listing-11',
      rating: 5,
      comment: 'Exactly as described and easy to meet in Dokki.',
      createdAt: DateTime(2026, 11, 25),
    ),
    Review(
      id: 'review-2',
      reviewerId: mockSalma,
      revieweeId: mockNour,
      listingId: null,
      rating: 4,
      comment: 'Friendly and on time.',
      createdAt: DateTime(2026, 11, 10),
    ),
  ];
}
