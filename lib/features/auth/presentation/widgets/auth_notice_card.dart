// Owner: M4.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/repositories/auth_repository.dart';

/// Explains above the login form why the person is here: their link was too
/// old, their email is confirmed, or their session ended.
class AuthNoticeCard extends StatelessWidget {
  /// Creates the card. [onNewLink] opens the screen that sends a new link.
  const AuthNoticeCard({
    super.key,
    required this.notice,
    required this.onNewLink,
  });

  final AuthNotice notice;
  final VoidCallback onNewLink;

  // The message for this notice.
  String _text(AppLocalizations l10n) {
    switch (notice) {
      case AuthNotice.linkExpired:
        return l10n.linkExpired;
      case AuthNotice.emailConfirmed:
        return l10n.emailConfirmedLogIn;
      case AuthNotice.sessionExpired:
        return l10n.sessionExpired;
    }
  }

  /// Draws an icon, the message and, for an old link, a button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isGood = notice == AuthNotice.emailConfirmed;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(isGood ? Icons.check_circle_outline : Icons.info_outline),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_text(l10n)),
                  if (notice == AuthNotice.linkExpired)
                    TextButton(
                      onPressed: onNewLink,
                      child: Text(l10n.sendNewLink),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
