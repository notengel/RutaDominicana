import '../core/constants/app_constants.dart';
import '../models/category_model.dart';
import '../models/destination_model.dart';

/// Catálogo inicial de la aplicación: categorías y atractivos reales de la
/// República Dominicana. Las URLs de imágenes provienen de Wikimedia Commons.
class SeedData {
  const SeedData._();

  static const List<Category> categories = <Category>[
    Category(id: 'cascadas', name: AppConstants.categoryWaterfalls, iconName: 'waterfall'),
    Category(id: 'playas', name: AppConstants.categoryBeaches, iconName: 'beach'),
    Category(id: 'parques', name: AppConstants.categoryParks, iconName: 'forest'),
    Category(id: 'senderismo', name: AppConstants.categoryHiking, iconName: 'hiking'),
    Category(id: 'monumentos', name: AppConstants.categoryMonuments, iconName: 'museum'),
  ];

  static const String _damajaguaImage =
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Damajagua_Waterfall.jpg/960px-Damajagua_Waterfall.jpg';
  static const String _saonaImage =
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/Saona_Island_December_2020.jpg/960px-Saona_Island_December_2020.jpg';

  static final List<Destination> destinations = <Destination>[
    Destination(
      id: 'damajagua',
      title: 'Cascada de Damajagua',
      description: 'Sistema de 27 cascadas y pozas naturales en Imbert, Puerto Plata. Recorrido guiado entre rocas, toboganes naturales y aguas cristalinas.',
      category: AppConstants.categoryWaterfalls,
      imageUrls: <String>[
        _damajaguaImage,
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/27_Charcas_rio_Damajagua_-_panoramio.jpg/960px-27_Charcas_rio_Damajagua_-_panoramio.jpg',
      ],
      latitude: 19.6867,
      longitude: -70.7167,
      rating: 4.7,
    ),
    Destination(
      id: 'salto-el-limon',
      title: 'Salto El Limón',
      description: 'Cascada de más de 50 metros en Santa Bárbara de Samaná. Se llega a caballo o caminando entre plantaciones y luego se baja hasta la poza principal.',
      category: AppConstants.categoryWaterfalls,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3c/DOM_Santa_B%C3%A1rbara_de_Saman%C3%A1%2C_El_Lim%C3%B3n%2C_Monumento_Natural_Salto_El_Lim%C3%B3n_0017.jpg/960px-DOM_Santa_B%C3%A1rbara_de_Saman%C3%A1%2C_El_Lim%C3%B3n%2C_Monumento_Natural_Salto_El_Lim%C3%B3n_0017.jpg',
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/El_Limon.JPG/960px-El_Limon.JPG',
      ],
      latitude: 19.2790,
      longitude: -69.3140,
      rating: 4.6,
    ),
    Destination(
      id: 'playa-bavaro',
      title: 'Playa Bávaro',
      description: 'Una de las playas más conocidas de Punta Cana: arena blanca, palmeras y aguas turquesas. Ideal para nadar, descansar y practicar deportes acuáticos.',
      category: AppConstants.categoryBeaches,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/62/Playa_Bavaro.JPG/960px-Playa_Bavaro.JPG',
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f4/Playa_Bavaro_142.jpg/960px-Playa_Bavaro_142.jpg',
      ],
      latitude: 18.7660,
      longitude: -68.5360,
      rating: 4.6,
    ),
    Destination(
      id: 'isla-saona',
      title: 'Isla Saona',
      description: 'La isla más grande del Parque Nacional del Este. Famosa por sus playas de arena blanca, palmeras y el legendario Manto de Miel.',
      category: AppConstants.categoryBeaches,
      imageUrls: <String>[
        _saonaImage,
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/Isla_Saona_II.jpg/960px-Isla_Saona_II.jpg',
      ],
      latitude: 18.1500,
      longitude: -68.6830,
      rating: 4.8,
    ),
    Destination(
      id: 'bahia-de-las-aguilas',
      title: 'Bahía de las Águilas',
      description: 'Playa virgen en la Sierra de Bahoruco, dentro del Parque Nacional Sierra de Bahoruco. Agua transparente y casi sin construcciones.',
      category: AppConstants.categoryBeaches,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a0/Bahia_de_las_Aguilas.jpg/960px-Bahia_de_las_Aguilas.jpg',
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/93/Bahia_de_las_Aguilas_beach.jpg/960px-Bahia_de_las_Aguilas_beach.jpg',
      ],
      latitude: 18.1450,
      longitude: -71.4300,
      rating: 4.9,
    ),
    Destination(
      id: 'cayo-levantado',
      title: 'Cayo Levantado',
      description: 'Pequeña isla en la bahía de Samaná, conocida también como Isla Bacardí. Combinación de playa, palmeras y miradores hacia la bahía.',
      category: AppConstants.categoryBeaches,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/DomRep_Bacardi_Insel.jpg/960px-DomRep_Bacardi_Insel.jpg',
      ],
      latitude: 19.3000,
      longitude: -69.1800,
      rating: 4.5,
    ),
    Destination(
      id: 'playa-rincon',
      title: 'Playa Rincón',
      description: 'Playa de arena blanca y aguas calmadas en el norte de Samaná, rodeada de vegetación tropical y desembocadura de un río.',
      category: AppConstants.categoryBeaches,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Playa_Rinc%C3%B3n_December_2020_2.jpg/960px-Playa_Rinc%C3%B3n_December_2020_2.jpg',
      ],
      latitude: 19.3750,
      longitude: -69.3000,
      rating: 4.7,
    ),
    Destination(
      id: 'los-haitises',
      title: 'Parque Nacional Los Haitises',
      description: 'Área protegida de mogotes, cuevas con pictografías taínas y manglares. Se recorre principalmente en lancha por la bahía de Samaná.',
      category: AppConstants.categoryParks,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Los_Haitises_Park.jpeg/960px-Los_Haitises_Park.jpeg',
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e8/Los_Haitises_National_Park_-_Flickr_-_J_a_s_o_n_B_o_l_d_e_r_o.jpg/960px-Los_Haitises_National_Park_-_Flickr_-_J_a_s_o_n_B_o_l_d_e_r_o.jpg',
      ],
      latitude: 19.0660,
      longitude: -69.4680,
      rating: 4.6,
    ),
    Destination(
      id: 'parque-nacional-del-este',
      title: 'Parque Nacional del Este',
      description: 'Reserva natural en la costa sureste que incluye la Isla Saona, manglares, cuevas y playas de arena blanca.',
      category: AppConstants.categoryParks,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/39/Nationalpark_Del_Este.jpg/960px-Nationalpark_Del_Este.jpg',
        _saonaImage,
      ],
      latitude: 18.3000,
      longitude: -68.6500,
      rating: 4.5,
    ),
    Destination(
      id: 'pico-duarte',
      title: 'Pico Duarte',
      description: 'El punto más alto del Caribe, con 3,101 metros sobre el nivel del mar. Ruta de senderismo de varios días por la Cordillera Central.',
      category: AppConstants.categoryHiking,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Pico_Duarte.jpg/960px-Pico_Duarte.jpg',
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Pico_Duarte_Gipfelkreuz.jpg/960px-Pico_Duarte_Gipfelkreuz.jpg',
      ],
      latitude: 19.0236,
      longitude: -70.9939,
      rating: 4.8,
    ),
    Destination(
      id: 'jarabacoa',
      title: 'Jarabacoa',
      description: 'Valle de mountain bike, rafting y caminatas en la Cordillera Central. Clima fresco, ríos, cascadas y plantaciones de café.',
      category: AppConstants.categoryHiking,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b8/Cordillera_Central%2C_RD.JPG/960px-Cordillera_Central%2C_RD.JPG',
      ],
      latitude: 19.1030,
      longitude: -70.6110,
      rating: 4.4,
    ),
    Destination(
      id: 'ciudad-colonial',
      title: 'Ciudad Colonial de Santo Domingo',
      description: 'Primer asentamiento europeo permanente de América. Recorrido peatonal entre la Catedral Primada, el Alcázar de Colón y la Calle de las Damas.',
      category: AppConstants.categoryMonuments,
      imageUrls: <String>[
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/Aerial_view_Ciudad_Colonial_Santo_Domingo_09_2019_0067.jpg/960px-Aerial_view_Ciudad_Colonial_Santo_Domingo_09_2019_0067.jpg',
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Zona_Colonial_-_Santo_Domingo%2C_Dominican_Republic.jpg/960px-Zona_Colonial_-_Santo_Domingo%2C_Dominican_Republic.jpg',
      ],
      latitude: 18.4860,
      longitude: -69.9310,
      rating: 4.6,
    ),
  ];
}
