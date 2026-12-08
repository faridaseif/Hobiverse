// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../providers/deal_providers.dart';
import 'person_avatar.dart';

/// Asks "Who got it?". Returns the person's id, '' for someone outside
/// Hobiverse, or null if the sheet was closed.
Future<String?> showBuyerSheet(BuildContext context, String listingId) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => BuyerSheet(listingId: listingId),
  );
}

/// The people to choose from, with "Someone outside Hobiverse" at the end.
class BuyerSheet extends ConsumerWidget {
  /// Creates the sheet.
  const BuyerSheet({super.key, required this.listingId});

  final String listingId;

  /// Draws the title and the choices. A long list scrolls.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SectionHeader(title: l10n.whoGotIt),
            Flexible(child: _buildPeople(context, ref)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.person_off)),
              title: Text(l10n.outsideHobiverse),
              onTap: () => Navigator.pop(context, ''),
            ),
          ],
        ),
      ),
    );
  }

  // Loading, error, empty or the list.
  Widget _buildPeople(BuildContext context, WidgetRef ref) {
    final people = ref.watch(buyerCandidatesProvider(listingId));
    if (people.isLoading && !people.hasValue) return const LoadingState();
    if (people.hasError) {
      return ErrorState(
        onRetry: () => ref.invalidate(buyerCandidatesProvider(listingId)),
      );
    }
    final items = people.value ?? [];
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(AppLocalizations.of(context)!.noOneAsked),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      itemBuilder: (context, index) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: PersonAvatar(
          name: items[index].name,
          avatarUrl: items[index].avatarUrl,
        ),
        title: Text(items[index].name),
        onTap: () => Navigator.pop(context, items[index].id),
      ),
    );
  }
}
