import 'dart:convert';

/// Atractivo turístico de República Dominicana.
///
/// Es inmutable: [copyWith] devuelve una nueva instancia en lugar de modificar
/// el objeto original. Las listas se copian para evitar mutaciones externas.
class Destination {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> imageUrls;
  final double latitude;
  final double longitude;
  final double rating;
  final bool isFavorite;

  Destination({
    required String id,
    required String title,
    required String description,
    required String category,
    List<String> imageUrls = const <String>[],
    required double latitude,
    required double longitude,
    double rating = 0,
    bool isFavorite = false,
  })  : id = id,
        title = title,
        description = description,
        category = category,
        imageUrls = List<String>.unmodifiable(imageUrls),
        latitude = _validateLatitude(latitude),
        longitude = _validateLongitude(longitude),
        rating = _validateRating(rating),
        isFavorite = isFavorite;

  static double _validateLatitude(double value) {
    if (value < -90 || value > 90) {
      throw ArgumentError.value(value, 'latitude', 'Debe estar entre -90 y 90');
    }
    return value;
  }

  static double _validateLongitude(double value) {
    if (value < -180 || value > 180) {
      throw ArgumentError.value(value, 'longitude', 'Debe estar entre -180 y 180');
    }
    return value;
  }

  static double _validateRating(double value) {
    if (value < 0 || value > 5) {
      throw ArgumentError.value(value, 'rating', 'Debe estar entre 0 y 5');
    }
    return value;
  }

  /// Convierte una fila de SQLite (snake_case) o un JSON equivalente en [Destination].
  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      imageUrls: _decodeImageUrls(map['image_urls'] ?? map['imageUrls']),
      latitude: _asDouble(map['latitude']),
      longitude: _asDouble(map['longitude']),
      rating: _asDouble(map['rating']),
      isFavorite: _asBool(map['is_favorite'] ?? map['isFavorite']),
    );
  }

  factory Destination.fromJson(Map<String, dynamic> json) =>
      Destination.fromMap(json);

  static List<String> _decodeImageUrls(Object? value) {
    if (value == null) return const <String>[];
    if (value is List) {
      return value.map((item) => item.toString()).toList(growable: false);
    }
    if (value is String && value.isNotEmpty) {
      final decoded = jsonDecode(value);
      if (decoded is List) {
        return decoded.map((item) => item.toString()).toList(growable: false);
      }
    }
    return const <String>[];
  }

  static double _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static bool _asBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return value.toString() == '1' || value.toString().toLowerCase() == 'true';
  }

  /// Mapa listo para insertar en la tabla `destinations`.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'image_urls': jsonEncode(imageUrls),
        'latitude': latitude,
        'longitude': longitude,
        'rating': rating,
        'is_favorite': isFavorite ? 1 : 0,
      };

  /// Representación JSON con nombres en camelCase para uso fuera de la BD.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'imageUrls': imageUrls,
        'latitude': latitude,
        'longitude': longitude,
        'rating': rating,
        'isFavorite': isFavorite,
      };

  /// Copia inmutable con los campos indicados reemplazados.
  Destination copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    List<String>? imageUrls,
    double? latitude,
    double? longitude,
    double? rating,
    bool? isFavorite,
  }) {
    return Destination(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      imageUrls: imageUrls ?? this.imageUrls,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  String toString() =>
      'Destination(id: $id, title: $title, category: $category, rating: $rating)';
}
