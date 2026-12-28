import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../config/locale_provider.dart';

/// Switches the app between English and Arabic. The label is the language you
/// would switch to, written in that language.
class LanguageButton extends ConsumerWidget {
  /// Creates the button.
  const LanguageButton({super.key});

  /// Draws the icon and the other language's name.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = Localizations.localeOf(context).languageCode;
    return TextButton.icon(
      icon: const Icon(Icons.translate),
      label: Text(AppLocalizations.of(context)!.otherLanguage),
      onPressed: () => ref.read(localeProvider.notifier).toggle(code),
    );
  }
}
