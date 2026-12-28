// Owner: M2.
import 'dart:convert';

/// What a draft will become when it is published.
enum DraftKind { post, event, listing }

/// An unfinished post, event or listing, kept only on this device.
class Draft {
  /// Creates a draft. [id] is null until it is saved for the first time.
  Draft({
    this.id,
    required this.kind,
    required this.title,
    required this.data,
    this.photos = const [],
    required this.updatedAt,
  });

  final int? id;
  final DraftKind kind;
  final String title; // may be empty
  final Map<String, dynamic> data; // what was typed, by field name
  final List<String> photos; // paths of picked photos; stored separately
  final DateTime updatedAt;

  /// Builds a draft from a row of the drafts table and its [photos].
  factory Draft.fromMap(
    Map<String, dynamic> map, {
    List<String> photos = const [],
  }) {
    return Draft(
      id: map['id'] as int,
      kind: DraftKind.values.byName(map['kind'] as String),
      title: map['title'] as String,
      data: jsonDecode(map['data'] as String) as Map<String, dynamic>,
      photos: photos,
      updatedAt: DateTime.parse(map['updated_at'] as String).toLocal(),
    );
  }

  /// Turns the draft into a row, without its id, owner and photos.
  Map<String, dynamic> toMap() {
    return {
      'kind': kind.name,
      'title': title,
      'data': jsonEncode(data),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}
