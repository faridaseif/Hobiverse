import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// App typography: chunky Baloo Bhaijaan 2 for headings, Cairo for the rest.
/// Both support English and Arabic.
abstract class AppTextStyles {
  /// Returns the text theme with bold headings, all drawn in [textColor].
  static TextTheme textTheme(Color textColor) {
    const bold = TextStyle(fontWeight: FontWeight.bold);

    // Start from the Material 3 sizes and make the headings and titles bold.
    final base = Typography.material2021().englishLike;
    final headings = base.copyWith(
      displayLarge: base.displayLarge!.merge(bold),
      displayMedium: base.displayMedium!.merge(bold),
      displaySmall: base.displaySmall!.merge(bold),
      headlineLarge: base.headlineLarge!.merge(bold),
      headlineMedium: base.headlineMedium!.merge(bold),
      headlineSmall: base.headlineSmall!.merge(bold),
      titleLarge: base.titleLarge!.merge(bold),
      titleMedium: base.titleMedium!.merge(bold),
      titleSmall: base.titleSmall!.merge(bold),
    );

    // Switch every style to Cairo and set the text color.
    final cairo = GoogleFonts.cairoTextTheme(headings);
    final baloo = GoogleFonts.balooBhaijaan2TextTheme(headings);
    return cairo
        .copyWith(
          displayLarge: baloo.displayLarge,
          displayMedium: baloo.displayMedium,
          displaySmall: baloo.displaySmall!.copyWith(height: 1.1),
          headlineLarge: baloo.headlineLarge!.copyWith(height: 1.1),
          headlineMedium: baloo.headlineMedium!.copyWith(height: 1.15),
          headlineSmall: baloo.headlineSmall!.copyWith(height: 1.2),
          titleLarge: baloo.titleLarge!.copyWith(height: 1.2),
        )
        .apply(bodyColor: textColor, displayColor: textColor);
  }
}
