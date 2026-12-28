// Owner: M4.
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/message.dart';
import 'chat_photo.dart';
import 'chat_time.dart';

/// One message: terracotta on the end side if it's yours, a white card on
/// the start side if it's theirs. The sides flip in Arabic.
class MessageBubble extends StatelessWidget {
  /// Creates the bubble. [isMine] is true for messages you sent.
  const MessageBubble({super.key, required this.message, required this.isMine});

  final Message message;
  final bool isMine;

  /// Draws the photo or text with the time under it.
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final background =
        isMine ? AppColors.terracottaDark : colors.surfaceContainerLowest;
    final foreground = isMine ? AppColors.white : colors.onSurface;
    const corner = Radius.circular(AppRadius.lg);
    const tail = Radius.circular(AppRadius.sm);

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadiusDirectional.only(
              topStart: corner,
              topEnd: corner,
              bottomStart: isMine ? corner : tail,
              bottomEnd: isMine ? tail : corner,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (message.imagePath != null)
                ChatPhoto(path: message.imagePath!),
              if (message.body.isNotEmpty)
                Text(
                  message.body,
                  // Arabic reads right to left and English left to right,
                  // whatever language the app is in.
                  textDirection: intl.Bidi.detectRtlDirectionality(message.body)
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: text.bodyLarge?.copyWith(color: foreground),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                chatTime(message.createdAt, l10n.localeName),
                style: text.bodySmall?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
