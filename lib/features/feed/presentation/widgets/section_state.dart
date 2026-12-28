// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../discovery/data/models/hobby.dart';
import '../../../discovery/presentation/providers/discovery_providers.dart';
import '../../data/models/feed_item.dart';

/// The hobby with this id, or null if it is not loaded.
Hobby? hobbyOf(WidgetRef ref, String hobbyId) {
  for (final hobby in ref.watch(hobbiesProvider).value ?? <Hobby>[]) {
    if (hobby.id == hobbyId) return hobby;
  }
  return null;
}

/// Opens a screen above the bottom navigation bar.
void openAboveTabs(BuildContext context, Widget screen) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(builder: (_) => screen),
  );
}

/// A spinner, an error line or the empty line; null when there are items.
Widget? sectionState(
  AsyncValue<List<FeedItem>> value,
  AppLocalizations l10n,
  String empty,
) {
  final items = value.value ?? [];
  if (items.isNotEmpty) return null;
  if (value.isLoading) return const Center(child: CircularProgressIndicator());
  if (value.hasError) return Text(l10n.somethingWentWrong);
  return Text(empty);
}
