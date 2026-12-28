// Owner: M3.
import 'checklist_item.dart';

/// A personal list of materials and tools, kept only on this device.
class Checklist {
  /// Creates a list. [id] is null until it is saved for the first time.
  Checklist({
    this.id,
    required this.title,
    this.hobbyId,
    required this.updatedAt,
    this.items = const [],
  });

  final int? id;
  final String title;
  final String? hobbyId; // the hobby it is for, if any
  final DateTime updatedAt;
  final List<ChecklistItem> items;

  /// How many items are checked off.
  int get doneCount {
    var count = 0;
    for (final item in items) {
      if (item.done) count++;
    }
    return count;
  }

  /// The estimated cost of everything that is not checked off yet.
  double get costLeft {
    var sum = 0.0;
    for (final item in items) {
      if (!item.done) sum += item.estPrice ?? 0;
    }
    return sum;
  }

  /// Builds a list from a row of the checklists table and its [items].
  factory Checklist.fromMap(
    Map<String, dynamic> map, {
    List<ChecklistItem> items = const [],
  }) {
    return Checklist(
      id: map['id'] as int,
      title: map['title'] as String,
      hobbyId: map['hobby_id'] as String?,
      updatedAt: DateTime.parse(map['updated_at'] as String).toLocal(),
      items: items,
    );
  }

  /// Turns the list into a row, without its id, owner and items.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'hobby_id': hobbyId,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}
