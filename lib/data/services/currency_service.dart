import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const String _nbuUrl = 'https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?json';

  Future<Map<String, double>> getRates() async {
    try {
      final response = await http.get(Uri.parse(_nbuUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final Map<String, double> rates = {};

        rates['UAH'] = 1.0;

        for (var item in data) {
          final String code = item['cc'];
          final double rate = item['rate'];

          if (code == 'USD' || code == 'EUR') {
            rates[code] = rate;
          }
        }
        return rates;
      }
      return {'USD': 44.0, 'EUR': 49.0, 'UAH': 1.0}; 
    } catch (e) {
      debugPrint('Error fetching rates: $e');
      return {'USD': 44.0, 'EUR': 49.0, 'UAH': 1.0};
    }
  }
}