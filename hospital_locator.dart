import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class HospitalLocatorPage extends StatefulWidget {
  const HospitalLocatorPage({Key? key}) : super(key: key);

  @override
  _HospitalLocatorPageState createState() => _HospitalLocatorPageState();
}

class _HospitalLocatorPageState extends State<HospitalLocatorPage> {
  final Set<Marker> _markers = {};
  LatLng? _currentLocation;
  late GoogleMapController _mapController;

  final List<Map<String, dynamic>> hospitalLocations = [
    {'name': 'City Hospital', 'lat': 37.7749, 'lng': -122.4194},
    {'name': 'Metro Health Center', 'lat': 37.7849, 'lng': -122.4094},
    {'name': 'Emergency Care Clinic', 'lat': 37.7649, 'lng': -122.4294},
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentLocation = LatLng(position.latitude, position.longitude);
      _addHospitalMarkers();
      _moveCameraToUser();
    });
  }

  void _addHospitalMarkers() {
    _markers.clear();
    if (_currentLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('Current Location'),
          position: _currentLocation!,
          infoWindow: const InfoWindow(title: 'You are here'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );

      hospitalLocations.sort((a, b) => _calculateDistance(_currentLocation!, LatLng(a['lat'], a['lng']))
          .compareTo(_calculateDistance(_currentLocation!, LatLng(b['lat'], b['lng']))));

      for (var hospital in hospitalLocations) {
        _markers.add(
          Marker(
            markerId: MarkerId(hospital['name']),
            position: LatLng(hospital['lat'], hospital['lng']),
            infoWindow: InfoWindow(
              title: hospital['name'],
              snippet: '${_calculateDistance(_currentLocation!, LatLng(hospital['lat'], hospital['lng'])).toStringAsFixed(2)} km away',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          ),
        );
      }
    }
  }

  double _calculateDistance(LatLng start, LatLng end) {
    return Geolocator.distanceBetween(start.latitude, start.longitude, end.latitude, end.longitude) / 1000; // in km
  }

  void _moveCameraToUser() {
    if (_mapController != null && _currentLocation != null) {
      _mapController.animateCamera(CameraUpdate.newLatLngZoom(_currentLocation!, 14));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Hospitals'),
        backgroundColor: Colors.green,
      ),
      body: _currentLocation == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition: CameraPosition(target: _currentLocation!, zoom: 12),
        markers: _markers,
        mapType: MapType.normal,
        myLocationEnabled: true,
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
      ),
    );
  }
}
