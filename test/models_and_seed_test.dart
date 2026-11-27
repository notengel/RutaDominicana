import 'package:flutter_test/flutter_test.dart';
import 'package:ruta_dominicana/core/constants/app_constants.dart';
import 'package:ruta_dominicana/models/destination_model.dart';
import 'package:ruta_dominicana/models/review_model.dart';
import 'package:ruta_dominicana/models/trip_list_model.dart';
import 'package:ruta_dominicana/services/seed_data.dart';

void main() {
  group('Destination', () {
    final destination = Destination(
      id: 'damajagua',
      title: 'Cascada de Damajagua',
      description: '27 cascadas en Puerto Plata',
      category: AppConstants.categoryWaterfalls,
      imageUrls: const <String>['https://example.com/1.jpg', 'https://example.com/2.jpg'],
      latitude: 19.6867,
      longitude: -70.7167,
      rating: 4.7,
    );

    test('toMap y fromMap conservan todos los campos', () {
      final restored = Destination.fromMap(destination.toMap());

      expect(restored.id, destination.id);
      expect(restored.title, destination.title);
      expect(restored.description, destination.description);
      expect(restored.category, destination.category);
      expect(restored.imageUrls, destination.imageUrls);
      expect(restored.latitude, destination.latitude);
      expect(restored.longitude, destination.longitude);
      expect(restored.rating, destination.rating);
      expect(restored.isFavorite, destination.isFavorite);
    });

    test('copyWith devuelve una copia sin mutar el original', () {
      final updated = destination.copyWith(isFavorite: true, rating: 4.8);

      expect(destination.isFavorite, isFalse);
      expect(destination.rating, 4.7);
      expect(updated.isFavorite, isTrue);
      expect(updated.rating, 4.8);
      expect(updated.id, destination.id);
    });

    test('rechaza coordenadas fuera de rango', () {
      expect(
        () => Destination(
          id: 'x',
          title: 'x',
          description: 'x',
          category: 'x',
          latitude: 100,
          longitude: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Review', () {
    test('serializa fecha y calificación', () {
      final review = Review(
        id: 'r1',
        destinationId: 'damajagua',
        userName: 'Ana',
        comment: 'Excelente experiencia',
        rating: 5,
        date: DateTime(2026, 11, 26),
      );

      final restored = Review.fromMap(review.toMap());
      expect(restored.rating, 5);
      expect(restored.destinationId, 'damajagua');
      expect(restored.date, review.date);
    });

    test('rechaza calificaciones fuera de 1 a 5', () {
      expect(
        () => Review(
          id: 'r2',
          destinationId: 'damajagua',
          userName: 'Ana',
          comment: 'Mala',
          rating: 6,
          date: DateTime.now(),
        ),
        throwsArgumentError,
      );
    });
  });

  group('TripList', () {
    test('agrega y quita destinos sin duplicados ni mutar el original', () {
      final list = TripList(
        id: 'l1',
        name: 'Mis próximos destinos',
        createdAt: DateTime(2026, 11, 26),
      );

      final withOne = list.addDestination('damajagua');
      final withSame = withOne.addDestination('damajagua');
      final without = withOne.removeDestination('damajagua');

      expect(list.destinationIds, isEmpty);
      expect(withOne.destinationIds, <String>['damajagua']);
      expect(withSame.destinationIds, <String>['damajagua']);
      expect(without.destinationIds, isEmpty);
    });
  });

  group('SeedData', () {
    test('el catálogo inicial es válido y coincide con las categorías', () {
      expect(SeedData.destinations, hasLength(12));
      expect(SeedData.categories, hasLength(5));

      for (final destination in SeedData.destinations) {
        expect(destination.id, isNotEmpty);
        expect(AppConstants.categories, contains(destination.category));
        expect(destination.latitude >= -90 && destination.latitude <= 90, isTrue);
        expect(
          destination.longitude >= -180 && destination.longitude <= 180,
          isTrue,
        );
        expect(destination.rating >= 0 && destination.rating <= 5, isTrue);
        expect(destination.imageUrls, isNotEmpty);
      }
    });
  });
}
