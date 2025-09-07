import 'package:flutter/material.dart';

class EmergencyAlertPage extends StatelessWidget {
  final List<String> emergencyContacts;

  const EmergencyAlertPage({super.key, required this.emergencyContacts});

  void _sendEmergencyAlert(BuildContext context) {
    // Simulating emergency alert sending
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Alert Sent!"),
        content: Text("Emergency alert sent to: \n${emergencyContacts.join("\n")}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Emergency Alert"), backgroundColor: Colors.red),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Send an alert to emergency contacts",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.warning),
              label: const Text("Send Alert"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => _sendEmergencyAlert(context),
            ),
          ],
        ),
      ),
    );
  }
}
