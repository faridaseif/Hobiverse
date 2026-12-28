import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Keeps the app phone-sized in a wide browser window, so testing in Chrome
/// looks like a phone. On Android, iOS and narrow windows it changes nothing.
class PhoneFrame extends StatelessWidget {
  /// Creates the frame. Tests set [isWeb] to try it outside a browser.
  const PhoneFrame({super.key, required this.child, this.isWeb = kIsWeb});

  final Widget child;
  final bool isWeb;

  /// Centres the app and tells it that the screen is phone-sized.
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (!isWeb || media.size.width <= AppSizes.phoneFrameBreakpoint) {
      return child;
    }
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: SizedBox(
          width: AppSizes.phoneFrameWidth,
          child: ClipRect(
            child: MediaQuery(
              data: media.copyWith(
                size: Size(AppSizes.phoneFrameWidth, media.size.height),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
