// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/community_session_provider.dart';
import '../screens/community_member_screen.dart';
import 'follow_button.dart';
import 'person_avatar.dart';

/// A row for a person in a list: avatar, name, and Follow (or "You").
/// Tapping it opens their community page.
class PersonRow extends ConsumerWidget {
  /// Creates the row for the person with [userId].
  const PersonRow({super.key, required this.userId});

  final String userId;

  /// Draws the row.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final name = ref.watch(memberNameProvider(userId));
    final isMe = userId == ref.watch(communityCurrentUserProvider);

    return ListTile(
      leading: PersonAvatar(userId: userId, name: name),
      title: Text(name),
      trailing: isMe ? Text(l10n.you) : FollowButton(userId: userId),
      onTap: () => openMemberPage(context, userId),
    );
  }
}
