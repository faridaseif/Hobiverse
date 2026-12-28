// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../data/models/translated_text.dart';
import '../../data/repositories/ai_repository.dart';
import '../../data/repositories/mock_ai_repository.dart';
import '../../data/repositories/supabase_ai_repository.dart';

/// The AI repository: fixed answers in mock mode, else the Edge Function.
final aiRepositoryProvider = Provider<AiRepository>((ref) {
  if (useMockData) return MockAiRepository();
  return SupabaseAiRepository(ref.watch(supabaseProvider));
});

/// The translation of one text and whether it is on the screen.
class TranslationState {
  /// Creates the state. Nothing is translated at first.
  const TranslationState({
    this.text,
    this.original = '',
    this.language = '',
    this.isShown = false,
    this.isLoading = false,
  });

  final TranslatedText? text;
  final String original; // what was translated, to notice an edit
  final String language;
  final bool isShown;
  final bool isLoading;

  /// True when [text] is the translation of [original] into [language].
  bool fits(String original, String language) =>
      text != null && this.original == original && this.language == language;
}

/// One translation per content, kept while the app is open, so opening a post
/// again doesn't ask the server again.
final translationProvider = NotifierProvider.family<TranslationNotifier,
    TranslationState, (TranslatedContent, String)>(TranslationNotifier.new);

/// Translates one text and switches between it and the original.
class TranslationNotifier extends Notifier<TranslationState> {
  /// Remembers which content this is: its type and id.
  TranslationNotifier(this.content);

  final (TranslatedContent, String) content;

  /// Starts with the original.
  @override
  TranslationState build() => const TranslationState();

  // A copy that shows or hides what was translated already.
  TranslationState _shown(bool isShown) => TranslationState(
        text: state.text,
        original: state.original,
        language: state.language,
        isShown: isShown,
      );

  /// Shows the translation into [language], or the original again.
  /// Errors are rethrown so the screen can explain them.
  Future<void> toggle(String original, String language) async {
    if (state.isLoading) return;
    if (state.fits(original, language)) {
      state = _shown(!state.isShown);
      return;
    }
    state = const TranslationState(isLoading: true);
    try {
      final text = await ref
          .read(aiRepositoryProvider)
          .translate(content.$1, content.$2, language);
      state = TranslationState(
        text: text,
        original: original,
        language: language,
        isShown: true,
      );
    } catch (_) {
      state = const TranslationState();
      rethrow;
    }
  }
}
