// CONTRACT for the AI features. Owner: M2 (translation), M3 (finder, planner).
import '../models/hobby_answers.dart';
import '../models/hobby_match.dart';
import '../models/kit_plan.dart';
import '../models/translated_text.dart';

/// Asks the AI through the server. [language] is 'ar' (Egyptian Arabic) or
/// 'en'. Every method throws an AiException when it fails.
abstract class AiRepository {
  /// Translates a post, comment, listing or event.
  Future<TranslatedText> translate(
    TranslatedContent type,
    String id,
    String language,
  );

  /// Up to three hobbies from the app that fit [answers], best first.
  Future<List<HobbyMatch>> findHobbies(HobbyAnswers answers, String language);

  /// Plans a starter kit within [budget] EGP.
  Future<KitPlan> planKit({
    required String hobbyId,
    required SkillLevel level,
    required double budget,
    String preferences = '',
    required String language,
  });
}
