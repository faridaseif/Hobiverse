// Owner: M1.
/// A hobby to pick when listing or filtering (a row of the shared hobbies table).
class HobbyOption {
  /// Creates a hobby choice.
  HobbyOption({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameAr,
  });

  final String id;
  final String slug;
  final String nameEn;
  final String nameAr;

  /// Builds a hobby from a database row.
  factory HobbyOption.fromMap(Map<String, dynamic> map) {
    return HobbyOption(
      id: map['id'] as String,
      slug: map['slug'] as String,
      nameEn: map['name_en'] as String,
      nameAr: map['name_ar'] as String,
    );
  }

  /// Turns the hobby back into a database row.
  Map<String, dynamic> toMap() {
    return {'id': id, 'slug': slug, 'name_en': nameEn, 'name_ar': nameAr};
  }
}
