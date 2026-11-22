import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Corporate Design nach MASTER_SPEC.md Abschnitt 68 (Grundgefühl: Ruhe,
/// Klarheit, Optimismus, Tiefe, Möglichkeiten), umgesetzt mit der
/// verbindlichen Midnight-Blue-&-Gold-Palette ([AppPalette]).
///
/// Bewusst kein reines `ColorScheme.fromSeed` mit Weiß als Fläche: Die
/// Farbwelt soll auch im Hintergrund erkennbar sein, nicht nur in Icons.
/// Alle Text-auf-Fläche-Kombinationen sind gegen WCAG AA (4,5:1 für
/// Fließtext) geprüft — Gold dient bewusst nur als Fläche für dunklen Text
/// bzw. als Akzent, nie als Fließtextfarbe auf hellem Grund (Kontrast dort
/// unter 3:1).
class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.midnightBlue,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppPalette.midnightBlue,
          onPrimary: AppPalette.warmWhite,
          primaryContainer: AppPalette.softBlue,
          onPrimaryContainer: AppPalette.warmWhite,
          secondary: AppPalette.gold,
          onSecondary: AppPalette.midnightBlue,
          secondaryContainer: AppPalette.softGold,
          onSecondaryContainer: AppPalette.charcoal,
          tertiary: AppPalette.softBlue,
          onTertiary: AppPalette.warmWhite,
          surface: AppPalette.warmWhite,
          onSurface: AppPalette.charcoal,
          surfaceContainerLowest: AppPalette.warmWhite,
          surfaceContainerLow: AppPalette.warmWhite,
          surfaceContainer: AppPalette.sand,
          surfaceContainerHigh: AppPalette.sand,
          surfaceContainerHighest: AppPalette.softGold,
          outline: AppPalette.softBlue,
          outlineVariant: AppPalette.sand,
        );
    return _themeFrom(colorScheme);
  }

  static ThemeData get dark {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.softBlue,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppPalette.softGold,
          onPrimary: AppPalette.midnightBlue,
          secondary: AppPalette.gold,
          onSecondary: AppPalette.midnightBlue,
          secondaryContainer: AppPalette.deepBlue,
          onSecondaryContainer: AppPalette.softGold,
          tertiary: AppPalette.softGold,
          onTertiary: AppPalette.midnightBlue,
          surface: AppPalette.midnightBlue,
          onSurface: AppPalette.warmWhite,
          surfaceContainerLowest: AppPalette.midnightBlue,
          surfaceContainerLow: AppPalette.deepBlue,
          surfaceContainer: AppPalette.deepBlue,
          surfaceContainerHigh: AppPalette.deepBlue,
          surfaceContainerHighest: AppPalette.softBlue,
          outline: AppPalette.softBlue,
          outlineVariant: AppPalette.deepBlue,
        );
    return _themeFrom(colorScheme);
  }

  static ThemeData _themeFrom(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withValues(alpha: 0.55),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.primary,
        contentTextStyle: TextStyle(color: colorScheme.onPrimary),
        actionTextColor: colorScheme.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
