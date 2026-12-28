import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// A line of stitches: under headings, on notes and where a ticket tears.
class Stitches extends StatelessWidget {
  /// Creates a line that fills its parent along [axis].
  const Stitches({super.key, required this.color, this.axis = Axis.horizontal});

  final Color color;
  final Axis axis;

  /// Draws the dashes.
  @override
  Widget build(BuildContext context) {
    final flat = axis == Axis.horizontal;
    return SizedBox(
      width: flat ? null : AppSizes.borderWidth,
      height: flat ? AppSizes.borderWidth : null,
      child: CustomPaint(painter: _DashPainter(color, flat)),
    );
  }
}

// Short round dashes along the longer side.
class _DashPainter extends CustomPainter {
  _DashPainter(this.color, this.flat);

  final Color color;
  final bool flat;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 5.0;
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = AppSizes.borderWidth;
    final length = flat ? size.width : size.height;
    for (var at = 1.0; at + dash <= length; at += dash + gap) {
      canvas.drawLine(
        flat ? Offset(at, size.height / 2) : Offset(size.width / 2, at),
        flat
            ? Offset(at + dash, size.height / 2)
            : Offset(size.width / 2, at + dash),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
