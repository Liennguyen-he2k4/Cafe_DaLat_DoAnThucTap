import 'package:latlong2/latlong.dart';

class LocationService {
  Future<LatLng> getCurrentLocation() async {
    // Fake vị trí trung tâm Đà Lạt
    return const LatLng(11.9404, 108.4583);
  }
}