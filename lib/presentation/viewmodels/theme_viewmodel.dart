import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme Mode State
class ThemeModeState {
  final ThemeMode themeMode;
  final bool isLoading;

  const ThemeModeState({
    required this.themeMode,
    this.isLoading = false,
  });

  bool get isDarkMode => themeMode == ThemeMode.dark;

  ThemeModeState copyWith({
    ThemeMode? themeMode,
    bool? isLoading,
  }) {
    return ThemeModeState(
      themeMode: themeMode ?? this.themeMode,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Theme Mode Notifier
class ThemeModeNotifier extends StateNotifier<ThemeModeState> {
  static const String _themeKey = 'theme_mode';

  ThemeModeNotifier()
      : super(const ThemeModeState(themeMode: ThemeMode.light)) {
    _loadThemeMode();
  }

  /// Load theme mode from shared preferences
  Future<void> _loadThemeMode() async {
    state = state.copyWith(isLoading: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool(_themeKey) ?? false;
      state = ThemeModeState(
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Toggle between light and dark mode
  Future<void> toggleTheme() async {
    final newMode = state.isDarkMode ? ThemeMode.light : ThemeMode.dark;
    state = state.copyWith(themeMode: newMode);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themeKey, newMode == ThemeMode.dark);
    } catch (e) {
      // Handle error silently
    }
  }

  /// Set theme mode explicitly
  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themeKey, mode == ThemeMode.dark);
    } catch (e) {
      // Handle error silently
    }
  }
}

/// Theme Mode Provider
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeModeState>((ref) {
  return ThemeModeNotifier();
});
