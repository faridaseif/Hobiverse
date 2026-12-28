import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/hobby_look.dart';
import 'pattern_box.dart';

/// The scalloped edge of a patch.
const patchShape = StarBorder(
  points: 14,
  innerRadiusRatio: 0.9,
  pointRounding: 0.7,
  valleyRounding: 0.2,
);

/// A hobby club's sewn-on patch: its color and icon inside a stitched ring.
class HobbyPatch extends StatelessWidget {
  /// Creates the patch. With [icon] it shows that instead of the club's own.
  const HobbyPatch({
    super.key,
    required this.look,
    this.size = AppSizes.patch,
    this.icon,
  });

  final HobbyLook look;
  final double size;
  final IconData? icon;

  /// Draws the patch.
  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: patchShape),
        child: PatternBox(
          look: look,
          child: CustomPaint(
            painter: _StitchRing(look.ink.withValues(alpha: 0.6)),
            child: Center(
              child:
                  Icon(icon ?? look.icon, color: look.ink, size: size * 0.42),
            ),
          ),
        ),
      ),
    );
  }
}

// A dashed circle, like thread.
class _StitchRing extends CustomPainter {
  _StitchRing(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stitches = 20;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = max(1.2, size.width / 48);
    final ring = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width * 0.37,
    );
    for (var i = 0; i < stitches; i++) {
      canvas.drawArc(ring, i * 2 * pi / stitches, pi / stitches, false, paint);
    }
  }

  @override
  bool shouldRepaint(_StitchRing old) => old.color != color;
}
