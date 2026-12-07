import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Owner: Member 3. Fill this in from the Figma theme.
abstract class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        textTheme: AppTextStyles.textTheme,
        // TODO(M3): set a fontFamily that supports Arabic (e.g. Cairo).
      );
}
