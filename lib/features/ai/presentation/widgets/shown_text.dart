// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/ai_exception.dart';
import '../../data/models/translated_text.dart';
import '../providers/ai_providers.dart';

/// What to tell someone when an AI request fails.
String aiErrorText(AppLocalizations l10n, Object error) {
  if (error is AiException) {
    switch (error.error) {
      case AiError.limit:
        return l10n.aiLimit;
      case AiError.refused:
        return l10n.aiRefused;
      case AiError.notFound:
        return l10n.aiNotFound;
      case AiError.unavailable:
        return l10n.aiUnavailable;
    }
  }
  return l10n.somethingWentWrong;
}

/// True when [text] is mostly in the other language's letters, so a
/// translation into [language] ('ar' or 'en') makes sense.
bool needsTranslation(String text, String language) {
  final arabic = RegExp(r'[\u0621-\u064A]').allMatches(text).length;
  final latin = RegExp(r'[A-Za-z]').allMatches(text).length;
  if (arabic + latin == 0) return false;
  return language == 'ar' ? latin > arabic : arabic > latin;
}

/// The title and text to show, and the button that switches them.
class ShownText {
  /// Creates the texts.
  ShownText({
    required this.title,
    required this.body,
    this.label,
    this.onPressed,
  });

  final String title;
  final String body;
  final String? label; // "See translation"; null when it isn't needed
  final VoidCallback? onPressed; // null while translating

  /// The original, or its translation once the reader asked for it.
  static ShownText of(
    BuildContext context,
    WidgetRef ref, {
    required TranslatedContent type,
    required String id,
    String title = '',
    required String body,
  }) {
    final original = '$title\n$body';
    final language = Localizations.localeOf(context).languageCode;
    if (!needsTranslation(original, language)) {
      return ShownText(title: title, body: body);
    }
    final l10n = AppLocalizations.of(context)!;
    final provider = translationProvider((type, id));
    final state = ref.watch(provider);
    final text =
        state.isShown && state.fits(original, language) ? state.text : null;

    // Asks for the translation; a failure leaves the original in place.
    Future<void> toggle() async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(provider.notifier).toggle(original, language);
      } catch (error) {
        messenger.showSnackBar(
          SnackBar(content: Text(aiErrorText(l10n, error))),
        );
      }
    }

    String label = l10n.seeTranslation;
    if (state.isLoading) label = l10n.translating;
    if (text != null) label = l10n.seeOriginal;
    return ShownText(
      title: text == null || title.isEmpty ? title : text.title,
      body: text == null || body.isEmpty ? body : text.body,
      label: label,
      onPressed: state.isLoading ? null : toggle,
    );
  }
}

/// "See translation" or "See original". Draws nothing when not needed.
class TranslateButton extends StatelessWidget {
  /// Creates the button for [shown]. [color] is for colored backgrounds.
  const TranslateButton({super.key, required this.shown, this.color});

  final ShownText shown;
  final Color? color;

  /// Draws a small text button.
  @override
  Widget build(BuildContext context) {
    if (shown.label == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: color,
          disabledForegroundColor: color,
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
        ),
        onPressed: shown.onPressed,
        icon: const Icon(Icons.translate, size: AppSizes.smallIcon),
        label: Text(shown.label!),
      ),
    );
  }
}
