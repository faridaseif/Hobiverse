// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/responsive.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/data/models/hobby.dart';
import '../../../discovery/presentation/providers/discovery_providers.dart';
import '../providers/my_hobbies_provider.dart';
import '../widgets/hobby_pick_tile.dart';

/// "What do you love?": pick hobbies from a grid of photos.
/// Used after sign-up and from the feed's "Edit my hobbies" button.
class OnboardingScreen extends ConsumerStatefulWidget {
  /// Creates the screen. [onDone] runs after Skip or Next; without it the
  /// screen simply closes (for example when opened with Navigator.push).
  const OnboardingScreen({super.key, this.onDone});

  final VoidCallback? onDone;

  /// Creates the state that remembers the picked hobbies.
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final Set<String> _picked = {};
  bool _loadedSaved = false;
  bool _saving = false;

  // Starts with the hobbies the user already picked, once they load.
  void _loadSavedOnce() {
    if (_loadedSaved) return;
    final saved = ref.read(myHobbiesProvider).value;
    if (saved == null) return;
    _loadedSaved = true;
    _picked.addAll(saved);
  }

  // Picks or unpicks a hobby.
  void _toggle(String hobbyId) {
    setState(() {
      if (!_picked.remove(hobbyId)) _picked.add(hobbyId);
    });
  }

  // Leaves the screen.
  void _finish() {
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      Navigator.of(context).pop();
    }
  }

  // Saves the choices, then leaves; on failure says so and stays.
  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      await ref.read(myHobbiesProvider.notifier).save(_picked.toList());
      messenger.showSnackBar(SnackBar(content: Text(l10n.onboardingSaved)));
      if (mounted) _finish();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // The grid of hobbies, or the loading, error or empty state.
  Widget _buildGrid(AppLocalizations l10n) {
    final hobbies = ref.watch(hobbiesProvider);
    if (hobbies.hasError && !hobbies.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(hobbiesProvider));
    }
    final items = hobbies.value;
    if (items == null) return const LoadingState();
    if (items.isEmpty) return EmptyState(message: l10n.noHobbies);

    return LayoutBuilder(
        builder: (context, box) => GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columnsFor(
                    box.maxWidth, AppSizes.categoryTileWidth,
                    least: 3),
                childAspectRatio: AppSizes.categoryTileRatio,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final Hobby hobby = items[index];
                return HobbyPickTile(
                  key: ValueKey(hobby.id),
                  hobby: hobby,
                  selected: _picked.contains(hobby.id),
                  onTap: () => _toggle(hobby.id),
                );
              },
            ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    ref.watch(myHobbiesProvider); // rebuild when the saved hobbies load
    _loadSavedOnce();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.onboardingTitle, style: text.headlineMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(l10n.onboardingSubtitle, style: text.bodyMedium),
                    ],
                  ),
                ),
                Expanded(child: _buildGrid(l10n)),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Text(
                        l10n.onboardingSelected(_picked.length),
                        style: text.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          TextButton(
                            onPressed: _saving ? null : _finish,
                            child: Text(l10n.onboardingSkip),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              label: l10n.onboardingNext,
                              icon: Icons.arrow_forward,
                              isLoading: _saving,
                              onPressed: _picked.isEmpty ? null : _save,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
