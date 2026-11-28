import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../models/destination_model.dart';
import '../services/local_storage_service.dart';
import '../services/location_service.dart';

class MapViewModel extends ChangeNotifier {
  // El servicio es opcional para que main.dart pueda crearlo sin argumentos.
  MapViewModel(this._storage, {LocationService? locationService})
    : _locationService = locationService ?? LocationService();

  final LocalStorageService _storage;
  final LocationService _locationService;

  // Vista inicial del mapa: centro aproximado de República Dominicana.
  static const LatLng defaultCenter = LatLng(18.9, -70.4);
  static const double defaultZoom = 8;

  List<Destination> _destinations = [];
  String? _selectedCategory;
  Destination? _selectedDestination;
  LatLng? _userLocation;
  bool _isLocating = false;
  String? _errorMessage;

  Destination? get selectedDestination => _selectedDestination;
  String? get selectedCategory => _selectedCategory;
  LatLng? get userLocation => _userLocation;
  bool get isLocating => _isLocating;
  String? get errorMessage => _errorMessage;

  // Destinos que se pintan como marcadores, según el filtro activo.
  List<Destination> get visibleDestinations {
    if (_selectedCategory == null) return _destinations;
    return _destinations.where((d) => d.category == _selectedCategory).toList();
  }

  // Distancia en km entre el usuario y el destino seleccionado.
  double? get distanceToSelectedKm {
    final user = _userLocation;
    final dest = _selectedDestination;
    if (user == null || dest == null) return null;
    return _locationService.calculateDistanceInKm(
      startLat: user.latitude,
      startLng: user.longitude,
      endLat: dest.latitude,
      endLng: dest.longitude,
    );
  }

  // cargar el catalogo
  Future<void> load() async {
    _destinations = await _storage.getAllDestinations();
    notifyListeners();
  }

  // null muestra todas las categorías.
  void filterByCategory(String? category) {
    _selectedCategory = category;
    // Si el destino seleccionado ya no se ve, se cierra la tarjeta.
    if (_selectedDestination != null &&
        !visibleDestinations.contains(_selectedDestination)) {
      _selectedDestination = null;
    }
    notifyListeners();
  }

  // Al tocar un marcador se abre la tarjeta de vista previa.
  void selectDestination(Destination? destination) {
    _selectedDestination = destination;
    notifyListeners();
  }

  // Obtiene el GPS y devuelve el punto para que la pantalla mueva la cámara.
  Future<LatLng?> locateUser() async {
    _isLocating = true;
    _errorMessage = null;
    notifyListeners();

    final position = await _locationService.getCurrentLocation();
    if (position == null) {
      _errorMessage =
          'No se pudo obtener tu ubicación. Revisa el GPS y los permisos.';
    } else {
      _userLocation = LatLng(position.latitude, position.longitude);
    }

    _isLocating = false;
    notifyListeners();
    return _userLocation;
  }
}
