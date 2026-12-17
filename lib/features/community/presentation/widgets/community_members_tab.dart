// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/community_details_provider.dart';
import 'person_row.dart';

/// The Members tab: one row per member with a Follow button
/// ("You" next to yourself). Tapping a row opens their page.
class CommunityMembersTab extends ConsumerWidget {
  /// Creates the tab for the community of [hobbyId].
  const CommunityMembersTab({super.key, required this.hobbyId});

  final String hobbyId;

  /// Draws the list, or the loading, error or empty state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final members = ref.watch(communityMembersProvider(hobbyId));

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
      itemBuilder: (context, index) =>
          PersonRow(key: ValueKey(ids[index]), userId: ids[index]),
    );
  }
}
