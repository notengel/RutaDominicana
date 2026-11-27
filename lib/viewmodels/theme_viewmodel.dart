import 'package:flutter/material.dart';

import '../services/theme_preferences_service.dart';

/// Estado del tema: cada cambio se persiste en el dispositivo.
class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._preferences);

  final ThemePreferencesService _preferences;

  ThemeMode _themeMode = ThemeMode.light;
  bool _isReady = false;

  ThemeMode get themeMode => _themeMode;
  bool get isReady => _isReady;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Carga la preferencia guardada al iniciar la aplicación.
  Future<void> load() async {
    _themeMode = await _preferences.getThemeMode();
    _isReady = true;
    notifyListeners();
  }

  /// Cambia el tema y lo guarda para la próxima apertura.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode && _isReady) return;
    _themeMode = mode;
    _isReady = true;
    notifyListeners();
    await _preferences.setThemeMode(mode);
  }

  Future<void> toggleDarkMode() =>
      setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);
}
