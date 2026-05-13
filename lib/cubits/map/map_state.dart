import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../../data/models/cafe_model.dart';
import '../../data/services/directions_service.dart';

class MapState extends Equatable {
  final LatLng? currentPosition;
  final CafeModel? selectedCafe;
  final List<LatLng> routePoints;
  final String distanceText;
  final String durationText;
  final bool isLoadingRoute;
  final TransportMode transportMode;

  const MapState({
    this.currentPosition,
    this.selectedCafe,
    this.routePoints = const [],
    this.distanceText = '',
    this.durationText = '',
    this.isLoadingRoute = false,
    this.transportMode = TransportMode.driving,
  });

  MapState copyWith({
    LatLng? currentPosition,
    CafeModel? selectedCafe,
    List<LatLng>? routePoints,
    String? distanceText,
    String? durationText,
    bool? isLoadingRoute,
    TransportMode? transportMode,
    bool clearSelectedCafe = false,
  }) {
    return MapState(
      currentPosition: currentPosition ?? this.currentPosition,
      selectedCafe: clearSelectedCafe ? null : (selectedCafe ?? this.selectedCafe),
      routePoints: routePoints ?? this.routePoints,
      distanceText: distanceText ?? this.distanceText,
      durationText: durationText ?? this.durationText,
      isLoadingRoute: isLoadingRoute ?? this.isLoadingRoute,
      transportMode: transportMode ?? this.transportMode,
    );
  }

  @override
  List<Object?> get props => [
        currentPosition,
        selectedCafe,
        routePoints,
        distanceText,
        durationText,
        isLoadingRoute,
        transportMode,
      ];
}
