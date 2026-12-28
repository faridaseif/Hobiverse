// Owner: M3.
import 'starter_item.dart';

/// A beginner guide for a hobby (a row of the hobby_guides table).
class HobbyGuide {
  /// Creates a guide. [difficulty] is 1 (easy), 2 (medium) or 3 (hard).
  HobbyGuide({
    required this.id,
    required this.hobbyId,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.starterItems,
    required this.difficulty,
    this.position = 0,
  });

  final String id;
  final String hobbyId;
  final String titleEn;
  final String titleAr;
  final String bodyEn; // one first step per line
  final String bodyAr;
  final List<StarterItem> starterItems;
  final int difficulty;
  final int position;

  /// The title in the user's language.
  String title(bool isArabic) => isArabic ? titleAr : titleEn;

  /// The first steps, one per line of the body, without "1." or "-".
  List<String> steps(bool isArabic) {
    final body = isArabic ? bodyAr : bodyEn;
    final steps = <String>[];
    for (var line in body.split('\n')) {
      line = line.trim();
      if (line.startsWith('- ')) line = line.substring(2);
      final dot = line.indexOf('. ');
      if (dot > 0 && dot < 3 && int.tryParse(line.substring(0, dot)) != null) {
        line = line.substring(dot + 2);
      }
      if (line.isNotEmpty) steps.add(line);
    }
    return steps;
  }

  /// The cheapest way to start: only the essential items.
  double get minCost {
    var total = 0.0;
    for (final item in starterItems) {
      if (item.essential) total += item.estPrice;
    }
    return total;
  }

  /// Everything on the list, including the nice-to-have items.
  double get maxCost {
    var total = 0.0;
    for (final item in starterItems) {
      total += item.estPrice;
    }
    return total;
  }

  /// Builds a guide from a database row.
  factory HobbyGuide.fromMap(Map<String, dynamic> map) {
    final rows = map['starter_items'] as List? ?? [];
    return HobbyGuide(
      id: map['id'] as String,
      hobbyId: map['hobby_id'] as String,
      titleEn: map['title_en'] as String,
      titleAr: map['title_ar'] as String,
      bodyEn: map['body_en'] as String,
      bodyAr: map['body_ar'] as String,
      starterItems: [
        for (final row in rows)
          StarterItem.fromMap(row as Map<String, dynamic>),
      ],
      // Older rows have no difficulty yet: treat them as easy.
      difficulty: map['difficulty'] as int? ?? 1,
      position: map['position'] as int? ?? 0,
    );
  }

  /// Turns the guide back into a database row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hobby_id': hobbyId,
      'title_en': titleEn,
      'title_ar': titleAr,
      'body_en': bodyEn,
      'body_ar': bodyAr,
      'starter_items': [for (final item in starterItems) item.toMap()],
      'difficulty': difficulty,
      'position': position,
    };
  }
}
