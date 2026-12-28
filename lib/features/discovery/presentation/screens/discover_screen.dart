// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/pill_switcher.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby.dart';
import '../../data/models/hobby_guide.dart';
import '../providers/discovery_providers.dart';
import '../widgets/guide_card.dart';
import 'hobby_guide_screen.dart';

/// "Discover a hobby": every beginner guide, filtered by level.
class DiscoverScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const DiscoverScreen({super.key});

  /// Creates the state that remembers the level filter.
  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  int _level = 0; // 0 is all levels, then 1 (easy) to 3 (hard)

  // Loads everything again.
  Future<void> _refresh() async {
    ref.invalidate(hobbiesProvider);
    ref.invalidate(guidesProvider);
    try {
      await ref.read(guidesProvider.future);
    } catch (_) {
      // The error state is shown instead.
    }
  }

  // Opens one guide.
  void _open(Hobby hobby) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HobbyGuideScreen(hobby: hobby)),
    );
  }

  // The list of guide cards, or the loading, error or empty state.
  Widget _buildList(AppLocalizations l10n) {
    final hobbies = ref.watch(hobbiesProvider);
    final guides = ref.watch(guidesProvider);
    if ((hobbies.hasError && !hobbies.isLoading) ||
        (guides.hasError && !guides.isLoading)) {
      return ErrorState(onRetry: _refresh);
    }
    final hobbyList = hobbies.value;
    final guideList = guides.value;
    if (hobbyList == null || guideList == null) return const LoadingState();

    // Each guide with its hobby, at the picked level.
    final shown = <(Hobby, HobbyGuide)>[];
    for (final guide in guideList) {
      if (_level != 0 && guide.difficulty != _level) continue;
      for (final hobby in hobbyList) {
        if (hobby.id == guide.hobbyId) shown.add((hobby, guide));
      }
    }
    if (shown.isEmpty) {
      return EmptyState(icon: Icons.explore_outlined, message: l10n.noGuides);
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: shown.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: GuideCard(
          key: ValueKey(shown[index].$2.id),
          hobby: shown[index].$1,
          guide: shown[index].$2,
          onTap: () => _open(shown[index].$1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.discoverSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PillSwitcher(
                      labels: [
                        l10n.allHobbies,
                        l10n.difficultyEasy,
                        l10n.difficultyMedium,
                        l10n.difficultyHard,
                      ],
                      selectedIndex: _level,
                      onSelected: (index) => setState(() => _level = index),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: _buildList(l10n),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
