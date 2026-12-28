// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/responsive.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/category_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby_option.dart';
import '../providers/hobby_options_provider.dart';
import '../providers/listings_provider.dart';

/// "Categories": a sideways row of seven hobby tiles and "More".
class CategorySection extends ConsumerWidget {
  /// Creates the section.
  const CategorySection({super.key});

  static const _shown = 7;

  // Filters by the hobby; tapping the selected one again shows all.
  Future<void> _select(WidgetRef ref, String id) async {
    final listings = ref.read(listingsProvider.notifier);
    try {
      await listings.setHobby(listings.hobbyId == id ? null : id);
    } catch (_) {
      // The listings area shows the error.
    }
  }

  // Every hobby, in a bottom sheet.
  void _showAll(BuildContext context, WidgetRef ref, List<HobbyOption> all) {
    final selectedId = ref.read(listingsProvider.notifier).hobbyId;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: _grid([
          for (final hobby in all)
            _tile(sheetContext, hobby, selectedId, () {
              Navigator.pop(sheetContext);
              _select(ref, hobby.id);
            }),
        ]),
      ),
    );
  }

  // One hobby with its photo.
  Widget _tile(
    BuildContext context,
    HobbyOption hobby,
    String? selectedId,
    VoidCallback onTap,
  ) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return CategoryTile(
      label: isArabic ? hobby.nameAr : hobby.nameEn,
      imagePath: 'assets/images/hobbies/${hobby.slug}.jpg',
      hobbySlug: hobby.slug,
      selected: hobby.id == selectedId,
      onTap: onTap,
    );
  }

  // One row of large tiles that scrolls sideways.
  Widget _row(List<Widget> tiles) {
    return SizedBox(
      height: AppSizes.categoryRowHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tiles.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: SizedBox(
            width: AppSizes.categoryTileWidth,
            child: tiles[index],
          ),
        ),
      ),
    );
  }

  // A grid that is as tall as its tiles (for the sheet).
  Widget _grid(List<Widget> tiles) {
    return LayoutBuilder(
        builder: (context, box) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columnsFor(
                    box.maxWidth, AppSizes.categoryTileWidth,
                    least: 4),
                childAspectRatio: AppSizes.categoryTileRatio,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
              ),
              itemCount: tiles.length,
              itemBuilder: (context, index) => tiles[index],
            ));
  }

  /// Draws the title and the scrolling row.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final all = ref.watch(hobbyOptionsProvider).value ?? [];
    ref.watch(listingsProvider); // rebuild when the selection changes
    final selectedId = ref.read(listingsProvider.notifier).hobbyId;

    final shown = all.take(_shown).toList();
    // A hobby picked from "More" takes the last place, so it stays visible.
    for (final hobby in all.skip(_shown)) {
      if (hobby.id == selectedId) shown.last = hobby;
    }

    return Column(
      children: [
        SectionHeader(
          title: l10n.categories,
          trailing: TextButton(
            onPressed: () => _showAll(context, ref, all),
            child: Text(l10n.seeAll),
          ),
        ),
        _row([
          for (final hobby in shown)
            _tile(context, hobby, selectedId, () => _select(ref, hobby.id)),
          if (all.isNotEmpty)
            CategoryTile(
              label: l10n.moreCategories,
              icon: Icons.more_horiz,
              onTap: () => _showAll(context, ref, all),
            ),
        ]),
      ],
    );
  }
}
