import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PrescriptionPage extends StatefulWidget {
  const PrescriptionPage({super.key});

  @override
  _PrescriptionPageState createState() => _PrescriptionPageState();
}

class _PrescriptionPageState extends State<PrescriptionPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> prescriptions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPrescriptions();
  }

  // Fetch prescriptions from Firestore for the logged-in user
  Future<void> _fetchPrescriptions() async {
    String? uid = _auth.currentUser?.uid;

    if (uid == null) {
      print("❌ User not logged in");
      setState(() {
        isLoading = false;
      });
      return;
    }

    print("🔍 Fetching prescriptions for UID: $uid");

    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection('Prescriptions')
          .where('patient_id', isEqualTo: uid) // Filter prescriptions for logged-in user
          .get();

      setState(() {
        prescriptions = querySnapshot.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList();
        isLoading = false;
      });

      if (prescriptions.isEmpty) {
        print("⚠️ No prescriptions found for UID: $uid");
      } else {
        print("✅ ${prescriptions.length} prescriptions retrieved.");
      }
    } catch (e) {
      print("❌ Error fetching prescriptions: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Prescription Details"),
        backgroundColor: Colors.deepPurple,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : prescriptions.isEmpty
          ? const Center(child: Text("❌ No prescriptions available"))
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: prescriptions.length,
        itemBuilder: (context, index) {
          var prescription = prescriptions[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prescription['medication_name'] ?? 'Unknown Medicine',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text("Dosage: ${prescription['dosage']}"),
                  Text("Frequency: ${prescription['frequency']}"),
                  Text("Duration: ${prescription['days']} days"),
                  const SizedBox(height: 8),
                  Text(
                    prescription['refill_needed']
                        ? "⚠️ Refill Needed!"
                        : "✅ Medication Available",
                    style: TextStyle(
                      color: prescription['refill_needed']
                          ? Colors.red
                          : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
