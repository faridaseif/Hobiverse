// Owner: M1.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/save_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import '../../providers/saved_listings_provider.dart';
import 'details_helpers.dart';

/// The round back, share and heart buttons on top of the photo.
class PhotoButtons extends ConsumerWidget {
  /// Creates the buttons for [listing].
  const PhotoButtons({super.key, required this.listing});

  final Listing listing;

  // There is no share package yet, so the text goes to the clipboard.
  Future<void> _share(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      final text = '${listing.title} - ${priceText(l10n, listing.price)}';
      await Clipboard.setData(ClipboardData(text: text));
      showMessage(messenger, l10n.copiedToShare);
    } catch (_) {
      showMessage(messenger, l10n.somethingWentWrong);
    }
  }

  // Saves or unsaves, and says so if it fails.
  Future<void> _toggleSaved(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref.read(savedListingsProvider.notifier).toggleSaved(listing.id);
    } catch (e) {
      showMessage(messenger, errorText(l10n, e));
    }
  }

  /// Draws back at the start and the other two at the end.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final saved = ref.watch(savedListingsProvider).value ?? [];

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            _buildRound(
              Icons.arrow_back,
              l10n.back,
              () => Navigator.pop(context),
            ),
            const Spacer(),
            _buildRound(
                Icons.share_outlined, l10n.share, () => _share(context)),
            const SizedBox(width: AppSpacing.sm),
            _buildShadow(
              SaveButton(
                size: DetailsSizes.photoButton,
                isSaved: saved.any((item) => item.id == listing.id),
                onTap: () => _toggleSaved(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // A white circle with an icon.
  Widget _buildRound(IconData icon, String tooltip, VoidCallback onTap) {
    return _buildShadow(
      IconButton(
        style: IconButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.darkBrown,
          padding: EdgeInsets.zero,
        ),
        iconSize: AppSizes.smallIcon,
        tooltip: tooltip,
        icon: Icon(icon),
        onPressed: onTap,
      ),
    );
  }

  // Gives a button its size and a soft shadow.
  Widget _buildShadow(Widget button) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBrown.withValues(alpha: 0.2),
            blurRadius: AppSpacing.sm,
            offset: const Offset(0, AppSpacing.xs / 2),
          ),
        ],
      ),
      child: SizedBox.square(
        dimension: DetailsSizes.photoButton,
        child: button,
      ),
    );
  }
}
