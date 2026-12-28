// Owner: M3.
/// One thing a beginner needs, from hobby_guides.starter_items.
class StarterItem {
  /// Creates a starter item. [keywords] are words to look for in listings.
  StarterItem({
    required this.nameEn,
    required this.nameAr,
    required this.estPrice,
    required this.essential,
    this.keywords = const [],
    this.note = '',
  });

  final String nameEn;
  final String nameAr;
  final double estPrice; // a typical new price in EGP
  final bool essential; // false means "nice to have"
  final List<String> keywords;
  final String note; // the planner's tip, in the user's language

  /// The name in the user's language.
  String name(bool isArabic) => isArabic ? nameAr : nameEn;

  /// True if a listing [text] (title and description) is this item.
  /// It looks for the keywords, or the words of the English name.
  bool matches(String text) {
    final lower = text.toLowerCase();
    final words = keywords.isNotEmpty ? keywords : nameEn.split(' ');
    for (final word in words) {
      if (word.length >= 3 && lower.contains(word.toLowerCase())) return true;
    }
    return false;
  }

  /// The essential items first, then the nice-to-have ones, each in order.
  static List<StarterItem> essentialsFirst(List<StarterItem> items) {
    return [
      for (final item in items)
        if (item.essential) item,
      for (final item in items)
        if (!item.essential) item,
    ];
  }

  /// Builds an item from one element of the JSON list.
  factory StarterItem.fromMap(Map<String, dynamic> map) {
    final words = map['keywords'] as List? ?? [];
    return StarterItem(
      nameEn: map['name_en'] as String,
      nameAr: map['name_ar'] as String,
      estPrice: (map['est_price'] as num).toDouble(),
      essential: map['essential'] as bool? ?? true,
      keywords: [for (final word in words) word as String],
      note: map['note'] as String? ?? '',
    );
  }

  /// Turns the item back into JSON.
  Map<String, dynamic> toMap() {
    return {
      'name_en': nameEn,
      'name_ar': nameAr,
      'est_price': estPrice,
      'essential': essential,
      'keywords': keywords,
      'note': note,
    };
  }
}
