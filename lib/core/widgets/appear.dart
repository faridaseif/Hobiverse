import 'package:material_ui/material_ui.dart';

/// Fades and slides its child in once, a little later for each [order].
/// Phones set to reduce motion show the child at once.
class Appear extends StatelessWidget {
  /// Creates the animation around [child].
  const Appear({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  /// Runs from invisible and slightly low to its normal place.
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final wait = 70 * order;
    final total = 350 + wait;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(wait / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}
