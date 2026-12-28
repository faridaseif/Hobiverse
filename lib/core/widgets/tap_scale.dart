import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Makes its child tappable and shrinks it a little while it is pressed.
class TapScale extends StatefulWidget {
  /// Creates the wrapper. [onTap] null turns it off.
  const TapScale({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = AppRadius.lg,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  /// Creates the state that knows if it is pressed.
  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.radius),
          onTap: widget.onTap,
          onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
          child: widget.child,
        ),
      ),
    );
  }
}
