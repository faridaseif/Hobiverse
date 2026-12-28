// Owner: M1. The square slots in the form's photo row.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/hobby_image.dart';
import '../../../../../l10n/app_localizations.dart';
import 'form_section.dart';

/// The dashed "+ Add photos" slot.
class AddPhotoTile extends StatelessWidget {
  /// Creates the slot.
  const AddPhotoTile({super.key, required this.onTap});

  final VoidCallback onTap;

  /// Draws a plus and a label inside a dashed border.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomPaint(
      painter: _DashedBorder(),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: SizedBox.square(
          dimension: FormSizes.photo,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, color: AppColors.terracotta),
              // Shrinks instead of overflowing with large text.
              Flexible(
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppLocalizations.of(context)!.addPhotos,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall,
                      ))),
            ],
          ),
        ),
      ),
    );
  }
}

/// One added photo, with a remove button and the "Cover" badge.
class PhotoTile extends StatelessWidget {
  /// Creates the slot. [source] is an asset, a URL or a file on the phone.
  const PhotoTile({
    super.key,
    required this.source,
    required this.isCover,
    required this.onRemove,
  });

  final String source;
  final bool isCover;
  final VoidCallback onRemove;

  // Phone files need Image.file; in the browser a picked photo is a link.
  Widget _image() {
    if (source.startsWith('assets/') || source.startsWith('http')) {
      return HobbyImage(path: source, hobbySlug: '');
    }
    const missing = HobbyImage(path: null, hobbySlug: '');
    if (kIsWeb) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => missing,
      );
    }
    return Image.file(
      File(source),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => missing,
    );
  }

  /// Draws the photo with its button and badge on top.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SizedBox.square(
      dimension: FormSizes.photo,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _image(),
            PositionedDirectional(
              top: AppSpacing.xs,
              end: AppSpacing.xs,
              child: IconButton(
                tooltip: l10n.removePhoto,
                onPressed: onRemove,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.cream,
                  foregroundColor: AppColors.darkBrown,
                  minimumSize: const Size.square(FormSizes.removeButton),
                  fixedSize: const Size.square(FormSizes.removeButton),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.close, size: AppSizes.smallIcon),
              ),
            ),
            if (isCover)
              PositionedDirectional(
                bottom: AppSpacing.xs,
                start: AppSpacing.xs,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sand,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    l10n.coverPhoto,
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: AppColors.darkBrown,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A rounded square drawn as short terracotta dashes.
class _DashedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.terracotta
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.borderWidth;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(AppRadius.md),
      ));
    for (final side in outline.computeMetrics()) {
      for (var at = 0.0; at < side.length; at += FormSizes.dash * 2) {
        canvas.drawPath(side.extractPath(at, at + FormSizes.dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => false;
}
