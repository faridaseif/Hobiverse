// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/comment.dart';

/// The text field at the bottom of a post, with "Replying to …" above it.
class CommentComposer extends StatefulWidget {
  /// Creates the composer. [onSend] returns true when the comment was saved.
  const CommentComposer({
    super.key,
    required this.hint,
    required this.onSend,
    this.replyingTo,
    this.onCancelReply,
  });

  final String hint;
  final Future<bool> Function(String text) onSend;
  final String? replyingTo; // the name of the person you reply to
  final VoidCallback? onCancelReply;

  /// Creates the state that holds the typed text.
  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Sends the text and clears the field if it was saved.
  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final saved = await widget.onSend(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (saved) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.replyingTo != null)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.communityReplyingTo(widget.replyingTo!),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.communityCancelReply,
                      icon: const Icon(Icons.close, size: AppSizes.smallIcon),
                      onPressed: widget.onCancelReply,
                    ),
                  ],
                ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: Comment.maxBody,
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        fillColor: theme.colorScheme.surface,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    tooltip: l10n.communitySend,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.terracottaDark,
                      foregroundColor: AppColors.white,
                    ),
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: AppSizes.spinner,
                            child: CircularProgressIndicator(
                              strokeWidth: AppSizes.spinnerStroke,
                            ),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
