import 'package:flutter/material.dart';

class ExploreFeaturesPage extends StatelessWidget {
  const ExploreFeaturesPage({Key? key}) : super(key: key);

  static const List<Map<String, dynamic>> features = [
    {
      "title": "Health Data Management",
      "description":
      "Store, access, and update patient records, minimizing errors and improving efficiency.",
      "icon": Icons.storage,
    },
    {
      "title": "Real-Time Monitoring",
      "description":
      "Monitor patient vitals in real-time with seamless device integration.",
      "icon": Icons.monitor_heart,
    },
    {
      "title": "Secure Data Access",
      "description":
      "Ensure patient privacy with encryption and role-based access control.",
      "icon": Icons.lock,
    },
    {
      "title": "Telemedicine Integration",
      "description":
      "Support video consultations, virtual follow-ups, and remote prescriptions.",
      "icon": Icons.video_call,
    },
    {
      "title": "Collaboration Tools",
      "description":
      "Allow real-time collaboration between doctors, nurses, and specialists.",
      "icon": Icons.people_alt,
    },
    {
      "title": "Reporting and Analytics",
      "description":
      "Generate reports on health trends and medical service performance.",
      "icon": Icons.analytics,
    },
    {
      "title": "Integration with Medical Devices",
      "description":
      "Connect with ECGs, pulse oximeters, and BP monitors for accurate tracking.",
      "icon": Icons.medical_services,
    },
    {
      "title": "Emergency Response Integration",
      "description":
      "Quick access to critical patient data for first responders in emergencies.",
      "icon": Icons.emergency,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text("Explore Features"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Illustration
              Container(
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: const DecorationImage(
                    image: AssetImage("assets/healthcare.png"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Welcome to HDIMS - Health Data Information & Management System",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              // Features List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: features.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(features[index]["title"]),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.deepPurple.withOpacity(0.1),
                            child: Icon(
                              features[index]["icon"],
                              size: 30,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  features[index]["title"],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.deepPurple,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  features[index]["description"],
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}