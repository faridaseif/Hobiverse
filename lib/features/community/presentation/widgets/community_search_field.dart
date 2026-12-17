// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';

/// The fully rounded search field, styled like the marketplace one.
/// Searches as you type.
class CommunitySearchField extends StatefulWidget {
  /// Creates the field. [initialText] is the search already applied.
  const CommunitySearchField({
    super.key,
    required this.initialText,
    required this.onSearch,
  });

  final String initialText;
  final ValueChanged<String> onSearch;

  /// Creates the state that holds the typed text.
  @override
  State<CommunitySearchField> createState() => _CommunitySearchFieldState();
}

class _CommunitySearchFieldState extends State<CommunitySearchField> {
  late final _controller = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Searches and shows or hides the clear button.
  void _changed(String text) {
    setState(() {});
    widget.onSearch(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: const BorderSide(color: Colors.transparent),
    );

    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onChanged: _changed,
      decoration: InputDecoration(
        hintText: l10n.communitySearchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.clearSearch,
                onPressed: () {
                  _controller.clear();
                  _changed('');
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
