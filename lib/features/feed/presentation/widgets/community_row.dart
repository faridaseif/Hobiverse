// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/category_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/data/models/hobby.dart';

/// "Your communities": a hobby photo tile for each of your hobbies.
class CommunityRow extends StatelessWidget {
  /// Creates the row. [onOpen] opens the communities for a hobby.
  const CommunityRow({super.key, required this.hobbies, required this.onOpen});

  final List<Hobby> hobbies;
  final ValueChanged<Hobby> onOpen;

  /// Draws the header and the tiles.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.feedCommunities),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: AppSizes.categoryRowHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: hobbies.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: SizedBox(
                width: AppSizes.categoryTileWidth,
                child: CategoryTile(
                  label: hobbies[index].name(isArabic),
                  imagePath: hobbies[index].imagePath,
                  hobbySlug: hobbies[index].slug,
                  onTap: () => onOpen(hobbies[index]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
