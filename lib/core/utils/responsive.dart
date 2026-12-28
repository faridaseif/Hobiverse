import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Whether the window is a tablet, a browser or a phone held sideways.
bool isWideWindow(BuildContext context) {
  return MediaQuery.sizeOf(context).width >= AppSizes.wideWindow;
}

/// How many columns of [tileWidth] fit in [width], never fewer than [least].
int columnsFor(double width, double tileWidth, {required int least}) {
  final fitting = width ~/ tileWidth;
  return fitting > least ? fitting : least;
}
