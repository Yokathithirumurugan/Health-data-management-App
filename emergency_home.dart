import 'package:flutter/material.dart';
import 'emergency_contacts.dart';
import 'emergency_alert.dart';
import 'hospital_locator.dart';

class EmergencyHomePage extends StatelessWidget {
  const EmergencyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency Services"),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Emergency Options",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            _buildNavCard(
              context,
              "Manage Emergency Contacts",
              Icons.contact_phone,
              Colors.orange,
              const EmergencyContactPage(),
            ),

            _buildNavCard(
              context,
              "Send Emergency Alert",
              Icons.sos,
              Colors.red,
              EmergencyAlertPage(emergencyContacts: ["+911234567890", "+919876543210"]),
            ),

            _buildNavCard(
              context,
              "Find Nearby Hospitals",
              Icons.local_hospital,
              Colors.green,
              const HospitalLocatorPage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavCard(BuildContext context, String title, IconData icon, Color color, Widget page) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
          child: Row(
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
              // Removed the forward arrow icon
            ],
          ),
        ),
      ),
    );
  }
}
