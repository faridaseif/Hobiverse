// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/post.dart';
import '../providers/community_session_provider.dart';
import 'community_sizes.dart';
import 'post_photo.dart';

/// The row of picked photos (up to [maxPhotos]) with an add button.
class PostPhotosField extends ConsumerWidget {
  /// Creates the field for the file paths in [photos].
  const PostPhotosField({
    super.key,
    required this.photos,
    required this.onChanged,
    this.maxPhotos = Post.maxPhotos,
  });

  final List<String> photos;
  final ValueChanged<List<String>> onChanged;
  final int maxPhotos; // events allow one photo

  // Asks "Camera or Gallery?", then adds the compressed photos.
  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.camera),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.gallery),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final room = maxPhotos - photos.length;
      final picked = await ref.read(photoPickerProvider).pick(source, room);
      if (picked.isNotEmpty) onChanged([...photos, ...picked.take(room)]);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.photoFailed)));
    }
  }

  /// Draws the photos, then the add button while there is room.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: CommunitySizes.formPhoto,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < photos.length; i++) _buildPhoto(l10n, i),
              if (photos.length < maxPhotos)
                Material(
                  color: AppColors.sand.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => _add(context, ref),
                    child: SizedBox.square(
                      dimension: CommunitySizes.formPhoto,
                      child: Tooltip(
                        message: l10n.addPhotos,
                        child: const Icon(
                          Icons.add_a_photo_outlined,
                          color: AppColors.terracotta,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (maxPhotos > 1) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.communityPhotoLimit(maxPhotos),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  // One picked photo with a round remove button in its corner.
  Widget _buildPhoto(AppLocalizations l10n, int index) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox.square(
          dimension: CommunitySizes.formPhoto,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PostPhoto(source: photos[index]),
              PositionedDirectional(
                top: 0,
                end: 0,
                child: IconButton(
                  tooltip: l10n.removePhoto,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.darkBrown,
                    foregroundColor: AppColors.white,
                  ),
                  iconSize: AppSizes.smallIcon,
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged([...photos]..removeAt(index)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
