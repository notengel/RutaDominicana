# Respaldo de base de datos

El archivo [`init_database.sql`](./init_database.sql) es el respaldo de entrega de la
persistencia local de RutaDominicana.

- **Motor:** SQLite, gestionado desde Dart con el paquete `sqflite`.
- **Archivo en el dispositivo:** `ruta_dominicana.db` (dentro del directorio de bases
  de datos de la app).
- **Esquema:** `destinations`, `reviews` y `trip_lists`.
- **Contenido:** 12 atractivos turísticos reales de República Dominicana con
  descripción, categoría, coordenadas e imágenes de Wikimedia Commons. Las tablas
  `reviews` y `trip_lists` se entregan vacías porque las llena el usuario.

Los mismos 12 destinos están definidos en `lib/services/seed_data.dart`. Al iniciar
la app se llama a `LocalStorageService.instance.init()`, que crea las tablas y
precarga el catálogo solo si la base de datos está vacía. Por eso el respaldo y la
app contienen exactamente los mismos datos.

## Restaurar el respaldo en escritorio

```bash
sqlite3 ruta_dominicana.db < database/init_database.sql
```

El script usa `CREATE TABLE IF NOT EXISTS` e `INSERT OR IGNORE`, por lo que puede
ejecutarse más de una vez sin duplicar destinos ni perder reseñas existentes.

## Regenerar el script

Si se modifican los destinos en `seed_data.dart`, vuelve a generar el SQL para que
el respaldo siga coincidiendo; no edites ambos por separado.
