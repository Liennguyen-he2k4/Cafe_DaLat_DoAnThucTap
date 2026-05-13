import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../data/models/cafe_model.dart';
import '../data/services/directions_service.dart';
import '../data/services/location_service.dart';

class MapProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final DirectionsService _directionsService = DirectionsService();

  LatLng? currentPosition;
  CafeModel? selectedCafe;

  List<LatLng> routePoints = [];

  String distanceText = '';
  String durationText = '';
  bool isLoadingRoute = false;

  Future<void> loadCurrentLocation() async {
    try {
      currentPosition = await _locationService.getCurrentLocation();
    } catch (_) {
      currentPosition = const LatLng(10.801902, 106.652078);
    }
    notifyListeners();
  }

  void setSelectedCafe(CafeModel cafe) {
    selectedCafe = cafe;
    notifyListeners();
  }

  Future<void> drawRouteToCafe(CafeModel cafe) async {
    if (currentPosition == null) return;

    try {
      isLoadingRoute = true;
      notifyListeners();

      final result = await _directionsService.getRoute(
        origin: currentPosition!,
        destination: LatLng(cafe.latitude, cafe.longitude),
      );

      routePoints = result.points;
      distanceText = result.distanceText;
      durationText = result.durationText;
    } catch (_) {
      routePoints = [];
      distanceText = '';
      durationText = '';
    } finally {
      isLoadingRoute = false;
      notifyListeners();
    }
  }

  void clearRoute() {
    routePoints = [];
    distanceText = '';
    durationText = '';
    notifyListeners();
  }
}