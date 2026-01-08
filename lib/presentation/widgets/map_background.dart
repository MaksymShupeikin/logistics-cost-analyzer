import 'package:order_cost_calculator/core/imports.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapBackground extends StatefulWidget {
  const MapBackground({super.key});

  @override
  State<MapBackground> createState() => _MapBackgroundState();
}

class _MapBackgroundState extends State<MapBackground> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();

    if (provider.routeData != null &&
        provider.routeData!.geometry.isNotEmpty) {}

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: const LatLng(50.45, 30.52),
        initialZoom: 6.0,
      ),
      children: [
        TileLayer(
          urlTemplate:
              'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c', 'd'],
          userAgentPackageName: 'com.logistic.app',
        ),
        if (provider.routeData != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: provider.routeData!.geometry,
                strokeWidth: 5.0,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),

        MarkerLayer(
          markers: [
            if (provider.startPlace != null)
              Marker(
                point: provider.startPlace!.location,
                width: 40,
                height: 40,
                child: Icon(
                  Icons.location_on,
                  color: Colors.green,
                  size: 40,
                ),
                alignment: Alignment.topCenter,
              ),
            if (provider.endPlace != null)
              Marker(
                point: provider.endPlace!.location,
                width: 40,
                height: 40,
                child: Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 40,
                ),
                alignment: Alignment.topCenter,
              ),
          ],
        ),
      ],
    );
  }
}
