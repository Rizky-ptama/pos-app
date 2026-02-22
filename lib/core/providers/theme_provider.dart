import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import 'package:pos_app/features/auth/presentation/providers/auth_controller.dart'
    show sharedPreferencesProvider;

/// Theme mode state
enum AppThemeMode {
  light,
  dark,
  system,
}

/// Theme mode notifier for managing theme state
class ThemeModeNotifier extends StateNotifier<AppThemeMode> {
  final SharedPreferences _prefs;

  ThemeModeNotifier(this._prefs) : super(AppThemeMode.system) {
    _loadThemeMode();
  }

  /// Load saved theme mode from SharedPreferences
  void _loadThemeMode() {
    final savedMode = _prefs.getString(AppConstants.keyThemeMode);
    if (savedMode != null) {
      switch (savedMode) {
        case AppConstants.themeModeLight:
          state = AppThemeMode.light;
          break;
        case AppConstants.themeModeDark:
          state = AppThemeMode.dark;
          break;
        case AppConstants.themeModeSystem:
        default:
          state = AppThemeMode.system;
          break;
      }
    }
  }

  /// Set theme mode and save to SharedPreferences
  Future<void> setThemeMode(AppThemeMode mode) async {
    state = mode;
    String modeString;
    switch (mode) {
      case AppThemeMode.light:
        modeString = AppConstants.themeModeLight;
        break;
      case AppThemeMode.dark:
        modeString = AppConstants.themeModeDark;
        break;
      case AppThemeMode.system:
        modeString = AppConstants.themeModeSystem;
        break;
    }
    await _prefs.setString(AppConstants.keyThemeMode, modeString);
  }

  /// Toggle between light and dark mode
  Future<void> toggleTheme() async {
    if (state == AppThemeMode.light) {
      await setThemeMode(AppThemeMode.dark);
    } else {
      await setThemeMode(AppThemeMode.light);
    }
  }

  /// Get Flutter ThemeMode from AppThemeMode
  ThemeMode get themeMode {
    switch (state) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
}

/// Provider for theme mode notifier
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, AppThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeModeNotifier(prefs);
});

/// Provider for Flutter ThemeMode
final themeProvider = Provider<ThemeMode>((ref) {
  final themeMode = ref.watch(themeModeProvider);
  switch (themeMode) {
    case AppThemeMode.light:
      return ThemeMode.light;
    case AppThemeMode.dark:
      return ThemeMode.dark;
    case AppThemeMode.system:
      return ThemeMode.system;
  }
});
