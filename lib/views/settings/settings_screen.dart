import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/theme_viewmodel.dart';

/// Preferencias del usuario: interruptor Claro/Oscuro persistente.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeViewModel>();

    return ListView(
      children: <Widget>[
        SwitchListTile(
          title: const Text('Modo oscuro'),
          subtitle: const Text('Tu elección se guarda en el dispositivo.'),
          value: theme.isDarkMode,
          onChanged: (enabled) => theme.setThemeMode(
            enabled ? ThemeMode.dark : ThemeMode.light,
          ),
        ),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('RutaDominicana'),
          subtitle: Text('Guía turística offline de República Dominicana'),
        ),
      ],
    );
  }
}
