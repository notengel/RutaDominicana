import 'package:flutter/foundation.dart';

import '../models/review_model.dart';
import '../services/local_storage_service.dart';

/// Reseñas de un destino y cálculo de su promedio.
class ReviewViewModel extends ChangeNotifier {
  ReviewViewModel(this._storage);

  final LocalStorageService _storage;

  List<Review> _reviews = const <Review>[];
  double _averageRating = 0;
  bool _isLoading = false;
  String? _error;

  List<Review> get reviews => _reviews;
  double get averageRating => _averageRating;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load(String destinationId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _reviews = await _storage.getReviews(destinationId);
      _averageRating = await _storage.getAverageRating(destinationId);
    } catch (e) {
      _error = e.toString();
      _reviews = const <Review>[];
      _averageRating = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addReview({
    required String destinationId,
    required String userName,
    required String comment,
    required int rating,
  }) async {
    final review = Review(
      id: LocalStorageService.generateId(),
      destinationId: destinationId,
      userName: userName.trim(),
      comment: comment.trim(),
      rating: rating,
      date: DateTime.now(),
    );
    await _storage.insertReview(review);
    await load(destinationId);
  }
}
