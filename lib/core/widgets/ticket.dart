import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'stitches.dart';

/// A paper ticket: a stub and a body, with a tear line between two notches.
class Ticket extends StatelessWidget {
  /// Creates the ticket. A [tall] one has the stub ([stubSize] high) on top;
  /// otherwise the stub ([stubSize] wide) is at the start.
  const Ticket({
    super.key,
    required this.stub,
    required this.body,
    required this.stubSize,
    this.tall = false,
    this.onTap,
  });

  final Widget stub;
  final Widget body;
  final double stubSize;
  final bool tall;
  final VoidCallback? onTap;

  /// Cuts the shape and lays out the two parts.
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final tear = Stitches(
      color: colors.onSurface.withValues(alpha: 0.3),
      axis: tall ? Axis.horizontal : Axis.vertical,
    );
    const inset = AppSizes.notch + AppSpacing.xs;

    return ClipPath(
      clipper: _TicketClipper(stubSize: stubSize, tall: tall, isRtl: isRtl),
      child: Material(
        color: colors.surfaceContainerLowest,
        child: InkWell(
          onTap: onTap,
          child: tall
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: stubSize, child: stub),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: inset),
                      child: tear,
                    ),
                    body,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: stubSize, child: stub),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: inset),
                      child: tear,
                    ),
                    Expanded(child: body),
                  ],
                ),
        ),
      ),
    );
  }
}

// A rounded rectangle with a half-circle bitten out at both ends of the tear.
class _TicketClipper extends CustomClipper<Path> {
  _TicketClipper({
    required this.stubSize,
    required this.tall,
    required this.isRtl,
  });

  final double stubSize;
  final bool tall;
  final bool isRtl;

  @override
  Path getClip(Size size) {
    final x = isRtl ? size.width - stubSize : stubSize;
    final ends = tall
        ? [Offset(0, stubSize), Offset(size.width, stubSize)]
        : [Offset(x, 0), Offset(x, size.height)];
    final bites = Path();
    for (final end in ends) {
      bites.addOval(Rect.fromCircle(center: end, radius: AppSizes.notch));
    }
    final paper = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(AppRadius.lg),
      ));
    return Path.combine(PathOperation.difference, paper, bites);
  }

  @override
  bool shouldReclip(_TicketClipper old) =>
      old.stubSize != stubSize || old.tall != tall || old.isRtl != isRtl;
}
