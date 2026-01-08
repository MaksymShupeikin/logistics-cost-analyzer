import 'package:order_cost_calculator/core/imports.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GeocodingService {
  static const String _photonUrl = 'https://photon.komoot.io/api/';

  Future<List<Place>> searchPlaces(String query) async {
    if (query.length < 3) return [];

    final url = Uri.parse('$_photonUrl?q=$query&limit=5');

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent':
              'LogisticCalculatorApp/1.0 (lifer_trans@example.com)',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final features = data['features'] as List;

        return features.map((e) => Place.fromPhotonJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Geocoding error: $e');
      return [];
    }
  }
}
