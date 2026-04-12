import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LatLng _valledupar = const LatLng(10.4631, -73.2532);

  final Set<Marker> _markers = {
    const Marker(
      markerId: MarkerId('spot1'),
      position: LatLng(10.470, -73.250),
      infoWindow: InfoWindow(
        title: 'Fungi Hotspot',
        snippet: '12 species identified',
      ),
    ),
    const Marker(
      markerId: MarkerId('spot2'),
      position: LatLng(10.455, -73.260),
      infoWindow: InfoWindow(
        title: 'Forest Area',
        snippet: 'High mushroom activity',
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Valledupar Fungi Map'),
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _valledupar,
          zoom: 13,
        ),
        markers: _markers,
        myLocationEnabled: true,
        zoomControlsEnabled: false,
      ),
    );
  }
}
