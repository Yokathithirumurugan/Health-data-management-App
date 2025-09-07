import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'application_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emergencyContactController = TextEditingController();
  String? _selectedGender;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Function to Pick Date of Birth
  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Function to Navigate & Save Data to Firestore
  Future<void> _navigateToApplicationPage() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠ User not authenticated. Please log in!')),
      );
      return;
    }

    if (_nameController.text.isNotEmpty &&
        _dobController.text.isNotEmpty &&
        _contactController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _addressController.text.isNotEmpty &&
        _emergencyContactController.text.isNotEmpty &&
        _selectedGender != null) {
      try {
        // Save patient data to Firestore using user's UID
        await _firestore.collection('patients').doc(user.uid).set({
          'name': _nameController.text,
          'dob': _dobController.text,
          'gender': _selectedGender,
          'contact': _contactController.text,
          'email': _emailController.text,
          'address': _addressController.text,
          'emergencyContact': _emergencyContactController.text,
          'timestamp': FieldValue.serverTimestamp(),
        });

        // Navigate to ApplicationPage with User Details
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ApplicationPage(
              name: _nameController.text,
              dob: _dobController.text,
              gender: _selectedGender!,
              contact: _contactController.text,
              email: _emailController.text,
              address: _addressController.text,
              emergencyContact: _emergencyContactController.text,
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error saving data: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠ Please fill all the details!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Patient Details',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)], // Deep purple gradient
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Card(
              color: Colors.white,
              elevation: 12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Enter Patient Details',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // Full Name Field
                    _buildTextField(_nameController, 'Full Name', Icons.person),

                    // Date of Birth Field with Date Picker
                    GestureDetector(
                      onTap: () => _selectDate(context),
                      child: AbsorbPointer(
                        child: _buildTextField(_dobController, 'Date of Birth', Icons.calendar_today),
                      ),
                    ),

                    // Gender Dropdown
                    DropdownButtonFormField<String>(
                      decoration: _inputDecoration('Gender', Icons.person_outline),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value;
                        });
                      },
                    ),
                    const SizedBox(height: 15),

                    // Contact Number Field
                    _buildTextField(_contactController, 'Contact Number', Icons.phone, TextInputType.phone),

                    // Email Address Field
                    _buildTextField(_emailController, 'Email Address', Icons.email, TextInputType.emailAddress),

                    // Residential Address Field
                    _buildTextField(_addressController, 'Residential Address', Icons.home, TextInputType.streetAddress),

                    // Emergency Contact Field
                    _buildTextField(_emergencyContactController, 'Emergency Contact', Icons.warning, TextInputType.phone),

                    const SizedBox(height: 30),

                    // Submit Button
                    ElevatedButton(
                      onPressed: _navigateToApplicationPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A148C),
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 5,
                      ),
                      child: const Text(
                        'Submit',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, [TextInputType? inputType]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: _inputDecoration(label, icon),
        keyboardType: inputType,
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      prefixIcon: Icon(icon, color: const Color(0xFF4A148C)),
      filled: true,
      fillColor: Colors.grey.shade100,
    );
  }
}
