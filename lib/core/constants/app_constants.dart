/// Rutas, textos fijos y claves de almacenamiento usados en toda la aplicación.
class AppConstants {
  const AppConstants._();

  /// Nombre y versión de la base de datos local (SQLite).
  static const String databaseName = 'ruta_dominicana.db';
  static const int databaseVersion = 1;

  /// Tablas gestionadas por [LocalStorageService].
  static const String tableDestinations = 'destinations';
  static const String tableReviews = 'reviews';
  static const String tableTripLists = 'trip_lists';

  /// Clave de SharedPreferences donde se guarda el ThemeMode ('light', 'dark', 'system').
  static const String themeModeKey = 'theme_mode';

  /// Categorías oficiales del catálogo turístico.
  static const String categoryWaterfalls = 'Cascadas';
  static const String categoryBeaches = 'Playas';
  static const String categoryParks = 'Parques Nacionales';
  static const String categoryHiking = 'Senderismo';
  static const String categoryMonuments = 'Monumentos';

  static const List<String> categories = <String>[
    categoryWaterfalls,
    categoryBeaches,
    categoryParks,
    categoryHiking,
    categoryMonuments,
  ];
}
