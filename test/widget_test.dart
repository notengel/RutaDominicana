import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ruta_dominicana/core/constants/app_constants.dart';
import 'package:ruta_dominicana/services/theme_preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('el tema elegido se conserva al volver a crear el servicio', () async {
    final service = await ThemePreferencesService.create();
    expect(await service.getThemeMode(), ThemeMode.light);

    await service.setThemeMode(ThemeMode.dark);

    final restartedApp = await ThemePreferencesService.create();
    expect(await restartedApp.getThemeMode(), ThemeMode.dark);
    expect(await restartedApp.isDarkMode(), isTrue);
  });

  test('la preferencia se guarda bajo la clave esperada', () async {
    final service = await ThemePreferencesService.create();
    await service.setThemeMode(ThemeMode.system);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(AppConstants.themeModeKey), 'system');
  });
}
