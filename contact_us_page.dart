import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({Key? key}) : super(key: key);

  static const String hospitalPhoneNumber = "9994516661";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Us"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const SizedBox(height: 20),
            _buildHeader("Contact MedSure Support"),
            const SizedBox(height: 10),
            _buildDescription(
              "For any assistance regarding the app, records, or technical issues, please reach out to our support team. Our team is available to assist you with integration, app usage, and other inquiries.",
            ),
            const SizedBox(height: 20),

            // 📞 Hospital Contact Section
            _buildHeader("Hospital Contact Number:"),
            _buildDescription("For immediate support, please contact us at:"),
            const SizedBox(height: 10),
            _buildPhoneButton(hospitalPhoneNumber),

            const SizedBox(height: 20),

            // 👥 Support Team Section
            _buildHeader("Our Support Team"),
            const SizedBox(height: 10),

            _buildSupportTeamMember(
              "Dr. John Smith",
              "App Integration Specialist",
              "Dr. Smith assists with any issues related to app integration, configuration, and troubleshooting.",
            ),
            _buildSupportTeamMember(
              "Nurse Maria Lopez",
              "Patient Records Management",
              "Nurse Lopez is available to help with patient data entry, updates, and management of medical records.",
            ),
            _buildSupportTeamMember(
              "Tech Support - David Wang",
              "Technical Support & Queries",
              "David is our technical expert who can assist you with any device integration, app installation, or system issues.",
            ),
            _buildSupportTeamMember(
              "Customer Care - Sarah Adams",
              "General Inquiries & Assistance",
              "Sarah is available to help with general inquiries and assist in using the app’s features to enhance your experience.",
            ),

            const SizedBox(height: 20),
            _buildDescription(
              "Feel free to reach out to any of our team members directly. We're here to help!",
            ),
          ],
        ),
      ),
    );
  }

  // 📞 Phone Call Function
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri.parse("tel:$phoneNumber");
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw "Could not launch $phoneNumber";
    }
  }

  // 🎨 Helper Methods for UI Components
  Widget _buildHeader(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildPhoneButton(String phoneNumber) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () => _makePhoneCall(phoneNumber),
        icon: const Icon(Icons.call, color: Colors.white),
        label: Text(phoneNumber, style: const TextStyle(fontSize: 18)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildSupportTeamMember(String name, String role, String description) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            const SizedBox(height: 5),
            Text(
              role,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }
}