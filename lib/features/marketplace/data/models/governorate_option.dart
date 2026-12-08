// Owner: M1.
/// A governorate to filter by (a row of the shared governorates table).
class GovernorateOption {
  /// Creates a governorate choice.
  GovernorateOption({
    required this.id,
    required this.nameEn,
    required this.nameAr,
  });

  final int id;
  final String nameEn;
  final String nameAr;

  /// Builds a governorate from a database row.
  factory GovernorateOption.fromMap(Map<String, dynamic> map) {
    return GovernorateOption(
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
