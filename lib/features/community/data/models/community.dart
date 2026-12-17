// Owner: M2.
/// A hobby community. There is one for each row of the shared hobbies table;
/// the counts and [isJoined] are added by the repository.
class Community {
  /// Creates a community.
  Community({
    required this.hobbyId,
    required this.slug,
    required this.nameEn,
    required this.nameAr,
    this.memberCount = 0,
    this.postCount = 0,
    this.isJoined = false,
  });

  final String hobbyId; // the community id is the hobby id
  final String slug; // also the photo name in assets/images/hobbies
  final String nameEn;
  final String nameAr;
  final int memberCount;
  final int postCount;
  final bool isJoined; // the signed-in user is a member

  /// The name in the app's language.
  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// Builds a community from a hobbies row, with counts if they were added.
  factory Community.fromMap(Map<String, dynamic> map) {
    return Community(
      hobbyId: map['id'] as String,
      slug: map['slug'] as String,
      nameEn: map['name_en'] as String,
      nameAr: map['name_ar'] as String,
      memberCount: map['member_count'] as int? ?? 0,
      postCount: map['post_count'] as int? ?? 0,
      isJoined: map['is_joined'] as bool? ?? false,
    );
  }

  /// Turns the community back into a map (hobby columns plus counts).
  Map<String, dynamic> toMap() {
    return {
      'id': hobbyId,
      'slug': slug,
      'name_en': nameEn,
      'name_ar': nameAr,
      'member_count': memberCount,
      'post_count': postCount,
      'is_joined': isJoined,
    };
  }
}
