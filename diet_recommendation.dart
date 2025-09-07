import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DietRecommendationPage extends StatefulWidget {
  const DietRecommendationPage({super.key});

  @override
  State<DietRecommendationPage> createState() => _DietRecommendationPageState();
}

class _DietRecommendationPageState extends State<DietRecommendationPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _conditionController = TextEditingController();
  final TextEditingController _dietTipController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// Function to add diet recommendations to Firestore
  Future<void> addDietRecommendation() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await FirebaseFirestore.instance.collection('diet_recommendations').add({
        'condition': _conditionController.text.trim(),
        'dietTip': _dietTipController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Clear the input fields after adding
      _conditionController.clear();
      _dietTipController.clear();

      // Show confirmation message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Diet Recommendation Added Successfully!")),
      );
    } catch (e) {
      print("Error adding recommendation: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to add recommendation!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Diet Recommendations"),
        backgroundColor: Colors.deepPurple,
        elevation: 5,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('diet_recommendations')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                      child: Text(
                        "No Diet Recommendations Available",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ));
                }
                final dietTips = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: dietTips.length,
                  itemBuilder: (context, index) {
                    var data = dietTips[index].data() as Map<String, dynamic>;

                    return Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          data['condition'] ?? "Unknown Condition",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          data['dietTip'] ?? "No Tip Available",
                          style: const TextStyle(fontSize: 16),
                        ),
                        leading: const Icon(Icons.food_bank, color: Colors.deepPurple),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          /// Only show the form if the user is logged in
          if (_auth.currentUser != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Add a Diet Recommendation",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _conditionController,
                          decoration: const InputDecoration(
                            labelText: "Condition",
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                          value!.isEmpty ? "Please enter a condition" : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _dietTipController,
                          decoration: const InputDecoration(
                            labelText: "Diet Tip",
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                          value!.isEmpty ? "Please enter a diet tip" : null,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text("Add Recommendation"),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: Colors.deepPurple,
                            ),
                            onPressed: addDietRecommendation,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
