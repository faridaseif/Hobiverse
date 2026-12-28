import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Light and dark themes for the whole app.
abstract class AppTheme {
  /// Cream background, white cards, dark brown text.
  static ThemeData get light => _build(
        const ColorScheme.light(
          primary: AppColors.terracottaDark, // readable as small text
          onPrimary: AppColors.white,
          secondary: AppColors.sage,
          onSecondary: AppColors.white,
          tertiary: AppColors.sand,
          onTertiary: AppColors.darkBrown,
          surface: AppColors.cream,
          onSurface: AppColors.darkBrown,
          onSurfaceVariant: AppColors.darkBrown,
          surfaceContainerLowest: AppColors.white, // cards and fields
          outline: AppColors.sage,
          outlineVariant: AppColors.sand,
          error: AppColors.error,
          onError: AppColors.white,
        ),
      );

  /// Dark brown background, cream text, same accents.
  static ThemeData get dark => _build(
        const ColorScheme.dark(
          primary: AppColors.apricot, // lighter, to be readable on brown
          onPrimary: AppColors.darkBrown,
          secondary: AppColors.sageLight,
          onSecondary: AppColors.darkBrown,
          tertiary: AppColors.sand,
          onTertiary: AppColors.darkBrown,
          surface: AppColors.night,
          onSurface: AppColors.cream,
          onSurfaceVariant: AppColors.cream,
          surfaceContainerLowest: AppColors.lightBrown, // cards and fields
          outline: AppColors.sand,
          outlineVariant: AppColors.sage,
          error: AppColors.errorDark,
          onError: AppColors.darkBrown,
        ),
      );

  // Builds a theme from a color scheme, so light and dark share all styles.
  static ThemeData _build(ColorScheme colors) {
    final text = AppTextStyles.textTheme(colors.onSurface);
    final cardColor = colors.surfaceContainerLowest;

    // Rounded text field border, in the given color.
    OutlineInputBorder fieldBorder(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: color),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      textTheme: text,
      iconTheme: IconThemeData(color: colors.onSurface),

      // Flat top bar in the background color.
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),

      // Pill buttons in darker terracotta with white bold text.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.terracottaDark,
          foregroundColor: AppColors.white,
          elevation: 0,
          minimumSize: const Size(0, AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: const StadiumBorder(),
          textStyle: text.titleMedium,
        ),
      ),

      // Rounded cards without shadows.
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),

      // Pill chips: darker terracotta when selected, card color otherwise.
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.terracottaDark
              : cardColor,
        ),
        labelStyle: text.labelLarge, // unselected label
        secondaryLabelStyle: text.labelLarge!.copyWith(
          color: AppColors.white, // selected label
        ),
        showCheckmark: false,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),

      // Rounded, filled search and form fields.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: fieldBorder(Colors.transparent),
        enabledBorder: fieldBorder(Colors.transparent),
        focusedBorder: fieldBorder(colors.primary),
        errorBorder: fieldBorder(colors.error),
        focusedErrorBorder: fieldBorder(colors.error),
      ),

      // Bottom bar: the selected icon is white on a terracotta pill.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        elevation: 0,
        indicatorColor: AppColors.terracottaDark,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.white
                : colors.onSurface,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.onSurface,
          ),
        ),
      ),

      // The same tabs, down the side of a wide window.
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardColor,
        elevation: 0,
        indicatorColor: AppColors.terracottaDark,
        selectedIconTheme: const IconThemeData(color: AppColors.white),
        unselectedIconTheme: IconThemeData(color: colors.onSurface),
        selectedLabelTextStyle: text.labelSmall!.copyWith(
          color: colors.primary,
        ),
        unselectedLabelTextStyle: text.labelSmall!.copyWith(
          color: colors.onSurface,
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.terracottaDark,
        foregroundColor: AppColors.white,
        shape: StadiumBorder(),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.onSurface.withValues(alpha: 0.4)),
          minimumSize: const Size(0, AppSizes.buttonHeight),
          shape: const StadiumBorder(),
        ),
      ),

      // Tabs: a thick rounded line under a bold label.
      tabBarTheme: TabBarThemeData(
        labelColor: colors.onSurface,
        unselectedLabelColor: colors.onSurface.withValues(alpha: 0.7),
        labelStyle: text.titleSmall,
        unselectedLabelStyle: text.labelLarge,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide(
            color: colors.primary,
            width: AppSizes.tabLine,
          ),
        ),
        dividerColor: Colors.transparent,
      ),

      // Messages float above the tab bar as dark rounded notes.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkBrown,
        contentTextStyle: text.bodyMedium!.copyWith(color: AppColors.cream),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      // Dialogs, sheets and menus are paper, like the cards.
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        titleTextStyle: text.titleLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.primary),
    );
  }
}
