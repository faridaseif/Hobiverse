// Owner: M1.
/// One photo of a listing (a row of the listing_images table).
class ListingImage {
  /// Creates a listing photo.
  ListingImage({
    required this.id,
    required this.listingId,
    required this.path,
    required this.position,
    required this.createdAt,
  });

  final String id;
  final String listingId;
  final String path; // object path in the listing-images bucket
  final int position; // 0 is the cover photo
  final DateTime createdAt;

  /// Builds a photo from a database row.
  factory ListingImage.fromMap(Map<String, dynamic> map) {
    return ListingImage(
      id: map['id'] as String,
      listingId: map['listing_id'] as String,
      path: map['path'] as String,
      position: map['position'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Turns the photo back into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listing_id': listingId,
      'path': path,
      'position': position,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
