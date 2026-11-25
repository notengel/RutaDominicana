import 'package:flutter/material.dart';
// Cambio dinámico entre Modo Claro y Oscuro
class ThemeViewModel extends ChangeNotifier {}

// esto es simplemente un valor temporal para que la app pueda compilar
ThemeMode get themeMode => ThemeMode.light;
