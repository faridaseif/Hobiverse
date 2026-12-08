// Owner: M1.
import '../../../../core/constants/enums.dart';

/// A request to buy, swap for or have a listing (a row of the offers table).
class Offer {
  /// Creates an offer.
  Offer({
    required this.id,
    required this.listingId,
    required this.type,
    required this.offererId,
    required this.offeredListingId,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String listingId; // the listing the offerer wants
  final OfferType type;
  final String offererId;
  final String? offeredListingId; // what the offerer gives (swaps only)
  final String? message;
  final OfferStatus status;
  final DateTime createdAt;

  /// Builds an offer from a database row.
  factory Offer.fromMap(Map<String, dynamic> map) {
    return Offer(
      id: map['id'] as String,
      listingId: map['listing_id'] as String,
      type: OfferType.values.byName(map['type'] as String),
      offererId: map['offerer_id'] as String,
      offeredListingId: map['offered_listing_id'] as String?,
      message: map['message'] as String?,
      status: OfferStatus.values.byName(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Turns the offer back into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listing_id': listingId,
      'type': type.name,
      'offerer_id': offererId,
      'offered_listing_id': offeredListingId,
      'message': message,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Returns a copy with a new status.
  Offer copyWith({required OfferStatus status}) {
    return Offer(
      id: id,
      listingId: listingId,
      type: type,
      offererId: offererId,
      offeredListingId: offeredListingId,
      message: message,
      status: status,
      createdAt: createdAt,
    );
  }
}
