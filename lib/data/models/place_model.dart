import 'package:latlong2/latlong.dart';

class Place {
  final String name;
  final String fullAddress;
  final LatLng location;
  final String? countryCode;

  Place({
    required this.name,
    required this.fullAddress,
    required this.location,
    this.countryCode,
  });

  factory Place.fromPhotonJson(Map<String, dynamic> json) {
    final props = json['properties'];
    final coords = json['geometry']['coordinates'];

    String name = props['name'] ?? '';
    
    if (name.isEmpty) {
      final street = props['street'];
      final house = props['housenumber'];
      if (street != null) {
        name = street;
        if (house != null) name += ", $house";
      } else {
        name = props['city'] ?? props['country'] ?? 'Невідоме місце';
      }
    }

    final List<String> addressParts = [];

    if (props['country'] != null) addressParts.add(props['country']);
    
    if (props['state'] != null) addressParts.add(props['state']);
    
    if (props['city'] != null) addressParts.add(props['city']);
    
    final street = props['street'];
    final house = props['housenumber'];
    
    if (street != null && name != street && name != "$street, $house") {
       String streetPart = street;
       if (house != null) streetPart += ", $house";
       addressParts.add(streetPart);
    } else if (street == null && house != null) {
       addressParts.add(house);
    }

    return Place(
      name: name,
      fullAddress: addressParts.join(', '),
      location: LatLng(coords[1], coords[0]),
      countryCode: props['countrycode'],
    );
  }
}