// Owner: M1.
import '../../../../core/constants/enums.dart';

/// An offer to swap something for a listing (a row of the swap_offers table).
class SwapOffer {
  /// Creates a swap offer.
  SwapOffer({
    required this.id,
    required this.listingId,
    required this.offererId,
    required this.offeredListingId,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String listingId; // the listing the offerer wants
  final String offererId;
  final String? offeredListingId; // what the offerer gives, if it is listed
  final String? message;
  final SwapOfferStatus status;
  final DateTime createdAt;

  /// Builds an offer from a database row.
  factory SwapOffer.fromMap(Map<String, dynamic> map) {
    return SwapOffer(
      id: map['id'] as String,
      listingId: map['listing_id'] as String,
      offererId: map['offerer_id'] as String,
      offeredListingId: map['offered_listing_id'] as String?,
      message: map['message'] as String?,
      status: SwapOfferStatus.values.byName(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Turns the offer back into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listing_id': listingId,
      'offerer_id': offererId,
      'offered_listing_id': offeredListingId,
      'message': message,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Returns a copy with a new status.
  SwapOffer copyWith({required SwapOfferStatus status}) {
    return SwapOffer(
      id: id,
      listingId: listingId,
      offererId: offererId,
      offeredListingId: offeredListingId,
      message: message,
      status: status,
      createdAt: createdAt,
    );
  }
}
