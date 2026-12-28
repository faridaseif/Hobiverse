// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../profile/presentation/providers/profile_providers.dart';
import '../../providers/deal_providers.dart';
import '../details/details_helpers.dart';
import 'person_avatar.dart';

/// Opens the review form. Returns true if the review was saved.
Future<bool> showReviewSheet(
  BuildContext context, {
  required PendingReview deal,
  required String listingId,
  required String name,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => ReviewSheet(deal: deal, listingId: listingId, name: name),
  );
  return sent ?? false;
}

/// The other person, five stars, a comment and "Submit review".
class ReviewSheet extends ConsumerStatefulWidget {
  /// Creates the form. [listingId] is the listing whose button opened it.
  const ReviewSheet({
    super.key,
    required this.deal,
    required this.listingId,
    required this.name,
  });

  final PendingReview deal;
  final String listingId;
  final String name;

  /// Creates the state with the stars and the comment.
  @override
  ConsumerState<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<ReviewSheet> {
  final _comment = TextEditingController();
  int _rating = 0;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  // Saves the review and closes. An error stays visible in the sheet.
  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(pendingReviewProvider(widget.listingId).notifier)
          .submit(widget.deal, _rating, _comment.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = errorText(l10n, e);
      });
    }
  }

  /// Draws the form above the keyboard.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: PersonAvatar(
                  name: widget.name,
                  avatarUrl: ref.watch(
                    userPhotoProvider(widget.deal.partnerId),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              _buildStars(l10n),
              TextField(
                controller: _comment,
                maxLength: 300,
                maxLines: 3,
                decoration: InputDecoration(hintText: l10n.reviewComment),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.submitReview,
                isLoading: _sending,
                onPressed: _rating == 0 ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Five stars. Tapping one fills it and the ones before it.
  Widget _buildStars(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              tooltip: l10n.starCount(i),
              iconSize: AppSizes.roundButton,
              icon: Icon(
                i <= _rating ? Icons.star : Icons.star_border,
                color: i <= _rating ? AppColors.sand : mutedColor(context),
              ),
              onPressed: () => setState(() => _rating = i),
            ),
        ],
      ),
    );
  }
}
