// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Accent colors for M2 screens that stay readable in light and dark mode.
/// Sage and terracotta are too dark on the dark-mode cards, so dark mode
/// uses sand instead (5.3:1 on dark cards).
class CommunityColors {
  // True when the dark theme is showing.
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// "Good" text and borders: best answer, you're going, joined, following.
  static Color positive(BuildContext context) =>
      _isDark(context) ? AppColors.sand : AppColors.sage;

  /// The heart and count of a post you liked.
  static Color liked(BuildContext context) =>
      _isDark(context) ? AppColors.sand : AppColors.terracottaDark;
}
