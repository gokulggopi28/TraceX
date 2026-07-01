import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Controls light/dark theme toggling across the app.
/// Persisted via GetX so it survives navigation.
class ThemeController extends GetxController {
  final _isDarkMode = false.obs;

  bool get isDarkMode => _isDarkMode.value;
  ThemeMode get themeMode => _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  /// Toggle between light and dark themes.
  void toggleTheme() {
    _isDarkMode.value = !_isDarkMode.value;
    Get.changeThemeMode(_isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  /// Set a specific theme mode.
  void setDarkMode(bool value) {
    _isDarkMode.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  /// Icon for the current theme state (for toggle buttons).
  IconData get themeIcon =>
      _isDarkMode.value ? Icons.light_mode_rounded : Icons.dark_mode_rounded;

  /// Tooltip text for the theme toggle.
  String get themeTooltip =>
      _isDarkMode.value ? 'Switch to Light Mode' : 'Switch to Dark Mode';
}
