class Truck {
  final String id;
  final String name;
  final String plateNumber;
  final double consumption;

  Truck({
    required this.id,
    required this.name,
    required this.plateNumber,
    required this.consumption,
  });

  @override
  String toString() => '$name ($plateNumber)';
}