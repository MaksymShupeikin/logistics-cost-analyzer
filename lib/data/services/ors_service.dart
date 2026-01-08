import 'package:order_cost_calculator/core/imports.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../core/constants.dart';

class OrsService {
  static const String _baseUrl = 'https://api.openrouteservice.org';

  Future<RouteData> getRoute(LatLng start, LatLng end) async {
    final url = Uri.parse('$_baseUrl/v2/directions/driving-hgv/json');

    final body = {
      "coordinates": [
        [start.longitude, start.latitude],
        [end.longitude, end.latitude],
      ],
      "extra_info": ["tollways", "surface"],
      "instructions": false,
      "preference": "fastest",
      "options": {
        "avoid_features": ["ferries", "fords"],
        "vehicle_type": "hgv",
      },
    };

    final response = await http.post(
      url,
      headers: {
        'Authorization': AppConstants.orsApiKey,
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final route = data['routes'][0];
      final summary = route['summary'];

      final geometryStr = route['geometry'] as String;

      final List<LatLng> points = _decodePolyline(geometryStr);

      bool hasTolls = false;
      if (route.containsKey('extras') &&
          route['extras'].containsKey('tollways')) {
        final values = route['extras']['tollways']['values'] as List;
        hasTolls = values.isNotEmpty;
      }

      return RouteData(
        geometry: points,
        distanceKm: (summary['distance'] as num).toDouble() / 1000.0,
        durationMin: (summary['duration'] as num).toDouble() / 60.0,
        hasTolls: hasTolls,
      );
    } else {
      throw Exception('Failed to fetch route: ${response.body}');
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }
}
