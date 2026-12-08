// Owner: M1.
import '../../../../core/constants/enums.dart';
import 'listing_image.dart';

/// An item listed in the marketplace (a row of the listings table).
class Listing {
  /// Creates a listing. Giveaways always cost 0 and swaps never have a price.
  Listing({
    required this.id,
    required this.sellerId,
    required this.hobbyId,
    required this.type,
    required this.condition,
    required this.status,
    required this.title,
    required this.description,
    required double? price,
    required this.swapFor,
    required this.governorateId,
    required this.lat,
    required this.lng,
    required this.createdAt,
    this.images = const [],
    this.buyerId,
  }) : price = type == ListingType.giveaway
            ? 0
            : (type == ListingType.swap ? null : price);

  final String id;
  final String sellerId;
  final String hobbyId;
  final ListingType type;
  final ListingCondition condition;
  final ListingStatus status;
  final String title;
  final String description;
  final double? price; // EGP
  final String? swapFor; // what the seller wants in return
  final int governorateId;
  final double? lat;
  final double? lng;
  final DateTime createdAt;
  final List<ListingImage> images; // from the listing_images table
  final String? buyerId; // who got it, if the deal was with a Hobiverse user

  /// Builds a listing from a database row, with its photos if they were loaded.
  factory Listing.fromMap(Map<String, dynamic> map) {
    final imageRows = map['listing_images'] as List? ?? [];
    final images = <ListingImage>[
      for (final row in imageRows)
        ListingImage.fromMap(row as Map<String, dynamic>),
    ];
    images.sort((a, b) => a.position.compareTo(b.position));

    return Listing(
      id: map['id'] as String,
      sellerId: map['seller_id'] as String,
      hobbyId: map['hobby_id'] as String,
      type: ListingType.values.byName(map['type'] as String),
      condition: _conditionFromSql(map['condition'] as String),
      status: ListingStatus.values.byName(map['status'] as String),
      title: map['title'] as String,
      description: map['description'] as String,
      price: (map['price'] as num?)?.toDouble(),
      swapFor: map['swap_for'] as String?,
      governorateId: map['governorate_id'] as int,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      images: images,
      buyerId: map['buyer_id'] as String?,
    );
  }

  /// Turns the listing into a row of the listings table (photos not included).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'seller_id': sellerId,
      'hobby_id': hobbyId,
      'type': type.name,
      'condition': _conditionToSql(condition),
      'status': status.name,
      'title': title,
      'description': description,
      'price': price,
      'swap_for': swapFor,
      'governorate_id': governorateId,
      'lat': lat,
      'lng': lng,
      'created_at': createdAt.toIso8601String(),
      'buyer_id': buyerId,
    };
  }

  /// Returns a copy with a new status, buyer or photos.
  Listing copyWith({
    ListingStatus? status,
    String? buyerId,
    List<ListingImage>? images,
  }) {
    return Listing(
      id: id,
      sellerId: sellerId,
      hobbyId: hobbyId,
      type: type,
      condition: condition,
      status: status ?? this.status,
      title: title,
      description: description,
      price: price,
      swapFor: swapFor,
      governorateId: governorateId,
      lat: lat,
      lng: lng,
      createdAt: createdAt,
      images: images ?? this.images,
      buyerId: buyerId ?? this.buyerId,
    );
  }

  // The database writes these two values in snake_case.
  static ListingCondition _conditionFromSql(String value) {
    if (value == 'brand_new') return ListingCondition.brandNew;
    if (value == 'like_new') return ListingCondition.likeNew;
    return ListingCondition.values.byName(value);
  }

  static String _conditionToSql(ListingCondition value) {
    if (value == ListingCondition.brandNew) return 'brand_new';
    if (value == ListingCondition.likeNew) return 'like_new';
    return value.name;
  }
}
