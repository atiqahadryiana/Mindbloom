import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_palette.dart';
import 'app_theme_controller.dart';
import 'app_tokens.dart';

ThemeData buildLightTheme(SoftAppTheme softTheme) {
  final colorScheme = ColorScheme.light(
    primary: softTheme.primary,
    onPrimary: Colors.white,
    primaryContainer: softTheme.primaryTint,
    onPrimaryContainer: softTheme.primaryDark,
    secondary: softTheme.primaryDark,
    onSecondary: Colors.white,
    secondaryContainer: MindBloomPalette.surfaceHigh,
    onSecondaryContainer: MindBloomPalette.textPrimary,
    tertiary: MindBloomPalette.info,
    onTertiary: Colors.white,
    tertiaryContainer: MindBloomPalette.infoTint,
    onTertiaryContainer: MindBloomPalette.textPrimary,
    surface: MindBloomPalette.surface,
    onSurface: MindBloomPalette.textPrimary,
    onSurfaceVariant: MindBloomPalette.textSecondary,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: MindBloomPalette.background,
    surfaceContainer: MindBloomPalette.surface,
    surfaceContainerHigh: MindBloomPalette.surfaceHigh,
    surfaceContainerHighest: MindBloomPalette.border,
    outline: MindBloomPalette.textSecondary,
    outlineVariant: MindBloomPalette.border,
    error: MindBloomPalette.caution,
    onError: Colors.white,
    errorContainer: MindBloomPalette.cautionTint,
    onErrorContainer: MindBloomPalette.cautionDark,
  );

  return _buildBaseTheme(
    colorScheme: colorScheme,
    scaffoldBackground: MindBloomPalette.background,
    cardColor: MindBloomPalette.surface,
    borderColor: MindBloomPalette.border,
    navIndicator: softTheme.primaryTint,
    snackBarBg: softTheme.primaryDark,
    snackBarFg: Colors.white,
  );
}

ThemeData buildDarkTheme(SoftAppTheme softTheme) {
  final colorScheme = ColorScheme.dark(
    primary: softTheme.primaryLight,
    onPrimary: softTheme.primaryDark,
    primaryContainer: softTheme.darkPrimaryContainer,
    onPrimaryContainer: softTheme.primaryTint,
    secondary: softTheme.primaryLight,
    onSecondary: softTheme.primaryDark,
    secondaryContainer: MindBloomPalette.darkSurfaceHigh,
    onSecondaryContainer: MindBloomPalette.darkText,
    tertiary: const Color(0xFF9FC0D6),
    onTertiary: const Color(0xFF1A2B36),
    tertiaryContainer: const Color(0xFF23323C),
    onTertiaryContainer: MindBloomPalette.darkText,
    surface: MindBloomPalette.darkSurface,
    onSurface: MindBloomPalette.darkText,
    onSurfaceVariant: MindBloomPalette.darkMuted,
    surfaceContainerLowest: const Color(0xFF171214),
    surfaceContainerLow: MindBloomPalette.darkBackground,
    surfaceContainer: MindBloomPalette.darkSurface,
    surfaceContainerHigh: MindBloomPalette.darkSurfaceHigh,
    surfaceContainerHighest: MindBloomPalette.darkBorder,
    outline: MindBloomPalette.darkMuted,
    outlineVariant: MindBloomPalette.darkBorder,
    error: MindBloomPalette.darkCaution,
    onError: const Color(0xFF4A141E),
    errorContainer: MindBloomPalette.darkCautionSurface,
    onErrorContainer: const Color(0xFFFFE7EA),
  );

  return _buildBaseTheme(
    colorScheme: colorScheme,
    scaffoldBackground: MindBloomPalette.darkBackground,
    cardColor: MindBloomPalette.darkSurface,
    borderColor: MindBloomPalette.darkBorder,
    navIndicator: softTheme.darkPrimaryContainer,
    snackBarBg: MindBloomPalette.darkSurfaceHigh,
    snackBarFg: MindBloomPalette.darkText,
  );
}

ThemeData _buildBaseTheme({
  required ColorScheme colorScheme,
  required Color scaffoldBackground,
  required Color cardColor,
  required Color borderColor,
  required Color navIndicator,
  required Color snackBarBg,
  required Color snackBarFg,
}) {
  final baseText = colorScheme.brightness == Brightness.dark
      ? Typography.material2021().white
      : Typography.material2021().black;

  final poppinsBase = GoogleFonts.poppinsTextTheme(baseText);
  final fontFamily = GoogleFonts.poppins().fontFamily;

  final textTheme = poppinsBase
      .apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      )
      .copyWith(
        headlineMedium: poppinsBase.headlineMedium?.copyWith(
          fontSize: 26,
          height: 1.18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: colorScheme.onSurface,
        ),
        headlineSmall: poppinsBase.headlineSmall?.copyWith(
          fontSize: 21,
          height: 1.24,
          fontWeight: FontWeight.w800,
          color: colorScheme.onSurface,
        ),
        titleLarge: poppinsBase.titleLarge?.copyWith(
          fontSize: 19,
          height: 1.28,
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        ),
        titleMedium: poppinsBase.titleMedium?.copyWith(
          fontSize: 16,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        ),
        bodyLarge: poppinsBase.bodyLarge?.copyWith(
          fontSize: 16,
          height: 1.45,
          color: colorScheme.onSurface,
        ),
        bodyMedium: poppinsBase.bodyMedium?.copyWith(
          fontSize: 14,
          height: 1.45,
          color: colorScheme.onSurface,
        ),
        bodySmall: poppinsBase.bodySmall?.copyWith(
          fontSize: 13,
          height: 1.4,
          color: colorScheme.onSurfaceVariant,
        ),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    colorScheme: colorScheme,
    fontFamily: fontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: scaffoldBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: cardColor,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: borderColor)),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: colorScheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cardColor,
      surfaceTintColor: Colors.transparent,
      indicatorColor: navIndicator,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: colorScheme.onPrimaryContainer);
        }
        return IconThemeData(color: colorScheme.onSurfaceVariant);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return TextStyle(
          fontSize: 12,
          fontWeight:
              states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: cardColor,
      indicatorColor: navIndicator,
      selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
      unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
      selectedLabelTextStyle: TextStyle(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.card,
        side: BorderSide(color: borderColor),
      ),
    ),
    dividerTheme: DividerThemeData(color: borderColor, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: snackBarBg,
      contentTextStyle: TextStyle(color: snackBarFg, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
      ),
      prefixIconColor: colorScheme.primary,
      hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.input),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, AppSizes.minTouchTarget),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.input),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, AppSizes.minTouchTarget),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.input),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.minTouchTarget),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadii.input),
      side: BorderSide(color: borderColor),
      selectedColor: colorScheme.primaryContainer,
      labelStyle: TextStyle(color: colorScheme.onSurface, fontSize: 13),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cardColor,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
    ),
  );
}
