import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/secure_store.dart';
import 'theme_event.dart';
import 'theme_state.dart';

const _kThemeKey = 'theme_mode';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final SecureStore _store;

  ThemeBloc(this._store) : super(const ThemeState()) {
    on<_ThemeLoadRequested>(_onLoad);
    on<ThemeToggled>(_onToggled);
    on<ThemeModeSet>(_onModeSet);
    on<ThemeResetToSystem>(_onResetToSystem);

    add(const _ThemeLoadRequested());
  }

  Future<void> _onLoad(
    _ThemeLoadRequested event,
    Emitter<ThemeState> emit,
  ) async {
    final saved = await _store.read(_kThemeKey);
    final mode = _parseMode(saved);
    if (mode != null) emit(state.copyWith(mode: mode));
  }

  Future<void> _onToggled(ThemeToggled event, Emitter<ThemeState> emit) async {
    final next = state.isDark ? ThemeMode.light : ThemeMode.dark;
    await _store.write(_kThemeKey, next.name);
    emit(state.copyWith(mode: next));
  }

  Future<void> _onModeSet(ThemeModeSet event, Emitter<ThemeState> emit) async {
    await _store.write(_kThemeKey, event.mode.name);
    emit(state.copyWith(mode: event.mode));
  }

  Future<void> _onResetToSystem(
    ThemeResetToSystem event,
    Emitter<ThemeState> emit,
  ) async {
    await _store.write(_kThemeKey, ThemeMode.system.name);
    emit(state.copyWith(mode: ThemeMode.system));
  }

  static ThemeMode? _parseMode(String? value) => switch (value) {
        'light'  => ThemeMode.light,
        'dark'   => ThemeMode.dark,
        'system' => ThemeMode.system,
        _        => null,
      };
}

// Internal event — not part of the public API
final class _ThemeLoadRequested extends ThemeEvent {
  const _ThemeLoadRequested();
}