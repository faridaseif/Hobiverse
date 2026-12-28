// Owner: M2.
import '../../../discovery/data/models/starter_item.dart';
import '../models/ai_exception.dart';
import '../models/hobby_answers.dart';
import '../models/hobby_match.dart';
import '../models/kit_plan.dart';
import '../models/translated_text.dart';
import 'ai_repository.dart';

/// Fixed answers, so the tests need no internet and no AI.
class MockAiRepository implements AiRepository {
  /// Set it to make every request fail this way.
  AiError? failWith;

  /// How many requests were made.
  int calls = 0;

  // Counts the request and fails when asked to.
  void _begin() {
    calls++;
    if (failWith != null) throw AiException(failWith!);
  }

  @override
  Future<TranslatedText> translate(
    TranslatedContent type,
    String id,
    String language,
  ) async {
    _begin();
    return language == 'ar'
        ? TranslatedText(title: 'عنوان مترجم', body: 'نص مترجم بالمصري')
        : TranslatedText(title: 'Translated title', body: 'Translated text');
  }

  @override
  Future<List<HobbyMatch>> findHobbies(
    HobbyAnswers answers,
    String language,
  ) async {
    _begin();
    return [
      HobbyMatch(
        hobbyId: 'hobby-photography',
        why: 'You like being outside and noticing details.',
        firstStep: 'Take ten photos of one street.',
      ),
      HobbyMatch(
        hobbyId: 'hobby-crochet',
        why: 'It is calm and fits a small budget.',
        firstStep: 'Learn the chain stitch.',
      ),
    ];
  }

  @override
  Future<KitPlan> planKit({
    required String hobbyId,
    required SkillLevel level,
    required double budget,
    String preferences = '',
    required String language,
  }) async {
    _begin();
    return KitPlan(
      advice: 'Start with a used lens.',
      items: [
        PlannedItem(
          item: StarterItem(
            nameEn: 'Lens',
            nameAr: 'عدسة',
            estPrice: 3000,
            essential: true,
            note: 'A 50mm lens is good for portraits.',
          ),
          listingIds: ['listing-1', 'made-up'],
        ),
        PlannedItem(
          item: StarterItem(
            nameEn: 'Tripod',
            nameAr: 'حامل',
            estPrice: 700,
            essential: false,
          ),
          listingIds: [],
        ),
      ],
    );
  }
}
