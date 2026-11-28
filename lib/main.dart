import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'services/local_storage_service.dart';
import 'services/theme_preferences_service.dart';
import 'viewmodels/destination_detail_viewmodel.dart';
import 'viewmodels/favorites_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/review_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'views/navigation/main_navigation_screen.dart';
import 'viewmodels/map_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalStorageService.instance;
  await storage.init();

  final themePreferences = await ThemePreferencesService.create();
  final themeViewModel = ThemeViewModel(themePreferences);
  await themeViewModel.load();

  runApp(RutaDominicanaApp(
    storage: storage,
    themeViewModel: themeViewModel,
  ));
}

/// Raíz de la app: inyecta los ViewModels y aplica el tema guardado.
class RutaDominicanaApp extends StatelessWidget {
  const RutaDominicanaApp({
    super.key,
    required this.storage,
    required this.themeViewModel,
  });

  final LocalStorageService storage;
  final ThemeViewModel themeViewModel;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeViewModel),
        ChangeNotifierProvider(create: (_) => HomeViewModel(storage)..load()),
        ChangeNotifierProvider(create: (_) => FavoritesViewModel(storage)..load()),
        ChangeNotifierProvider(create: (_) => ReviewViewModel(storage)),
        ChangeNotifierProvider(create: (_) => MapViewModel(storage)..load()),
        ChangeNotifierProvider(
          create: (_) => DestinationDetailViewModel(storage),

        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'RutaDominicana',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: theme.themeMode,
            home: const MainNavigationScreen(),
          );
        },
      ),
    );
  }
}
