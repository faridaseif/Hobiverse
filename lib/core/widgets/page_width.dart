import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Centres a page and stops it from stretching on tablets and in a browser.
/// Forms and reading pages use the normal width; grids use [wide].
class PageWidth extends StatelessWidget {
  /// Creates the wrapper.
  const PageWidth({super.key, required this.child, this.wide = false});

  final Widget child;
  final bool wide;

  /// Centres the page.
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: wide ? AppSizes.widePageWidth : AppSizes.pageWidth,
        ),
        child: child,
      ),
    );
  }
}
