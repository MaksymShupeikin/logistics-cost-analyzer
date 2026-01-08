class Driver {
  final String id;
  final String name;
  final double ratePerKm;

  Driver({
    required this.id,
    required this.name,
    required this.ratePerKm,
  });

  @override
  String toString() => name;
}