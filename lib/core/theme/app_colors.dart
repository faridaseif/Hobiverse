import 'package:material_ui/material_ui.dart';

/// "The Cozy Hobby Club" palette from Figma. The only place colors are written.
abstract class AppColors {
  // Brand accents, the same in light and dark mode.
  static const terracotta = Color(0xFFC47C5A); // primary
  static const sage = Color(0xFF637A59); // secondary
  static const sageLight = Color(0xFFA9BF9C); // sage on dark backgrounds
  static const sand = Color(0xFFE5C598); // tertiary

  // Darker terracotta behind white text, so it is easy to read (4.6:1).
  static const terracottaDark = Color(0xFFA86442);

  // Neutrals.
  static const cream = Color(0xFFF8F3E9); // light background, dark text
  static const darkBrown = Color(0xFF443B33); // light text, dark background
  static const white = Color(0xFFFFFFFF); // light cards

  // Not in the Figma palette: deeper browns, so photos and the club colors
  // glow in dark mode.
  static const night = Color(0xFF29231F); // dark background
  static const lightBrown = Color(0xFF3B332C); // dark cards

  // Club colors, one per hobby, all mixed to sit beside the three accents.
  // Text on them is white or dark brown (see hobby_look.dart), 4.5:1 or more.
  static const mustard = Color(0xFFDDA63A); // crochet
  static const plum = Color(0xFF6E4657); // gaming
  static const brick = Color(0xFFB0432B); // LEGO
  static const teal = Color(0xFF3F6C6E); // music
  static const denim = Color(0xFF4E5F73); // photography
  static const olive = Color(0xFF6F6B3A); // crafts
  static const apricot = Color(0xFFEDA067); // sports

  // Not in the Figma palette: red for error messages and borders.
  static const error = Color(0xFFB3261E);
  static const errorDark = Color(0xFFF2B8B5);
}
