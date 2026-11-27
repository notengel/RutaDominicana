import 'package:flutter/foundation.dart';

import '../models/destination_model.dart';
import '../services/local_storage_service.dart';

/// Detalle de un destino y alternancia de su estado de favorito.
class DestinationDetailViewModel extends ChangeNotifier {
  DestinationDetailViewModel(this._storage);

  final LocalStorageService _storage;

  Destination? _destination;
  bool _isLoading = false;

  Destination? get destination => _destination;
  bool get isLoading => _isLoading;

  Future<void> load(String id) async {
    _isLoading = true;
    _destination = null;
    notifyListeners();
    try {
      _destination = await _storage.getDestination(id);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite() async {
    final current = _destination;
    if (current == null) return;
    final updated = current.copyWith(isFavorite: !current.isFavorite);
    await _storage.updateDestination(updated);
    _destination = updated;
    notifyListeners();
  }
}
