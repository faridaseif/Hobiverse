// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/data/models/hobby.dart';

/// A row of club patches that scrolls sideways, with an optional last button.
class CommunityRow extends StatelessWidget {
  /// Creates the row. [onOpen] opens a hobby; [onEdit] adds the edit button.
  const CommunityRow({
    super.key,
    required this.title,
    required this.hobbies,
    required this.onOpen,
    this.onEdit,
  });

  final String title;
  final List<Hobby> hobbies;
  final ValueChanged<Hobby> onOpen;
  final VoidCallback? onEdit;

  // One patch with its name below.
  Widget _tile(BuildContext context, Hobby hobby, bool isArabic) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => onOpen(hobby),
      child: SizedBox(
        width: AppSizes.patchTile,
        child: Column(
          children: [
            HobbyPatch(look: hobbyLook(hobby.slug)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              hobby.name(isArabic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }

  /// Draws the header, with the edit button beside it, and the patches.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          trailing: onEdit == null
              ? null
              : IconButton(
                  tooltip: l10n.feedEditHobbies,
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: onEdit,
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          // Taller when the reader uses large text.
          height:
              MediaQuery.textScalerOf(context).scale(AppSizes.patchRowHeight),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: hobbies.length,
            // The row's own context, so the names follow a switch to dark mode.
            itemBuilder: (_, index) => _tile(context, hobbies[index], isArabic),
          ),
        ),
      ],
    );
  }
}
