import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/map_viewmodel.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_screen.dart';
import '../map/map_screen.dart';
import '../settings/settings_screen.dart';

/// Contenedor principal con BottomNavigationBar.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    MapScreen(),
    FavoritesScreen(),
    SettingsScreen(),
  ];

  static const List<String> _titles = <String>[
    'Explorar',
    'Mapa',
    'Mis viajes',
    'Ajustes',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index == 1) {
            context.read<MapViewModel>().load();
          } else if (index == 2) {
            context.read<FavoritesViewModel>().load();
          }
          setState(() => _selectedIndex = index);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Mis viajes',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
