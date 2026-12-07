import 'package:material_ui/material_ui.dart';

/// "The Cozy Hobby Club" palette from Figma. The only place colors are written.
abstract class AppColors {
  // Brand accents, the same in light and dark mode.
  static const terracotta = Color(0xFFC47C5A); // primary
  static const sage = Color(0xFF637A59); // secondary
  static const sand = Color(0xFFE5C598); // tertiary

  // Darker terracotta behind white text, so it is easy to read (4.6:1).
  static const terracottaDark = Color(0xFFA86442);

  // Neutrals.
  static const cream = Color(0xFFF8F3E9); // light background, dark text
  static const darkBrown = Color(0xFF443B33); // light text, dark background
  static const white = Color(0xFFFFFFFF); // light cards

  // Not in the Figma palette: a lighter brown so cards stand out in dark mode.
  static const lightBrown = Color(0xFF54493F);

  // Not in the Figma palette: red for error messages and borders.
  static const error = Color(0xFFB3261E);
  static const errorDark = Color(0xFFF2B8B5);
}
