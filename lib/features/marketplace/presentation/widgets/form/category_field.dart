// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/category_tile.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../providers/hobby_options_provider.dart';
import 'form_section.dart';

/// A sideways row of hobby tiles; one must be picked.
class CategoryField extends ConsumerStatefulWidget {
  /// Creates the field.
  const CategoryField({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  final String? selectedId;
  final ValueChanged<String> onSelected;

  /// Creates the state that holds the row's scroll position.
  @override
  ConsumerState<CategoryField> createState() => _CategoryFieldState();
}

class _CategoryFieldState extends ConsumerState<CategoryField> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// Draws the tiles, or a spinner or retry while hobbies are not loaded.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final options = ref.watch(hobbyOptionsProvider);
    final hobbies = options.value;
    if (options.hasError && !options.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(hobbyOptionsProvider));
    }
    if (hobbies == null) return const LoadingState();

    // When editing, start with the listing's hobby in view.
    final index = hobbies.indexWhere((h) => h.id == widget.selectedId);
    _scroll ??= ScrollController(
      initialScrollOffset: index < 1
          ? 0
          : (index - 1) * (AppSizes.categoryTileWidth + AppSpacing.sm),
    );

    return FormField<String>(
      initialValue: widget.selectedId,
      validator: (_) =>
          widget.selectedId == null ? l10n.categoryRequired : null,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                for (final hobby in hobbies)
                  SizedBox(
                    width: AppSizes.categoryTileWidth,
                    height: AppSizes.categoryRowHeight,
                    child: CategoryTile(
                      label: isArabic ? hobby.nameAr : hobby.nameEn,
                      imagePath: 'assets/images/hobbies/${hobby.slug}.jpg',
                      hobbySlug: hobby.slug,
                      selected: hobby.id == widget.selectedId,
                      onTap: () {
                        widget.onSelected(hobby.id);
                        field.didChange(hobby.id);
                      },
                    ),
                  ),
              ],
            ),
          ),
          FieldError(field.errorText),
        ],
      ),
    );
  }
}
