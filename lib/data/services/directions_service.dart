import 'dart:convert';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

enum TransportMode { walking, driving }

class RouteResult {
  final List<LatLng> points;
  final String distanceText;
  final String durationText;
  final TransportMode mode;

  RouteResult({
    required this.points,
    required this.distanceText,
    required this.durationText,
    required this.mode,
  });
}

class DirectionsService {
  /// Lấy route từ OSRM với profile tương ứng.
  /// OSRM profiles: "driving", "foot" (walking).
  Future<RouteResult> getRoute({
    required LatLng origin,
    required LatLng destination,
    TransportMode mode = TransportMode.driving,
  }) async {
    final profile = mode == TransportMode.walking ? 'foot' : 'car';

    final url =
        'https://router.project-osrm.org/route/v1/$profile/'
        '${origin.longitude},${origin.latitude};'
        '${destination.longitude},${destination.latitude}'
        '?overview=full&geometries=geojson';

    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);

    if (response.statusCode != 200 ||
        data['routes'] == null ||
        data['routes'].isEmpty) {
      throw Exception('Không tìm thấy tuyến đường');
    }

    final route = data['routes'][0];
    final coordinates = route['geometry']['coordinates'] as List;

    final points = coordinates
        .map<LatLng>((c) => LatLng(
      (c[1] as num).toDouble(),
      (c[0] as num).toDouble(),
    ))
        .toList();

    final distanceKm = ((route['distance'] as num).toDouble() / 1000);

    // Tính thời gian theo vận tốc thực tế
    // Xe hơi: 25 km/h — Đi bộ: 4.5 km/h
    final speedKmh = mode == TransportMode.driving ? 25.0 : 4.5;
    final durationMin = (distanceKm / speedKmh) * 60;

    return RouteResult(
      points: points,
      distanceText: '${distanceKm.toStringAsFixed(1)} km',
      durationText: '${durationMin.round()} phút',
      mode: mode,
    );
  }
}