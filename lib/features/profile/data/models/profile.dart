// Owner: M4.
/// A user's public profile (a row of the profiles table).
class Profile {
  /// Creates a profile.
  Profile({
    required this.id,
    required this.username,
    required this.fullName,
    required this.avatarUrl,
    required this.bio,
    required this.governorateId,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String? fullName;
  final String? avatarUrl;
  final String? bio;
  final int? governorateId;
  final DateTime createdAt;

  /// The name to show: the full name, or the username if there is none.
  String get displayName {
    final name = fullName?.trim() ?? '';
    return name.isEmpty ? username : name;
  }

  /// Builds a profile from a database row.
  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      username: map['username'] as String,
      fullName: map['full_name'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      bio: map['bio'] as String?,
      governorateId: map['governorate_id'] as int?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// The columns a user may change, as a database row.
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'bio': bio,
      'governorate_id': governorateId,
    };
  }

  /// A copy with some fields changed (used by the edit screen).
  Profile copyWith({
    String? username,
    String? fullName,
    String? avatarUrl,
    String? bio,
    int? governorateId,
  }) {
    return Profile(
      id: id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      governorateId: governorateId ?? this.governorateId,
      createdAt: createdAt,
    );
  }
}
