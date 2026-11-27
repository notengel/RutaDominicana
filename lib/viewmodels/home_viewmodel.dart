import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/destination_model.dart';
import '../services/local_storage_service.dart';

/// Exploración, búsqueda, filtros y favoritos del catálogo local.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._storage);

  final LocalStorageService _storage;

  List<Destination> _all = const <Destination>[];
  List<Destination> _visible = const <Destination>[];
  String _query = '';
  String? _selectedCategory;
  bool _isLoading = true;
  String? _error;

  List<Destination> get destinations => _visible;
  List<String> get categories => AppConstants.categories;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _storage.getAllDestinations();
      _applyFilters();
    } catch (e) {
      _error = e.toString();
      _visible = const <Destination>[];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String query) {
    _query = query;
    _applyFilters();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
  }

  Future<void> toggleFavorite(Destination destination) async {
    final updated = destination.copyWith(isFavorite: !destination.isFavorite);
    await _storage.updateDestination(updated);
    _replace(updated);
  }

  void _replace(Destination updated) {
    final index = _all.indexWhere((item) => item.id == updated.id);
    if (index < 0) return;
    final list = List<Destination>.from(_all);
    list[index] = updated;
    _all = list;
    _applyFilters();
  }

  void _applyFilters() {
    final query = _query.trim().toLowerCase();
    _visible = _all.where((destination) {
      final matchesCategory =
          _selectedCategory == null || destination.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          destination.title.toLowerCase().contains(query) ||
          destination.description.toLowerCase().contains(query) ||
          destination.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList(growable: false);
    notifyListeners();
  }
}
