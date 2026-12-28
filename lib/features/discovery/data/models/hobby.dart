// Owner: M3.
/// A hobby category (a row of the shared hobbies table).
class Hobby {
  /// Creates a hobby.
  Hobby({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameAr,
  });

  final String id;
  final String slug; // for example "photography", also the photo's file name
  final String nameEn;
  final String nameAr;

  /// The photo in assets/images/hobbies.
  String get imagePath => 'assets/images/hobbies/$slug.jpg';

  /// The name in the user's language.
  String name(bool isArabic) => isArabic ? nameAr : nameEn;

  /// Builds a hobby from a database row.
  factory Hobby.fromMap(Map<String, dynamic> map) {
    return Hobby(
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
