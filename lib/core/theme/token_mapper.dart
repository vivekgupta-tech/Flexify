import 'package:flutter/material.dart';
import 'design_tokens.dart';

/// Maps raw DesignTokens into Flutter ThemeData component themes.
/// AppTheme calls these builders — widgets never call this directly.
abstract class TokenMapper {
  // ── ColorScheme ────────────────────────────────────────────────────────────

  static ColorScheme lightColorScheme() => ColorScheme.fromSeed(
        seedColor: DesignTokens.brandPrimary,
        brightness: Brightness.light,
      ).copyWith(
        error: DesignTokens.error,
        surface: DesignTokens.neutral50,
        onSurface: DesignTokens.neutral900,
      );

  static ColorScheme darkColorScheme() => ColorScheme.fromSeed(
        seedColor: DesignTokens.brandPrimaryDark,
        brightness: Brightness.dark,
      ).copyWith(
        error: DesignTokens.error,
        surface: DesignTokens.neutral900,
        onSurface: DesignTokens.neutral100,
      );

  // ── TextTheme ──────────────────────────────────────────────────────────────

  static TextTheme textTheme(Color onSurface) => TextTheme(
        displayLarge: _ts(DesignTokens.fontSize3xl, DesignTokens.weightBold,     onSurface),
        titleLarge:   _ts(DesignTokens.fontSizeXl,  DesignTokens.weightSemiBold, onSurface),
        titleMedium:  _ts(DesignTokens.fontSizeLg,  DesignTokens.weightSemiBold, onSurface),
        titleSmall:   _ts(DesignTokens.fontSizeMd,  DesignTokens.weightSemiBold, onSurface),
        bodyLarge:    _ts(DesignTokens.fontSizeLg,  DesignTokens.weightRegular,  onSurface),
        bodyMedium:   _ts(DesignTokens.fontSizeMd,  DesignTokens.weightRegular,  onSurface),
        bodySmall:    _ts(DesignTokens.fontSizeSm,  DesignTokens.weightRegular,  onSurface.withAlpha(178)),
        labelLarge:   _ts(DesignTokens.fontSizeMd,  DesignTokens.weightMedium,   onSurface),
        labelMedium:  _ts(DesignTokens.fontSizeSm,  DesignTokens.weightMedium,   onSurface),
        labelSmall:   _ts(DesignTokens.fontSizeXs,  DesignTokens.weightRegular,  onSurface.withAlpha(153)),
      );

  static TextStyle _ts(double size, FontWeight weight, Color color) => TextStyle(
        fontFamily: DesignTokens.fontFamily,
        fontSize: size,
        fontWeight: weight,
        color: color,
      );

  // ── AppBar ─────────────────────────────────────────────────────────────────

  static AppBarTheme appBarTheme(ColorScheme cs) => AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: DesignTokens.elevationNone,
        scrolledUnderElevation: DesignTokens.elevationSm,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: DesignTokens.fontFamily,
          fontSize: DesignTokens.fontSizeLg,
          fontWeight: DesignTokens.weightSemiBold,
          color: cs.onSurface,
        ),
      );

  // ── ListTile ───────────────────────────────────────────────────────────────

  static ListTileThemeData listTileTheme(ColorScheme cs) => const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: DesignTokens.space16,
          vertical: DesignTokens.space4,
        ),
        minVerticalPadding: DesignTokens.space8,
      );

  // ── InputDecoration ────────────────────────────────────────────────────────

  static InputDecorationTheme inputDecorationTheme(ColorScheme cs) =>
      InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerHighest.withAlpha(128),
        hintStyle: TextStyle(color: cs.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.composerBorderRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.composerBorderRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.composerBorderRadius),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.space16,
          vertical: DesignTokens.space8,
        ),
      );

  // ── IconButton ─────────────────────────────────────────────────────────────

  static IconButtonThemeData iconButtonTheme(ColorScheme cs) =>
      IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: cs.primary,
        ),
      );

  // ── FilledButton ───────────────────────────────────────────────────────────

  static FilledButtonThemeData filledButtonTheme(ColorScheme cs) =>
      FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: DesignTokens.fontFamily,
            fontSize: DesignTokens.fontSizeMd,
            fontWeight: DesignTokens.weightSemiBold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          ),
        ),
      );

  // ── Divider ────────────────────────────────────────────────────────────────

  static DividerThemeData dividerTheme(ColorScheme cs) => DividerThemeData(
        color: cs.outlineVariant,
        thickness: 0.5,
        space: 0,
      );

  // ── CircleAvatar (via theme extension) ────────────────────────────────────

  static SnackBarThemeData snackBarTheme(ColorScheme cs) => SnackBarThemeData(
        backgroundColor: cs.inverseSurface,
        contentTextStyle: TextStyle(
          color: cs.onInverseSurface,
          fontSize: DesignTokens.fontSizeMd,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
      );
}