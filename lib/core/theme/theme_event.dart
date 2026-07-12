import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object?> get props => [];
}

/// Toggle between light and dark.
class ThemeToggled extends ThemeEvent {
  const ThemeToggled();
}

/// Set a specific mode explicitly (e.g. from a settings screen).
class ThemeModeSet extends ThemeEvent {
  final ThemeMode mode;
  const ThemeModeSet(this.mode);
  @override
  List<Object?> get props => [mode];
}

/// Follow the device system setting.
class ThemeResetToSystem extends ThemeEvent {
  const ThemeResetToSystem();
}