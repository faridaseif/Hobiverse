// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/chat_providers.dart';

/// A photo in a chat bubble. Tapping it shows the whole photo, with zoom.
/// Chat photos are private, so it first asks for a temporary link.
class ChatPhoto extends ConsumerWidget {
  /// Creates the photo from its path in the chat-images bucket.
  const ChatPhoto({super.key, required this.path});

  final String path;

  // Opens the uncropped photo over the chat.
  void _open(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        child: Stack(
          children: [
            InteractiveViewer(
              child: HobbyImage(path: url, hobbySlug: '', fit: BoxFit.contain),
            ),
            const PositionedDirectional(top: 0, end: 0, child: CloseButton()),
          ],
        ),
      ),
    );
  }

  /// Draws the photo, a spinner while the link loads, or a broken-photo icon.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = ref.watch(chatPhotoLinkProvider(path));
    final url = link.value;
    Widget child;
    if (url != null) {
      child = Semantics(
        button: true,
        image: true,
        label: AppLocalizations.of(context)!.chatPhoto,
        child: InkWell(
          onTap: () => _open(context, url),
          child: HobbyImage(path: url, hobbySlug: ''),
        ),
      );
    } else if (link.hasError) {
      child = Center(
        child: IconButton(
          tooltip: AppLocalizations.of(context)!.tryAgain,
          icon: const Icon(Icons.broken_image_outlined),
          onPressed: () => ref.invalidate(chatPhotoLinkProvider(path)),
        ),
      );
    } else {
      child = const Center(child: CircularProgressIndicator());
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox.square(dimension: AppSizes.chatPhoto, child: child),
    );
  }
}
