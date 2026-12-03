import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../models/destination_model.dart';
import '../models/review_model.dart';
import '../models/trip_list_model.dart';
import 'seed_data.dart';

/// Persistencia local (SQLite) de destinos, reseñas y listas de viajes.
///
/// Expone operaciones CRUD simples para que los ViewModels no necesiten
/// conocer detalles de la base de datos. La app funciona sin conexión porque
/// todo se lee y se escribe en el dispositivo.
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;

    final databasesPath = await getDatabasesPath();
    final dbPath = p.join(databasesPath, AppConstants.databaseName);
    final db = await openDatabase(
      dbPath,
      version: AppConstants.databaseVersion,
      onCreate: _createTables,
      onUpgrade: _migrate,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
    _database = db;
    return db;
  }

  /// Abre la base de datos y precarga el catálogo inicial si está vacía.
  Future<void> init({bool seedDefaults = true}) async {
    await database;
    if (seedDefaults) {
      await seedDestinationsIfEmpty(SeedData.destinations);
    }
    await _refreshAllDestinationRatings();
  }

  Future<void> _refreshAllDestinationRatings() async {
    final db = await database;
    await db.execute('''
      UPDATE ${AppConstants.tableDestinations}
      SET rating = (
        SELECT AVG(rating)
        FROM ${AppConstants.tableReviews}
        WHERE destination_id = ${AppConstants.tableDestinations}.id
      )
      WHERE EXISTS (
        SELECT 1
        FROM ${AppConstants.tableReviews}
        WHERE destination_id = ${AppConstants.tableDestinations}.id
      )
    ''');
  }

  Future<void> _refreshDestinationRating(
    DatabaseExecutor executor,
    String destinationId,
  ) async {
    await executor.rawUpdate(
      '''
      UPDATE ${AppConstants.tableDestinations}
      SET rating = (
        SELECT AVG(rating)
        FROM ${AppConstants.tableReviews}
        WHERE destination_id = ?
      )
      WHERE id = ?
      ''',
      <Object?>[destinationId, destinationId],
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  /// Identificador único para registros creados por el usuario.
  static String generateId() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final random = Random().nextInt(1 << 32).toRadixString(36);
    return '$timestamp-$random';
  }

  static Map<String, dynamic> _row(Map<String, Object?> row) =>
      Map<String, dynamic>.from(row);

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${AppConstants.tableDestinations} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        image_urls TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        rating REAL NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${AppConstants.tableReviews} (
        id TEXT PRIMARY KEY,
        destination_id TEXT NOT NULL,
        user_name TEXT NOT NULL,
        comment TEXT NOT NULL,
        rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
        date TEXT NOT NULL,
        FOREIGN KEY (destination_id)
          REFERENCES ${AppConstants.tableDestinations}(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${AppConstants.tableTripLists} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        destination_ids TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  /// Aplica las migraciones de forma incremental y sin perder datos.
  ///
  /// Cada bloque se ejecuta solo al cruzar la versión indicada; al aumentar
  /// [AppConstants.databaseVersion] se agrega aquí el `ALTER TABLE` (o la
  /// copia a una tabla temporal) correspondiente. [_createTables] usa
  /// `CREATE TABLE IF NOT EXISTS`, por lo que conserva las filas existentes:
  /// reseñas, favoritos y listas del usuario sobreviven a la actualización.
  Future<void> _migrate(Database db, int oldVersion, int newVersion) async {
    // Se ejecuta un paso por cada versión cruzada, en orden y una sola vez.
    for (var version = oldVersion + 1; version <= newVersion; version++) {
      switch (version) {
        // Al subir databaseVersion, agregar un caso con el cambio de esquema:
        // case 2:
        //   await db.execute('ALTER TABLE ... ADD COLUMN ...');
        //   break;
        default:
          break;
      }
    }
    await _createTables(db, newVersion);
  }

  // ---------------------------------------------------------------------------
  // Destinos
  // ---------------------------------------------------------------------------

  Future<int> countDestinations() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM ${AppConstants.tableDestinations}',
    );
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<int> insertDestination(Destination destination) async {
    final db = await database;
    return db.insert(AppConstants.tableDestinations, Map<String, Object?>.from(destination.toMap()));
  }

  Future<Destination?> getDestination(String id) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableDestinations,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Destination.fromMap(_row(rows.first));
  }

  Future<List<Destination>> getAllDestinations() async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableDestinations,
      orderBy: 'title ASC',
    );
    return rows.map((row) => Destination.fromMap(_row(row))).toList(growable: false);
  }

  Future<List<Destination>> getDestinationsByCategory(String category) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableDestinations,
      where: 'category = ?',
      whereArgs: <Object?>[category],
      orderBy: 'title ASC',
    );
    return rows.map((row) => Destination.fromMap(_row(row))).toList(growable: false);
  }

  /// Búsqueda por nombre, descripción o categoría.
  Future<List<Destination>> searchDestinations(String query) async {
    final db = await database;
    final pattern = '%${query.trim()}%';
    final rows = await db.query(
      AppConstants.tableDestinations,
      where: 'title LIKE ? OR description LIKE ? OR category LIKE ?',
      whereArgs: <Object?>[pattern, pattern, pattern],
      orderBy: 'title ASC',
    );
    return rows.map((row) => Destination.fromMap(_row(row))).toList(growable: false);
  }

  Future<int> updateDestination(Destination destination) async {
    final db = await database;
    return db.update(
      AppConstants.tableDestinations,
      Map<String, Object?>.from(destination.toMap()),
      where: 'id = ?',
      whereArgs: <Object?>[destination.id],
    );
  }

  Future<int> deleteDestination(String id) async {
    final db = await database;
    return db.delete(
      AppConstants.tableDestinations,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Inserta el catálogo inicial solo la primera vez que se abre la BD.
  Future<int> seedDestinationsIfEmpty(List<Destination> destinations) async {
    if (destinations.isEmpty || await countDestinations() > 0) return 0;

    final db = await database;
    final batch = db.batch();
    for (final destination in destinations) {
      batch.insert(
        AppConstants.tableDestinations,
        Map<String, Object?>.from(destination.toMap()),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    final results = await batch.commit();
    return results.length;
  }

  // ---------------------------------------------------------------------------
  // Reseñas
  // ---------------------------------------------------------------------------

  Future<int> insertReview(Review review) async {
    final db = await database;
    return db.transaction((transaction) async {
      final id = await transaction.insert(
        AppConstants.tableReviews,
        Map<String, Object?>.from(review.toMap()),
      );
      await _refreshDestinationRating(transaction, review.destinationId);
      return id;
    });
  }

  Future<List<Review>> getReviews(String destinationId) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableReviews,
      where: 'destination_id = ?',
      whereArgs: <Object?>[destinationId],
      orderBy: 'date DESC',
    );
    return rows.map((row) => Review.fromMap(_row(row))).toList(growable: false);
  }

  Future<List<Review>> getAllReviews() async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableReviews,
      orderBy: 'date DESC',
    );
    return rows.map((row) => Review.fromMap(_row(row))).toList(growable: false);
  }

  Future<int> updateReview(Review review) async {
    final db = await database;
    return db.update(
      AppConstants.tableReviews,
      Map<String, Object?>.from(review.toMap()),
      where: 'id = ?',
      whereArgs: <Object?>[review.id],
    );
  }

  Future<int> deleteReview(String id) async {
    final db = await database;
    return db.delete(
      AppConstants.tableReviews,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Promedio de estrellas de un destino (0 cuando no tiene reseñas).
  Future<double> getAverageRating(String destinationId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT AVG(rating) AS average FROM ${AppConstants.tableReviews} '
      'WHERE destination_id = ?',
      <Object?>[destinationId],
    );
    final value = rows.first['average'];
    if (value == null) return 0;
    return (value as num).toDouble();
  }

  // ---------------------------------------------------------------------------
  // Listas personalizadas ("Mis próximos destinos")
  // ---------------------------------------------------------------------------

  Future<int> insertTripList(TripList tripList) async {
    final db = await database;
    return db.insert(AppConstants.tableTripLists, Map<String, Object?>.from(tripList.toMap()));
  }

  Future<TripList?> getTripList(String id) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableTripLists,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TripList.fromMap(_row(rows.first));
  }

  Future<List<TripList>> getTripLists() async {
    final db = await database;
    final rows = await db.query(
      AppConstants.tableTripLists,
      orderBy: 'created_at ASC',
    );
    return rows.map((row) => TripList.fromMap(_row(row))).toList(growable: false);
  }

  Future<int> updateTripList(TripList tripList) async {
    final db = await database;
    return db.update(
      AppConstants.tableTripLists,
      Map<String, Object?>.from(tripList.toMap()),
      where: 'id = ?',
      whereArgs: <Object?>[tripList.id],
    );
  }

  Future<int> deleteTripList(String id) async {
    final db = await database;
    return db.delete(
      AppConstants.tableTripLists,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<TripList?> addDestinationToList(String listId, String destinationId) async {
    final list = await getTripList(listId);
    if (list == null) return null;
    final updated = list.addDestination(destinationId);
    if (identical(updated, list)) return list;
    await updateTripList(updated);
    return updated;
  }

  Future<TripList?> removeDestinationFromList(
    String listId,
    String destinationId,
  ) async {
    final list = await getTripList(listId);
    if (list == null) return null;
    final updated = list.removeDestination(destinationId);
    if (identical(updated, list)) return list;
    await updateTripList(updated);
    return updated;
  }

  /// Borra toda la información local (útil para pruebas y reinicio de datos).
  Future<void> clearAll() async {
    final db = await database;
    final batch = db.batch();
    batch.delete(AppConstants.tableReviews);
    batch.delete(AppConstants.tableTripLists);
    batch.delete(AppConstants.tableDestinations);
    await batch.commit(noResult: true);
  }
}
