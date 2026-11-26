/// Opinión publicada por un usuario sobre un destino turístico.
class Review {
  final String id;
  final String destinationId;
  final String userName;
  final String comment;
  /// Calificación de 1 a 5 estrellas.
  final int rating;
  final DateTime date;

  Review({
    required String id,
    required String destinationId,
    required String userName,
    required String comment,
    required int rating,
    required DateTime date,
  })  : id = id,
        destinationId = destinationId,
        userName = userName,
        comment = comment,
        rating = _validateRating(rating),
        date = date;

  static int _validateRating(int value) {
    if (value < 1 || value > 5) {
      throw ArgumentError.value(value, 'rating', 'Debe estar entre 1 y 5');
    }
    return value;
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: (map['id'] ?? '').toString(),
      destinationId: (map['destination_id'] ?? map['destinationId'] ?? '').toString(),
      userName: (map['user_name'] ?? map['userName'] ?? '').toString(),
      comment: (map['comment'] ?? '').toString(),
      rating: _asInt(map['rating'] ?? map['stars']),
      date: _asDate(map['date']),
    );
  }

  factory Review.fromJson(Map<String, dynamic> json) => Review.fromMap(json);

  static int _asInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static DateTime _asDate(Object? value) {
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  /// Mapa listo para insertar en la tabla `reviews`.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'destination_id': destinationId,
        'user_name': userName,
        'comment': comment,
        'rating': rating,
        'date': date.toIso8601String(),
      };

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'destinationId': destinationId,
        'userName': userName,
        'comment': comment,
        'rating': rating,
        'date': date.toIso8601String(),
      };

  Review copyWith({
    String? id,
    String? destinationId,
    String? userName,
    String? comment,
    int? rating,
    DateTime? date,
  }) {
    return Review(
      id: id ?? this.id,
      destinationId: destinationId ?? this.destinationId,
      userName: userName ?? this.userName,
      comment: comment ?? this.comment,
      rating: rating ?? this.rating,
      date: date ?? this.date,
    );
  }

  @override
  String toString() =>
      'Review(id: $id, destinationId: $destinationId, rating: $rating)';
}
