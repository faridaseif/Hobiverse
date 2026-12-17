// Owner: M2.
/// One person following another (a row of the follows table).
class Follow {
  /// Creates a follow. Nobody can follow themselves.
  Follow({
    required this.followerId,
    required this.followeeId,
    required this.createdAt,
  });

  final String followerId; // who follows
  final String followeeId; // who is followed
  final DateTime createdAt;

  /// Builds a follow from a database row.
  factory Follow.fromMap(Map<String, dynamic> map) {
    return Follow(
      followerId: map['follower_id'] as String,
      followeeId: map['followee_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Turns the follow into a row of the follows table.
  Map<String, dynamic> toMap() {
    return {
      'follower_id': followerId,
      'followee_id': followeeId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
