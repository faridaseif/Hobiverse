// Owner: M3.
/// How much someone knows about a hobby.
enum SkillLevel { beginner, some, experienced }

/// The answers to the hobby finder's questions.
class HobbyAnswers {
  /// Creates the answers.
  HobbyAnswers({
    required this.interests,
    required this.level,
    required this.budget,
    required this.hours,
    this.preferences = '',
  });

  /// The longest free text, the same as in the Edge Function.
  static const maxPreferences = 300;

  final List<String> interests; // at least one
  final SkillLevel level;
  final double budget; // EGP to start with
  final int hours; // free hours a week
  final String preferences; // in the person's own words, may be empty

  /// Builds the answers from a map.
  factory HobbyAnswers.fromMap(Map<String, dynamic> map) {
    return HobbyAnswers(
      interests: [for (final item in map['interests'] as List) item as String],
      level: SkillLevel.values.byName(map['level'] as String),
      budget: (map['budget'] as num).toDouble(),
      hours: map['hours'] as int,
      preferences: map['preferences'] as String? ?? '',
    );
  }

  /// Turns the answers into the Edge Function's input.
  Map<String, dynamic> toMap() {
    return {
      'interests': interests,
      'level': level.name,
      'budget': budget,
      'hours': hours,
      'preferences': preferences,
    };
  }
}
