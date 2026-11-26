import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

/// Persiste la preferencia de tema (claro / oscuro / sistema) en el dispositivo.
class ThemePreferencesService {
  final SharedPreferences _preferences;

  ThemePreferencesService(this._preferences);

  /// Fábrica asíncrona: SharedPreferences.getInstance() debe ser awaited.
  static Future<ThemePreferencesService> create() async {
    final preferences = await SharedPreferences.getInstance();
    return ThemePreferencesService(preferences);
  }

  /// Devuelve el modo guardado. Por defecto, modo claro.
  Future<ThemeMode> getThemeMode() async {
    final value = _preferences.getString(AppConstants.themeModeKey);
    if (value == null) return ThemeMode.light;

    for (final mode in ThemeMode.values) {
      if (mode.name == value) return mode;
    }
    return ThemeMode.light;
  }

  /// Guarda el modo elegido para que se conserve al reiniciar la app.
  Future<void> setThemeMode(ThemeMode mode) async {
    await _preferences.setString(AppConstants.themeModeKey, mode.name);
  }

  Future<bool> isDarkMode() async =>
      (await getThemeMode()) == ThemeMode.dark;

  /// Útil para pruebas o para restaurar la configuración de fábrica.
  Future<void> clear() async {
    await _preferences.remove(AppConstants.themeModeKey);
  }
}
