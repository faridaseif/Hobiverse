// Owner: M4.
/// One of Egypt's 27 governorates (a row of the shared governorates table).
class Governorate {
  /// Creates a governorate.
  Governorate({required this.id, required this.nameEn, required this.nameAr});

  final int id;
  final String nameEn;
  final String nameAr;

  /// The name in the app's language ('ar' or 'en').
  String nameFor(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// Builds a governorate from a database row.
  factory Governorate.fromMap(Map<String, dynamic> map) {
    return Governorate(
      id: map['id'] as int,
      nameEn: map['name_en'] as String,
      nameAr: map['name_ar'] as String,
    );
  }

  /// Turns the governorate back into a database row.
  Map<String, dynamic> toMap() {
    return {'id': id, 'name_en': nameEn, 'name_ar': nameAr};
  }
}
