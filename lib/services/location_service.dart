import 'package:geolocator/geolocator.dart';
// Acceso a GPS y cálculo de distancias

class LocationService {
  /// verifica si el servicio de ubicacion esta activo y solicitamos permisos 
  /// de ser necesario
  Future<bool> handleLocationPermission() async {
    bool serviceEnable;
    LocationPermission permission;

    serviceEnable = await Geolocator.isLocationServiceEnabled();
    if(!serviceEnable){
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if(permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Obtenemos coordenadas GPS del dispositivo
  Future<Position?> getCurrentLocation() async{
    final hasPermission = await handleLocationPermission();
    if(!hasPermission) return null;

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      return null;
    }
  }
  
  // calculamos la distancia en km desde dos puntos geograficos
  double calculateDistanceInKm({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    final distanceInMeters = Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
    return double.parse((distanceInMeters / 1000).toStringAsFixed(1));

  }
  
}
