-- ============================================================================
-- RutaDominicana - Respaldo / script de inicializacion de la base de datos
-- ----------------------------------------------------------------------------
-- Motor: SQLite (paquete sqflite). Nombre del archivo en el dispositivo:
--   ruta_dominicana.db
-- Este script coincide con el esquema creado por LocalStorageService y con los
-- destinos definidos en lib/services/seed_data.dart (12 atractivos turisticos).
-- Ejecutar con: sqlite3 ruta_dominicana.db < init_database.sql
-- ============================================================================

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS destinations (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  image_urls TEXT NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  rating REAL NOT NULL DEFAULT 0,
  is_favorite INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS reviews (
  id TEXT PRIMARY KEY,
  destination_id TEXT NOT NULL,
  user_name TEXT NOT NULL,
  comment TEXT NOT NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  date TEXT NOT NULL,
  FOREIGN KEY (destination_id) REFERENCES destinations(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS trip_lists (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  destination_ids TEXT NOT NULL,
  created_at TEXT NOT NULL
);

-- Las reseñas y listas se crean vacias: el usuario las genera desde la app.
-- Los destinos se insertan solo si no existen (idempotente).

INSERT OR IGNORE INTO destinations
  (id, title, description, category, image_urls, latitude, longitude, rating, is_favorite)
VALUES
  ('damajagua', 'Cascada de Damajagua', 'Sistema de 27 cascadas y pozas naturales en Imbert, Puerto Plata. Recorrido guiado entre rocas, toboganes naturales y aguas cristalinas.', 'Cascadas', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Damajagua_Waterfall.jpg/960px-Damajagua_Waterfall.jpg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/27_Charcas_rio_Damajagua_-_panoramio.jpg/960px-27_Charcas_rio_Damajagua_-_panoramio.jpg"]', 19.6867, -70.7167, 4.7, 0),
  ('salto-el-limon', 'Salto El Limón', 'Cascada de más de 50 metros en Santa Bárbara de Samaná. Se llega a caballo o caminando entre plantaciones y luego se baja hasta la poza principal.', 'Cascadas', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3c/DOM_Santa_B%C3%A1rbara_de_Saman%C3%A1%2C_El_Lim%C3%B3n%2C_Monumento_Natural_Salto_El_Lim%C3%B3n_0017.jpg/960px-DOM_Santa_B%C3%A1rbara_de_Saman%C3%A1%2C_El_Lim%C3%B3n%2C_Monumento_Natural_Salto_El_Lim%C3%B3n_0017.jpg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/El_Limon.JPG/960px-El_Limon.JPG"]', 19.2790, -69.3140, 4.6, 0),
  ('playa-bavaro', 'Playa Bávaro', 'Una de las playas más conocidas de Punta Cana: arena blanca, palmeras y aguas turquesas. Ideal para nadar, descansar y practicar deportes acuáticos.', 'Playas', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/6/62/Playa_Bavaro.JPG/960px-Playa_Bavaro.JPG", "https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f4/Playa_Bavaro_142.jpg/960px-Playa_Bavaro_142.jpg"]', 18.7660, -68.5360, 4.6, 0),
  ('isla-saona', 'Isla Saona', 'La isla más grande del Parque Nacional del Este. Famosa por sus playas de arena blanca, palmeras y el legendario Manto de Miel.', 'Playas', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/Saona_Island_December_2020.jpg/960px-Saona_Island_December_2020.jpg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/Isla_Saona_II.jpg/960px-Isla_Saona_II.jpg"]', 18.1500, -68.6830, 4.8, 0),
  ('bahia-de-las-aguilas', 'Bahía de las Águilas', 'Playa virgen en la Sierra de Bahoruco, dentro del Parque Nacional Sierra de Bahoruco. Agua transparente y casi sin construcciones.', 'Playas', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a0/Bahia_de_las_Aguilas.jpg/960px-Bahia_de_las_Aguilas.jpg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/9/93/Bahia_de_las_Aguilas_beach.jpg/960px-Bahia_de_las_Aguilas_beach.jpg"]', 18.1450, -71.4300, 4.9, 0),
  ('cayo-levantado', 'Cayo Levantado', 'Pequeña isla en la bahía de Samaná, conocida también como Isla Bacardí. Combinación de playa, palmeras y miradores hacia la bahía.', 'Playas', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/DomRep_Bacardi_Insel.jpg/960px-DomRep_Bacardi_Insel.jpg"]', 19.3000, -69.1800, 4.5, 0),
  ('playa-rincon', 'Playa Rincón', 'Playa de arena blanca y aguas calmadas en el norte de Samaná, rodeada de vegetación tropical y desembocadura de un río.', 'Playas', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Playa_Rinc%C3%B3n_December_2020_2.jpg/960px-Playa_Rinc%C3%B3n_December_2020_2.jpg"]', 19.3750, -69.3000, 4.7, 0),
  ('los-haitises', 'Parque Nacional Los Haitises', 'Área protegida de mogotes, cuevas con pictografías taínas y manglares. Se recorre principalmente en lancha por la bahía de Samaná.', 'Parques Nacionales', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Los_Haitises_Park.jpeg/960px-Los_Haitises_Park.jpeg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e8/Los_Haitises_National_Park_-_Flickr_-_J_a_s_o_n_B_o_l_d_e_r_o.jpg/960px-Los_Haitises_National_Park_-_Flickr_-_J_a_s_o_n_B_o_l_d_e_r_o.jpg"]', 19.0660, -69.4680, 4.6, 0),
  ('parque-nacional-del-este', 'Parque Nacional del Este', 'Reserva natural en la costa sureste que incluye la Isla Saona, manglares, cuevas y playas de arena blanca.', 'Parques Nacionales', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/3/39/Nationalpark_Del_Este.jpg/960px-Nationalpark_Del_Este.jpg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/Saona_Island_December_2020.jpg/960px-Saona_Island_December_2020.jpg"]', 18.3000, -68.6500, 4.5, 0),
  ('pico-duarte', 'Pico Duarte', 'El punto más alto del Caribe, con 3,101 metros sobre el nivel del mar. Ruta de senderismo de varios días por la Cordillera Central.', 'Senderismo', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Pico_Duarte.jpg/960px-Pico_Duarte.jpg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Pico_Duarte_Gipfelkreuz.jpg/960px-Pico_Duarte_Gipfelkreuz.jpg"]', 19.0236, -70.9939, 4.8, 0),
  ('jarabacoa', 'Jarabacoa', 'Valle de mountain bike, rafting y caminatas en la Cordillera Central. Clima fresco, ríos, cascadas y plantaciones de café.', 'Senderismo', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b8/Cordillera_Central%2C_RD.JPG/960px-Cordillera_Central%2C_RD.JPG"]', 19.1030, -70.6110, 4.4, 0),
  ('ciudad-colonial', 'Ciudad Colonial de Santo Domingo', 'Primer asentamiento europeo permanente de América. Recorrido peatonal entre la Catedral Primada, el Alcázar de Colón y la Calle de las Damas.', 'Monumentos', '["https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/Aerial_view_Ciudad_Colonial_Santo_Domingo_09_2019_0067.jpg/960px-Aerial_view_Ciudad_Colonial_Santo_Domingo_09_2019_0067.jpg", "https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Zona_Colonial_-_Santo_Domingo%2C_Dominican_Republic.jpg/960px-Zona_Colonial_-_Santo_Domingo%2C_Dominican_Republic.jpg"]', 18.4860, -69.9310, 4.6, 0);
