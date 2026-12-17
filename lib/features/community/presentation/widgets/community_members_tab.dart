// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/community_details_provider.dart';
import '../providers/community_session_provider.dart';
import 'person_avatar.dart';

/// The Members tab: one row per member, with "You" next to yourself.
class CommunityMembersTab extends ConsumerWidget {
  /// Creates the tab for the community of [hobbyId].
  const CommunityMembersTab({super.key, required this.hobbyId});

  final String hobbyId;

  /// Draws the list, or the loading, error or empty state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final members = ref.watch(communityMembersProvider(hobbyId));
    final me = ref.watch(communityCurrentUserProvider);

    if (members.hasError && !members.isLoading) {
      return ErrorState(
        onRetry: () => ref.invalidate(communityMembersProvider(hobbyId)),
      );
    }
    final ids = members.value;
    if (ids == null) return const LoadingState();
    if (ids.isEmpty) {
      return EmptyState(
        icon: Icons.groups_outlined,
        message: l10n.communityNoMembers,
      );
    }

    return ListView.builder(
      itemCount: ids.length,
      itemBuilder: (context, index) {
        final name = communityUserName(ids[index]);
        return ListTile(
          key: ValueKey(ids[index]),
          leading: PersonAvatar(name: name),
          title: Text(name),
          trailing: ids[index] == me ? Text(l10n.you) : null,
        );
      },
    );
  }
}
