import 'package:flutter/foundation.dart';

import '../models/destination_model.dart';
import '../models/trip_list_model.dart';
import '../services/local_storage_service.dart';

/// Favoritos y lista personalizada "Mis próximos destinos".
class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel(this._storage);

  final LocalStorageService _storage;

  List<Destination> _favorites = const <Destination>[];
  TripList? _tripList;
  bool _isLoading = true;
  String? _error;

  List<Destination> get favorites => _favorites;
  TripList? get tripList => _tripList;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final all = await _storage.getAllDestinations();
      _favorites = all.where((item) => item.isFavorite).toList(growable: false);
      final lists = await _storage.getTripLists();
      _tripList = lists.isEmpty ? null : lists.first;
    } catch (e) {
      _error = e.toString();
      _favorites = const <Destination>[];
      _tripList = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isInTripList(String destinationId) =>
      _tripList?.containsDestination(destinationId) ?? false;

  Future<void> toggleTripListDestination(String destinationId) async {
    if (isInTripList(destinationId)) {
      await removeFromTripList(destinationId);
    } else {
      await addToTripList(destinationId);
    }
  }

  Future<TripList> _ensureTripList() async {
    final existing = _tripList;
    if (existing != null) return existing;

    final created = TripList(
      id: LocalStorageService.generateId(),
      name: 'Mis próximos destinos',
      createdAt: DateTime.now(),
    );
    await _storage.insertTripList(created);
    _tripList = created;
    notifyListeners();
    return created;
  }

  Future<void> addToTripList(String destinationId) async {
    final list = await _ensureTripList();
    final updated = await _storage.addDestinationToList(list.id, destinationId);
    if (updated != null) _tripList = updated;
    notifyListeners();
  }

  Future<void> removeFromTripList(String destinationId) async {
    final list = _tripList;
    if (list == null) return;
    final updated =
        await _storage.removeDestinationFromList(list.id, destinationId);
    if (updated != null) _tripList = updated;
    notifyListeners();
  }
}
