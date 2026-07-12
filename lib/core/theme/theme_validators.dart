import 'package:flutter/material.dart';

/// Sanity-checks ThemeData at bootstrap. Call ThemeValidators.validate()
/// in debug builds to catch token mapping regressions early.
abstract class ThemeValidators {
  static void validate(ThemeData light, ThemeData dark) {
    assert(() {
      _check(light, 'light');
      _check(dark,  'dark');
      return true;
    }());
  }

  static void _check(ThemeData theme, String label) {
    final cs = theme.colorScheme;
    _assert(cs.primary   != Colors.transparent, '$label: primary is transparent');
    _assert(cs.onPrimary != Colors.transparent, '$label: onPrimary is transparent');
    _assert(cs.surface   != Colors.transparent, '$label: surface is transparent');
    _assert(cs.onSurface != Colors.transparent, '$label: onSurface is transparent');
    _assert(cs.error     != Colors.transparent, '$label: error is transparent');
    _assert(
      theme.textTheme.bodyMedium != null,
      '$label: bodyMedium TextStyle is null',
    );
    _assert(
      theme.appBarTheme.backgroundColor != null,
      '$label: AppBar backgroundColor is null',
    );
  }

  static void _assert(bool condition, String message) {
    if (!condition) {
      throw FlutterError('[ThemeValidators] $message');
    }
  }
}