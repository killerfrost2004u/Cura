import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/prefs_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(_initialMode());

  static ThemeMode _initialMode() {
    switch (PrefsService.themeMode) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> loadTheme() async {
    emit(_initialMode());
  }

  Future<void> toggleTheme() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await PrefsService.setThemeMode(mode.name);
    if (!isClosed) emit(mode);
  }

  Future<void> setDarkMode() => setThemeMode(ThemeMode.dark);
  Future<void> setLightMode() => setThemeMode(ThemeMode.light);
  Future<void> setSystemMode() => setThemeMode(ThemeMode.system);
}
