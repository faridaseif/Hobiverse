// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/form_photo.dart';
import '../../providers/marketplace_repository_provider.dart';
import '../../providers/photo_picker_provider.dart';
import 'form_section.dart';
import 'photo_tiles.dart';

/// The row of up to five photos. At least one is required.
class PhotosField extends ConsumerWidget {
  /// Creates the field for [photos].
  const PhotosField({
    super.key,
    required this.photos,
    required this.onAdd,
    required this.onRemove,
  });

  final List<FormPhoto> photos;
  final void Function(List<String> paths) onAdd;
  final void Function(FormPhoto photo) onRemove;

  // Asks "Camera or Gallery?", then adds what the user picks.
  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    FormFieldState<int> field,
  ) async {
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
      final paths = await ref
          .read(photoPickerProvider)
          .pick(source, FormSizes.maxPhotos - photos.length);
      if (paths.isEmpty || !field.mounted) return;
      onAdd(paths);
      field.didChange(photos.length);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.photoFailed)));
    }
  }

  /// Draws the slots and the "add a photo" error.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(marketplaceRepositoryProvider);

    return FormField<int>(
      initialValue: photos.length,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) => photos.isEmpty ? l10n.photoRequired : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                if (photos.length < FormSizes.maxPhotos)
                  AddPhotoTile(onTap: () => _add(context, ref, field)),
                for (final photo in photos)
                  PhotoTile(
                    key: ObjectKey(photo),
                    source: photo.image == null
                        ? photo.path
                        : repository.getImageUrl(photo.path),
                    isCover: photo == photos.first,
                    onRemove: () {
                      onRemove(photo);
                      field.didChange(photos.length);
                    },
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
