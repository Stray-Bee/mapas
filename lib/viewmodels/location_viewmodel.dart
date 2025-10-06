import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';

class LocationViewModel extends ChangeNotifier {
  final LocationService _locationService = LocationService();

  LocationModel? _location;
  bool _isLoading = true;
  Stream<Position>? _positionStream;

  LocationModel? get location => _location;
  bool get isLoading => _isLoading;

  Future<void> fetchLocation() async {
    _isLoading = true;
    notifyListeners();

    Position? position = await _locationService.getCurrentPosition();
    if (position != null) {
      _location = LocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 🔁 Começa a escutar atualizações automáticas
  void startListeningLocation() {
    _isLoading = true;
    notifyListeners();

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    );

    _positionStream!.listen((Position position) {
      _location = LocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      _isLoading = false;
      notifyListeners();
    });
  }

  /// 📍 Atualiza posição manualmente (ao buscar endereço)
  void updateManualLocation(double lat, double lon) {
    _location = LocationModel(latitude: lat, longitude: lon);
    notifyListeners();
  }
}
