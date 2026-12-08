import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A heart in a white circle that "pops" when it changes.
class SaveButton extends StatefulWidget {
  /// Creates the heart button.
  const SaveButton({
    super.key,
    required this.isSaved,
    required this.onTap,
    this.size = AppSizes.heartButton,
  });

  final bool isSaved;
  final VoidCallback onTap;
  final double size; // width and height of the circle

  /// Creates the state that runs the animation.
  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    // Grow a little, then go back to normal size.
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.3), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1), weight: 1),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(SaveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSaved != widget.isSaved) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ScaleTransition(
      scale: _scale,
      child: IconButton(
        style: IconButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor:
              widget.isSaved ? AppColors.terracotta : AppColors.darkBrown,
          fixedSize: Size.square(widget.size),
          minimumSize: Size.square(widget.size),
          padding: EdgeInsets.zero,
        ),
        iconSize: AppSizes.smallIcon,
        tooltip: widget.isSaved ? l10n.removeSaved : l10n.saveItem,
        icon: Icon(widget.isSaved ? Icons.favorite : Icons.favorite_border),
        onPressed: widget.onTap,
      ),
    );
  }
}
