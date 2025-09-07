import 'package:flutter/material.dart';

class SymptomCheckerPage extends StatefulWidget {
  const SymptomCheckerPage({super.key});

  @override
  State<SymptomCheckerPage> createState() => _SymptomCheckerPageState();
}

class _SymptomCheckerPageState extends State<SymptomCheckerPage> {
  final List<String> _selectedSymptoms = [];
  String _diagnosis = "";
  String _remedy = "";

  /// Common symptoms mapped to conditions and remedies
  final Map<String, Map<String, String>> _symptomData = {
    "Fever": {
      "diagnosis": "Possible Flu or Viral Infection",
      "remedy": "Stay hydrated, take Paracetamol (500mg), and rest."
    },
    "Cough": {
      "diagnosis": "Respiratory Infection or Allergies",
      "remedy": "Take Cough Syrup (Dextromethorphan), drink warm fluids."
    },
    "Cold": {
      "diagnosis": "Common Cold or Sinus Infection",
      "remedy": "Vitamin C, steam inhalation, and antihistamines (Cetirizine)."
    },
    "Headache": {
      "diagnosis": "Migraine, Dehydration, or Stress",
      "remedy": "Drink water, rest in a dark room, and take Ibuprofen (200mg)."
    },
    "Dizziness": {
      "diagnosis": "Low Blood Pressure or Vertigo",
      "remedy": "Lie down, hydrate, and take Meclizine if necessary."
    },
    "Stomach Pain": {
      "diagnosis": "Gastritis or Indigestion",
      "remedy": "Avoid spicy food, take Pantoprazole (40mg), and drink warm water."
    },
    "Nausea": {
      "diagnosis": "Food Poisoning or Motion Sickness",
      "remedy": "Take Ondansetron (4mg), drink ORS, and rest."
    },
    "Body Pain": {
      "diagnosis": "Fatigue or Viral Fever",
      "remedy": "Paracetamol (500mg) and muscle relaxants (Diclofenac)."
    },
    "Skin Rash": {
      "diagnosis": "Allergic Reaction or Eczema",
      "remedy": "Apply Hydrocortisone cream, take an antihistamine (Loratadine)."
    },
    "Shortness of Breath": {
      "diagnosis": "Asthma or Anxiety",
      "remedy": "Use an inhaler (Salbutamol) and practice deep breathing."
    }
  };

  /// Function to analyze symptoms and provide recommendations
  void _analyzeSymptoms() {
    if (_selectedSymptoms.isEmpty) {
      setState(() {
        _diagnosis = "Please select at least one symptom.";
        _remedy = "";
      });
      return;
    }

    // Get the most relevant diagnosis and remedy
    List<String> diagnoses = [];
    List<String> remedies = [];

    for (var symptom in _selectedSymptoms) {
      if (_symptomData.containsKey(symptom)) {
        diagnoses.add(_symptomData[symptom]!["diagnosis"]!);
        remedies.add(_symptomData[symptom]!["remedy"]!);
      }
    }

    setState(() {
      _diagnosis = diagnoses.join("\n");
      _remedy = remedies.join("\n");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Symptom Checker"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Select Your Symptoms",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            // Symptoms Multi-Select Dropdown
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: "Choose a symptom",
                border: OutlineInputBorder(),
              ),
              items: _symptomData.keys.map((String symptom) {
                return DropdownMenuItem<String>(
                  value: symptom,
                  child: Text(symptom),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null && !_selectedSymptoms.contains(value)) {
                  setState(() {
                    _selectedSymptoms.add(value);
                  });
                }
              },
            ),

            const SizedBox(height: 10),

            // Selected Symptoms List
            Wrap(
              spacing: 8,
              children: _selectedSymptoms.map((symptom) {
                return Chip(
                  label: Text(symptom),
                  deleteIcon: const Icon(Icons.close),
                  onDeleted: () {
                    setState(() {
                      _selectedSymptoms.remove(symptom);
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Analyze Button
            ElevatedButton.icon(
              onPressed: _analyzeSymptoms,
              icon: const Icon(Icons.search),
              label: const Text("Analyze Symptoms"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 20),

            // Diagnosis Result
            if (_diagnosis.isNotEmpty)
              Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Diagnosis",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                      Text(_diagnosis, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),

            // Remedies Section
            if (_remedy.isNotEmpty)
              Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Suggested Remedies",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      Text(_remedy, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
