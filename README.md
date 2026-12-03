# RutaDominicana
 
Guía interactiva de turismo para República Dominicana. App móvil Android desarrollada en Flutter para explorar cascadas, playas, parques nacionales, rutas de senderismo y monumentos.
 
## Funcionalidades
 
- **Explorar:** carruseles, búsqueda por nombre o provincia y filtros por categoría.
- **Mapa interactivo:** marcadores por categoría, geolocalización y distancia al destino.
- **Detalle y reseñas:** galería de fotos, calificación de 1 a 5 estrellas y promedio automático.
- **Favoritos y listas:** destinos guardados y listas personalizadas "Mis Próximos Destinos".
- **Modo claro y oscuro:** persistente en el dispositivo.
- **Funciona sin conexión:** datos almacenados en base de datos local.
## Arquitectura
 
Patrón MVVM con `provider`.
 
```
lib/
├── core/         # Constantes, tema y validadores
├── models/       # Destination, Review, TripList, Category
├── services/     # LocalStorage, Location, ThemePreferences
├── viewmodels/   # Lógica de negocio y estado
└── views/        # Pantallas y widgets
```
 
## Tecnologías
 
Flutter, Dart, provider, sqflite, shared_preferences, geolocator, flutter_map.
 
## Cómo ejecutar
 
```bash
git clone <url-del-repositorio>
cd ruta_dominicana
flutter pub get
flutter run
```
 
Para generar el APK:
 
```bash
flutter build apk --release
```
 
El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.
 
## Base de datos

La persistencia local usa SQLite (`sqflite`) con tres tablas: `destinations`, `reviews` y `trip_lists`. `LocalStorageService` expone el CRUD para los ViewModels e inicializa el catálogo con 12 destinos reales de República Dominicana definidos en `lib/services/seed_data.dart`.

El script de respaldo está en `database/init_database.sql` y coincide con esos datos iniciales; su uso se explica en `database/README.md`.
 
## Equipo
 
| Integrante | Matrícula | Responsabilidad |
|---|---|---|
| Mariely Florian | 2025-1184| Arquitectura, ViewModels y vistas principales |
| Victor Contreras | 2025-1135| Modelos y base de datos local |
| Engel Acosta | 2025-0037| Mapa y geolocalización |
| Rosmely Gomez | 2025-0062| UI/UX, tema oscuro, listas y documentación |
 
Proyecto final Desarrollo de aplicaciones Moviles· ITLA
 
