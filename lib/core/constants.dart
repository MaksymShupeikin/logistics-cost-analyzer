import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static String get orsApiKey {
    final key = dotenv.env['ORS_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception('ORS_API_KEY was not found in .env!');
    }
    return key;
  }
}