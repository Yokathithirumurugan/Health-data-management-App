import 'package:flutter/material.dart';
import 'appointment_page.dart';
import 'diet_recommendation.dart';
import 'emergency_home.dart';
import 'symptom_checker.dart';
import 'prescription_page.dart';
import 'billing_page.dart';
import 'insurance_page.dart';
import 'tracking_of_hospitals.dart';
import 'doctor_patient_chat.dart';
import 'notification_page.dart'; // Import the notification page

class HealthDashboardPage extends StatelessWidget {
  final String userId; // Now correctly referencing userId

  const HealthDashboardPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> features = [
      {'title': "Book Appointment", 'icon': Icons.calendar_today, 'pageBuilder': () => AppointmentPage()},
      {'title': "Diet Plan", 'icon': Icons.restaurant, 'pageBuilder': () => DietRecommendationPage()},
      {'title': "Emergency", 'icon': Icons.warning, 'pageBuilder': () => EmergencyHomePage()},
      {'title': "Symptom Checker", 'icon': Icons.health_and_safety, 'pageBuilder': () => SymptomCheckerPage()},
      {'title': "Prescriptions", 'icon': Icons.medical_services, 'pageBuilder': () => PrescriptionPage()},
      {'title': "Billing", 'icon': Icons.attach_money, 'pageBuilder': () => BillingPage()},
      {'title': "Insurance", 'icon': Icons.security, 'pageBuilder': () => InsurancePage(patientId: userId, isDoctor: false)},
      {'title': "Track Hospitals", 'icon': Icons.location_on, 'pageBuilder': () => HospitalTracker()},
      {'title': "Doctor-Patient Chat", 'icon': Icons.chat, 'pageBuilder': () => ChatRoomPage(doctorId: 'doctorId', patientId: userId)},
      {'title': "Notifications", 'icon': Icons.notifications, 'pageBuilder': () => NotificationPage()}, // Added notification page
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Dashboard"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Welcome to Your Health Dashboard",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemCount: features.length,
                itemBuilder: (context, index) {
                  final feature = features[index];
                  return _buildFeatureCard(
                    context,
                    feature['title'],
                    feature['icon'],
                    feature['pageBuilder'],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, String title, IconData icon, Widget Function() pageBuilder) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => pageBuilder()));
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF6A5ACD), Color(0xFF8A2BE2)], // Gradient Effect
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              spreadRadius: 3,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
