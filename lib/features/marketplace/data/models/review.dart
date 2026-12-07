// Owner: M1.
/// A rating left after a deal (a row of the reviews table).
class Review {
  /// Creates a review.
  Review({
    required this.id,
    required this.reviewerId,
    required this.revieweeId,
    required this.listingId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String reviewerId; // who wrote it
  final String revieweeId; // who it is about
  final String? listingId; // null if the listing was deleted
  final int rating; // 1 to 5
  final String? comment;
  final DateTime createdAt;

  /// Builds a review from a database row.
  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as String,
      reviewerId: map['reviewer_id'] as String,
      revieweeId: map['reviewee_id'] as String,
      listingId: map['listing_id'] as String?,
      rating: map['rating'] as int,
      comment: map['comment'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Turns the review back into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reviewer_id': reviewerId,
      'reviewee_id': revieweeId,
      'listing_id': listingId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
