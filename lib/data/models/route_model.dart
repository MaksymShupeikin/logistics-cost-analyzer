import 'package:latlong2/latlong.dart';

class RouteData {
  final List<LatLng> geometry;
  final double distanceKm;
  final double durationMin;
  final bool hasTolls;

  RouteData({
    required this.geometry,
    required this.distanceKm,
    required this.durationMin,
    required this.hasTolls,
  });
}
