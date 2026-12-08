// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/listings_provider.dart';

/// The fully rounded search field.
class SearchBarRow extends ConsumerStatefulWidget {
  /// Creates the search field.
  const SearchBarRow({super.key});

  /// Creates the state that holds the typed text.
  @override
  ConsumerState<SearchBarRow> createState() => _SearchBarRowState();
}

class _SearchBarRowState extends ConsumerState<SearchBarRow> {
  final _controller = TextEditingController();
  String _searched = ''; // the text the listings are showing

  @override
  void initState() {
    super.initState();
    _searched = ref.read(listingsProvider.notifier).searchText;
    _controller.text = _searched;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Searches for the text and keeps the other filters.
  Future<void> _search(String text) async {
    try {
      await ref.read(listingsProvider.notifier).setSearch(text);
    } catch (_) {
      // The listings area shows the error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: const BorderSide(color: Colors.transparent),
    );

    // "Clear filters" also clears the search, so update the field to match.
    // Text that was typed but not searched yet is left alone.
    ref.listen(listingsProvider, (previous, next) {
      final text = ref.read(listingsProvider.notifier).searchText;
      if (text == _searched) return;
      _searched = text;
      _controller.text = text;
    });

    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onSubmitted: _search,
      onChanged: (_) => setState(() {}), // shows or hides the clear button
      decoration: InputDecoration(
        hintText: l10n.searchListings,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.clearSearch,
                onPressed: () {
                  setState(_controller.clear);
                  _search('');
                },
              ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.terracotta),
        ),
      ),
    );
  }
}
