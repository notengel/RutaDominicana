import 'dart:convert';

/// Lista personalizada "Mis próximos destinos".
class TripList {
  final String id;
  final String name;
  final List<String> destinationIds;
  final DateTime createdAt;

  TripList({
    required this.id,
    required this.name,
    List<String> destinationIds = const <String>[],
    required this.createdAt,
  }) : destinationIds = List<String>.unmodifiable(destinationIds);

  factory TripList.fromMap(Map<String, dynamic> map) {
    return TripList(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      destinationIds: _decodeIds(map['destination_ids'] ?? map['destinationIds']),
      createdAt: _asDate(map['created_at'] ?? map['createdAt']),
    );
  }

  factory TripList.fromJson(Map<String, dynamic> json) => TripList.fromMap(json);

  static List<String> _decodeIds(Object? value) {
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

  static DateTime _asDate(Object? value) {
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  /// Mapa listo para insertar en la tabla `trip_lists`.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name': name,
        'destination_ids': jsonEncode(destinationIds),
        'created_at': createdAt.toIso8601String(),
      };

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'destinationIds': destinationIds,
        'createdAt': createdAt.toIso8601String(),
      };

  TripList copyWith({
    String? id,
    String? name,
    List<String>? destinationIds,
    DateTime? createdAt,
  }) {
    return TripList(
      id: id ?? this.id,
      name: name ?? this.name,
      destinationIds: destinationIds ?? this.destinationIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool containsDestination(String destinationId) =>
      destinationIds.contains(destinationId);

  /// Devuelve una nueva lista con el destino agregado (sin duplicados).
  TripList addDestination(String destinationId) {
    if (containsDestination(destinationId)) return this;
    return copyWith(destinationIds: <String>[...destinationIds, destinationId]);
  }

  /// Devuelve una nueva lista sin el destino indicado.
  TripList removeDestination(String destinationId) {
    if (!containsDestination(destinationId)) return this;
    return copyWith(
      destinationIds: destinationIds
          .where((item) => item != destinationId)
          .toList(growable: false),
    );
  }

  @override
  String toString() =>
      'TripList(id: $id, name: $name, destinations: ${destinationIds.length})';
}
