// Owner: M4.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// The text box and send button at the bottom of a chat.
class MessageInput extends StatefulWidget {
  /// Creates the input. [onSend] gets the text; it should throw on failure
  /// so the text stays in the box. [onPhoto] picks and sends a photo.
  const MessageInput({
    super.key,
    required this.onSend,
    required this.onPhoto,
  });

  final Future<void> Function(String text) onSend;
  final Future<void> Function() onPhoto;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final _controller = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Sends the text and empties the box. Empty text is ignored.
  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    try {
      await widget.onSend(text);
      _controller.clear();
    } catch (_) {
      // The chat screen shows the error; the text stays to try again.
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  // Sends a photo; both buttons wait until it is uploaded.
  Future<void> _photo() async {
    setState(() => _isSending = true);
    try {
      await widget.onPhoto();
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  /// Draws the photo button, the box and the round send button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.sendPhoto,
              onPressed: _isSending ? null : _photo,
              icon: const Icon(Icons.add_a_photo_outlined),
            ),
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                maxLength: 4000,
                buildCounter: (context,
                        {required currentLength,
                        required isFocused,
                        maxLength}) =>
                    null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(hintText: l10n.typeMessage),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: l10n.sendMessage,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.terracottaDark,
                foregroundColor: AppColors.white,
              ),
              onPressed: _isSending ? null : _send,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
