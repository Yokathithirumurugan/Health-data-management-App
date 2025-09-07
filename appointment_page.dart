import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Ensure Firebase is initialized
  runApp(const MaterialApp(home: AppointmentPage()));
}

class AppointmentPage extends StatefulWidget {
  const AppointmentPage({super.key});
  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  String? selectedDoctor;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Pick a date
  Future<void> _pickDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  // Pick a time
  Future<void> _pickTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;
      });
    }
  }

  // Book an appointment
  void _bookAppointment() async {
    if (selectedDoctor != null && selectedDate != null && selectedTime != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate!);
      String formattedTime = selectedTime!.format(context);

      await _firestore.collection('Appointments').add({
        'doctor': selectedDoctor,
        'date': formattedDate,
        'time': formattedTime,
        'createdAt': Timestamp.now(),
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConfirmationPage(
            doctor: selectedDoctor!,
            date: formattedDate,
            time: formattedTime,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠ Please select a doctor, date, and time!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book an Appointment"), backgroundColor: Colors.deepPurple),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Select a Doctor", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('Doctors').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Text("❌ No doctors available.");
                }

                var doctorList = snapshot.data!.docs.map((doc) {
                  var doctorData = doc.data() as Map<String, dynamic>;
                  return DropdownMenuItem<String>(
                    value: doctorData['name'],
                    child: Text('${doctorData['name']} (${doctorData['specialty']})'),
                  );
                }).toList();

                return DropdownButton<String>(
                  hint: const Text("Select Doctor"),
                  value: selectedDoctor,
                  items: doctorList,
                  onChanged: (value) {
                    setState(() {
                      selectedDoctor = value;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            ListTile(
              title: Text(selectedDate == null ? "📅 Select Date" : "📅 Date: ${DateFormat('yyyy-MM-dd').format(selectedDate!)}"),
              leading: const Icon(Icons.calendar_today, color: Colors.deepPurple),
              onTap: () => _pickDate(context),
            ),
            const SizedBox(height: 10),

            ListTile(
              title: Text(selectedTime == null ? "⏰ Select Time" : "⏰ Time: ${selectedTime!.format(context)}"),
              leading: const Icon(Icons.access_time, color: Colors.deepPurple),
              onTap: () => _pickTime(context),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _bookAppointment,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, padding: const EdgeInsets.symmetric(vertical: 15)),
              child: const Center(child: Text(' Confirm Appointment', style: TextStyle(fontSize: 18, color: Colors.white))),
            ),
          ],
        ),
      ),
    );
  }
}

class ConfirmationPage extends StatelessWidget {
  final String doctor;
  final String date;
  final String time;

  const ConfirmationPage({super.key, required this.doctor, required this.date, required this.time});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Appointment Confirmation"), backgroundColor: Colors.green),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 80, color: Colors.green),
              const SizedBox(height: 20),
              Text("Your appointment is confirmed!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("👨‍⚕️ Doctor: $doctor", style: TextStyle(fontSize: 18)),
              Text("📅 Date: $date", style: TextStyle(fontSize: 18)),
              Text("⏰ Time: $time", style: TextStyle(fontSize: 18)),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Back to Home"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
