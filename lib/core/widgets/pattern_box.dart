import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/hobby_look.dart';

/// A box in a club's color with its pattern printed softly on top.
class PatternBox extends StatelessWidget {
  /// Creates the box around [child].
  const PatternBox({super.key, required this.look, this.child});

  final HobbyLook look;
  final Widget? child;

  /// Paints the color and the pattern behind the child.
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PatternPainter(look), child: child);
  }
}

// Draws the pattern in a faint version of the ink color.
class _PatternPainter extends CustomPainter {
  _PatternPainter(this.look);

  final HobbyLook look;
  static const _step = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = look.color);
    final faint = look.ink.withValues(alpha: 0.1);
    final fill = Paint()..color = faint;
    final line = Paint()
      ..color = faint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    switch (look.pattern) {
      case HobbyPattern.dots:
        for (var y = _step / 2; y < size.height + _step; y += _step) {
          for (var x = _step / 2; x < size.width + _step; x += _step) {
            canvas.drawCircle(Offset(x, y), 5, fill);
          }
        }
      case HobbyPattern.checks:
        for (var row = 0; row * _step < size.height; row++) {
          for (var col = row % 2; col * _step < size.width; col += 2) {
            canvas.drawRect(
              Rect.fromLTWH(col * _step, row * _step, _step, _step),
              fill,
            );
          }
        }
      case HobbyPattern.stripes:
        for (var x = -size.height; x < size.width; x += _step) {
          canvas.drawLine(
            Offset(x, size.height),
            Offset(x + size.height, 0),
            line,
          );
        }
      case HobbyPattern.rings:
        final center = Offset(size.width, 0);
        for (var r = _step; r < size.width + size.height; r += _step) {
          canvas.drawCircle(center, r, line);
        }
      case HobbyPattern.zigzag:
        for (var y = 0.0; y < size.height + _step; y += _step) {
          final path = Path()..moveTo(0, y);
          for (var i = 1; i * _step / 2 < size.width + _step; i++) {
            path.lineTo(i * _step / 2, y + (i.isOdd ? _step / 2 : 0));
          }
          canvas.drawPath(path, line);
        }
      case HobbyPattern.waves:
        for (var y = 0.0; y < size.height + _step; y += _step) {
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x < size.width + 4; x += 4) {
            path.lineTo(x, y + sin(x / 12) * 5);
          }
          canvas.drawPath(path, line);
        }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.look != look;
}
