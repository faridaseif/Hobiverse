// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby.dart';
import '../../data/models/hobby_guide.dart';
import '../providers/discovery_providers.dart';
import '../widgets/guide_info_row.dart';
import '../widgets/guide_sections.dart';
import 'starter_kit_screen.dart';

/// One hobby's beginner guide: level, cost, first steps and what you need.
class HobbyGuideScreen extends ConsumerWidget {
  /// Creates the screen for [hobby].
  const HobbyGuideScreen({super.key, required this.hobby});

  final Hobby hobby;

  // Opens the starter kit builder with this hobby already picked.
  void _openKit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StarterKitScreen(initialHobbyId: hobby.id),
      ),
    );
  }

  // Closes the discovery screens and opens the Communities tab.
  void _openCommunity(BuildContext context) {
    final router = GoRouter.of(context);
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    router.go(Routes.communities);
  }

  // The photo, then the guide's sections.
  Widget _buildGuide(BuildContext context, HobbyGuide guide) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const gap = SizedBox(height: AppSpacing.lg);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: SizedBox(
            height: AppSizes.bannerHeight,
            child: Hero(
              tag: 'guide-${hobby.id}',
              child: HobbyImage(path: hobby.imagePath, hobbySlug: hobby.slug),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          guide.title(isArabic),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        GuideInfoRow(guide: guide),
        gap,
        SectionHeader(title: l10n.guideFirstSteps),
        const SizedBox(height: AppSpacing.sm),
        FirstStepsList(steps: guide.steps(isArabic)),
        gap,
        SectionHeader(title: l10n.guideWhatYouNeed),
        const SizedBox(height: AppSpacing.sm),
        StarterItemsList(items: guide.starterItems),
        gap,
        AppButton(
          label: l10n.buildStarterKit,
          icon: Icons.shopping_bag_outlined,
          onPressed: () => _openKit(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, AppSizes.buttonHeight),
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.groups_outlined),
          label: Text(l10n.visitCommunity),
          onPressed: () => _openCommunity(context),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final guide = ref.watch(hobbyGuideProvider(hobby.id));

    Widget body;
    if (guide.hasError && !guide.isLoading) {
      body = ErrorState(
        onRetry: () => ref.invalidate(hobbyGuideProvider(hobby.id)),
      );
    } else if (!guide.hasValue) {
      body = const LoadingState();
    } else if (guide.value == null) {
      body = EmptyState(icon: Icons.menu_book, message: l10n.noGuideYet);
    } else {
      body = _buildGuide(context, guide.value!);
    }

    return Scaffold(
      appBar: AppBar(title: Text(hobby.name(isArabic))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: body,
        ),
      ),
    );
  }
}
