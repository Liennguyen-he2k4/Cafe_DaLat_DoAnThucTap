import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../data/models/cafe_model.dart';
import '../../data/services/directions_service.dart';
import '../../data/services/location_service.dart';
import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final LocationService _locationService = LocationService();
  final DirectionsService _directionsService = DirectionsService();

  MapCubit() : super(const MapState());

  Future<void> loadCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentLocation();
      emit(state.copyWith(currentPosition: position));
    } catch (_) {
      emit(state.copyWith(
        currentPosition: const LatLng(10.801902, 106.652078),
      ));
    }
  }

  void setSelectedCafe(CafeModel cafe) {
    emit(state.copyWith(selectedCafe: cafe));
  }

  void setTransportMode(TransportMode mode) {
    emit(state.copyWith(transportMode: mode));
    // Nếu đang có route → tự động tính lại với mode mới
    if (state.selectedCafe != null && state.routePoints.isNotEmpty) {
      drawRouteToCafe(state.selectedCafe!, mode: mode);
    }
  }

  Future<void> drawRouteToCafe(CafeModel cafe, {TransportMode? mode}) async {
    if (state.currentPosition == null) return;

    final transportMode = mode ?? state.transportMode;

    try {
      emit(state.copyWith(isLoadingRoute: true, transportMode: transportMode));

      final result = await _directionsService.getRoute(
        origin: state.currentPosition!,
        destination: LatLng(cafe.latitude, cafe.longitude),
        mode: transportMode,
      );

      emit(state.copyWith(
        routePoints: result.points,
        distanceText: result.distanceText,
        durationText: result.durationText,
        isLoadingRoute: false,
        selectedCafe: cafe,
      ));
    } catch (_) {
      emit(state.copyWith(
        routePoints: [],
        distanceText: '',
        durationText: '',
        isLoadingRoute: false,
      ));
    }
  }

  void clearRoute() {
    emit(state.copyWith(
      routePoints: [],
      distanceText: '',
      durationText: '',
      clearSelectedCafe: true,
    ));
  }

  void clearSelection() {
    emit(state.copyWith(clearSelectedCafe: true));
  }
}
