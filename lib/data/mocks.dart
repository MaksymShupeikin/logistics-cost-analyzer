import 'package:order_cost_calculator/core/imports.dart';

class Mocks {
  static final List<Driver> drivers = [
    Driver(id: '1', name: 'Сергій Сидорчук', ratePerKm: 5.0),
    Driver(id: '2', name: 'Петров Петр', ratePerKm: 5.5),
    Driver(id: '3', name: 'Сидоров Єгор', ratePerKm: 4.8),
  ];

  static final List<Truck> trucks = [
    Truck(id: '1', name: 'Volvo FH16', plateNumber: 'AA 1234 BB', consumption: 32.0),
    Truck(id: '2', name: 'Scania R450', plateNumber: 'BC 5678 AK', consumption: 29.5),
    Truck(id: '3', name: 'DAF XF', plateNumber: 'KA 9012 MM', consumption: 34.0),
  ];
}