import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalTracker extends StatefulWidget {
  @override
  _HospitalTrackerState createState() => _HospitalTrackerState();
}

class _HospitalTrackerState extends State<HospitalTracker> {
  List<LatLng> _hospitalLocations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHospitalLocations();
  }

  // Fetch hospital locations from Firestore
  Future<void> _fetchHospitalLocations() async {
    print("📡 Fetching hospital locations...");
    try {
      QuerySnapshot snapshot =
      await FirebaseFirestore.instance.collection('hospitals').get();

      if (snapshot.docs.isEmpty) {
        print("⚠️ No hospitals found in Firestore!");
        setState(() => _isLoading = false);
        return;
      }

      List<LatLng> locations = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        if (data.containsKey('location') && data['location'] is GeoPoint) {
          GeoPoint geoPoint = data['location'];
          locations.add(LatLng(geoPoint.latitude, geoPoint.longitude));
        }
      }

      setState(() {
        _hospitalLocations = locations;
        _isLoading = false;
      });
    } catch (e) {
      print("❌ Error fetching hospitals: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Hospital Locations")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
        options: MapOptions(
          initialCenter: _hospitalLocations.isNotEmpty
              ? _hospitalLocations[0] // Center on the first hospital
              : LatLng(20.5937, 78.9629), // Default to India center
          initialZoom: 12.0,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: ['a', 'b', 'c'],
          ),
          MarkerLayer(
            markers: _hospitalLocations.map(
                  (location) => Marker(
                point: location,
                width: 35,
                height: 35,
                child: const Icon(Icons.local_hospital, color: Colors.blue, size: 35),
              ),
            ).toList(),
          ),
        ],
      ),
    );
  }
}
