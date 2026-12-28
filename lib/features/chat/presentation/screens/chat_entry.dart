// Owner: M4. How other features open a chat.
//
// From a marketplace listing (M1):
//
//   import '../../../chat/presentation/screens/chat_entry.dart';
//
//   onPressed: () => openChatWith(context, ref,
//       otherUserId: listing.sellerId, listingId: listing.id),
//
// From a profile or a post (M2): leave listingId out.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/chat_providers.dart';
import 'chat_screen.dart';

/// Opens your chat with [otherUserId] (about [listingId], if given),
/// creating it the first time. Errors show in a SnackBar.
Future<void> openChatWith(
  BuildContext context,
  WidgetRef ref, {
  required String otherUserId,
  String? listingId,
}) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  try {
    final id = await ref
        .read(chatRepositoryProvider)
        .openConversation(otherUserId, listingId: listingId);
    navigator.push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          conversationId: id,
          otherUserId: otherUserId,
          listingId: listingId,
        ),
      ),
    );
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
  }
}
