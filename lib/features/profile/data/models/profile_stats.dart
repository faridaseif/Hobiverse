// Owner: M4.
/// The numbers on the profile. Worked out in the app from the marketplace,
/// not a database row, so it has no fromMap/toMap.
class ProfileStats {
  /// Creates the stats.
  ProfileStats({
    required this.listingCount,
    required this.reviewCount,
    required this.averageRating,
  });

  final int listingCount;
  final int reviewCount;
  final double? averageRating; // null when there are no reviews yet
}
