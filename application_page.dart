import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'health_dashboard.dart';

class ApplicationPage extends StatefulWidget {
  final String? name;
  final String? dob;
  final String? gender;
  final String? contact;
  final String? email;
  final String? address;
  final String? emergencyContact;

  const ApplicationPage({
    super.key,
    this.name,
    this.dob,
    this.gender,
    this.contact,
    this.email,
    this.address,
    this.emergencyContact,
  });

  @override
  State<ApplicationPage> createState() => _ApplicationPageState();
}

class _ApplicationPageState extends State<ApplicationPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? patientData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // If data is passed from HomePage, use it. Otherwise, fetch from Firestore.
    if (widget.name != null &&
        widget.dob != null &&
        widget.gender != null &&
        widget.contact != null &&
        widget.email != null &&
        widget.address != null &&
        widget.emergencyContact != null) {
      setState(() {
        patientData = {
          'name': widget.name,
          'dob': widget.dob,
          'gender': widget.gender,
          'contact': widget.contact,
          'email': widget.email,
          'address': widget.address,
          'emergencyContact': widget.emergencyContact,
        };
        isLoading = false;
      });
    } else {
      _fetchPatientDetails(); // Fetch from Firestore if no parameters were passed.
    }
  }

  // 🔹 Fetch Patient Details from Firestore
  Future<void> _fetchPatientDetails() async {
    final User? user = _auth.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot snapshot =
        await _firestore.collection('patients').doc(user.uid).get(); // ✅ Ensure 'patients' is lowercase

        if (snapshot.exists) {
          setState(() {
            patientData = snapshot.data() as Map<String, dynamic>;
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      } catch (e) {
        print("Error fetching patient details: $e");
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // 🔹 Save or Update Patient Details in Firestore
  Future<void> _savePatientDetails() async {
    final User? user = _auth.currentUser;
    if (user != null && patientData != null) {
      try {
        await _firestore.collection('patients').doc(user.uid).set(patientData!);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Patient details saved successfully!")),
        );
      } catch (e) {
        print("Error saving data: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Failed to save patient details.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Patient Details"),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : patientData == null
          ? const Center(child: Text("❌ No patient details found."))
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView( // ✅ Added Scrollable View
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildInfoCard("Name", patientData!['name'] ?? "N/A", Icons.person),
              _buildInfoCard("Date of Birth", patientData!['dob'] ?? "N/A", Icons.calendar_today),
              _buildInfoCard("Gender", patientData!['gender'] ?? "N/A", Icons.wc),
              _buildInfoCard("Contact Number", patientData!['contact'] ?? "N/A", Icons.phone),
              _buildInfoCard("Email", user?.email ?? patientData!['email'] ?? "N/A", Icons.email),
              _buildInfoCard("Residential Address", patientData!['address'] ?? "N/A", Icons.home),
              _buildInfoCard("Emergency Contact", patientData!['emergencyContact'] ?? "N/A", Icons.warning),

              const SizedBox(height: 20),

              // 🔹 Button to Save Data to Firestore
              ElevatedButton(
                onPressed: _savePatientDetails,
                child: const Text("Save Patient Details"),
              ),

              const SizedBox(height: 10),

              // 🔹 Navigate to Health Dashboard with Authentication Check
              ElevatedButton(
                onPressed: () {
                  if (user != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HealthDashboardPage(userId: user.uid),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("⚠ User not authenticated. Please log in.")),
                    );
                  }
                },
                child: const Text("Go to Health Dashboard"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }
}
