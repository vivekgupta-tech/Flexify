import 'package:flutter/material.dart';
import '../core/theme/token_mapper.dart';
import '../core/theme/theme_validators.dart';

class AppTheme {
  AppTheme._();

  static late final ThemeData _light;
  static late final ThemeData _dark;

  /// Call once at bootstrap before runApp.
  static void init() {
    _light = _build(Brightness.light);
    _dark  = _build(Brightness.dark);
    ThemeValidators.validate(_light, _dark);
  }

  static ThemeData get light => _light;
  static ThemeData get dark  => _dark;

  static ThemeData _build(Brightness brightness) {
    final cs = brightness == Brightness.light
        ? TokenMapper.lightColorScheme()
        : TokenMapper.darkColorScheme();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: cs,
      textTheme: TokenMapper.textTheme(cs.onSurface),
      appBarTheme: TokenMapper.appBarTheme(cs),
      listTileTheme: TokenMapper.listTileTheme(cs),
      inputDecorationTheme: TokenMapper.inputDecorationTheme(cs),
      iconButtonTheme: TokenMapper.iconButtonTheme(cs),
      filledButtonTheme: TokenMapper.filledButtonTheme(cs),
      dividerTheme: TokenMapper.dividerTheme(cs),
      snackBarTheme: TokenMapper.snackBarTheme(cs),
    );
  }
}