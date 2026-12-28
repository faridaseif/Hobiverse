// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ai_exception.dart';
import '../models/hobby_answers.dart';
import '../models/hobby_match.dart';
import '../models/kit_plan.dart';
import '../models/translated_text.dart';
import 'ai_repository.dart';

/// Calls the "ai" Edge Function (supabase/functions/ai). It checks who is
/// signed in, counts requests and holds the AI key; the app has no key.
class SupabaseAiRepository implements AiRepository {
  /// Uses the client from supabaseProvider.
  SupabaseAiRepository(this._client);

  final SupabaseClient _client;

  /// Turns the function's error into one the screens understand.
  static AiException aiError(Object error) {
    if (error is FunctionException) {
      final details = error.details;
      final problem = details is Map ? details['error'] : null;
      if (problem == 'limit') return AiException(AiError.limit);
      if (problem == 'refused') return AiException(AiError.refused);
      if (problem == 'not_found') return AiException(AiError.notFound);
    }
    return AiException(AiError.unavailable);
  }

  // Sends one request and returns the answer.
  Future<Map<String, dynamic>> _ask(Map<String, dynamic> body) async {
    try {
      final response = await _client.functions
          .invoke('ai', body: body)
          .timeout(const Duration(seconds: 60));
      return Map<String, dynamic>.from(response.data as Map);
    } catch (error) {
      throw aiError(error);
    }
  }

  @override
  Future<TranslatedText> translate(
    TranslatedContent type,
    String id,
    String language,
  ) async {
    return TranslatedText.fromMap(await _ask({
      'action': 'translate',
      'content_type': type.name,
      'content_id': id,
      'language': language,
    }));
  }

  @override
  Future<List<HobbyMatch>> findHobbies(
    HobbyAnswers answers,
    String language,
  ) async {
    final data = await _ask({
      'action': 'discover',
      ...answers.toMap(),
      'language': language,
    });
    return [
      for (final match in data['matches'] as List)
        HobbyMatch.fromMap(Map<String, dynamic>.from(match as Map)),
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
    return KitPlan.fromMap(await _ask({
      'action': 'plan',
      'hobby_id': hobbyId,
      'level': level.name,
      'budget': budget,
      'preferences': preferences,
      'language': language,
    }));
  }
}
