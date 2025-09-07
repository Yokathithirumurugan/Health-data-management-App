import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // Added for FCM
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'landing_page.dart'; // Ensure correct import

// Background message handler (required for background notifications)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("🔔 Background Message: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: "AIzaSyBrt7sbrFECv3XY5ly2HB6q0q7Nwyud20g",
          authDomain: "fire-setup-60ab9.firebaseapp.com",
          projectId: "fire-setup-60ab9",
          storageBucket: "fire-setup-60ab9.appspot.com",
          messagingSenderId: "102273493777",
          appId: "1:102273493777:web:90b0286d636c0adc2c7ab0",
          measurementId: "G-1CNDP03KEN",
        ),
      );
    } else {
      await Firebase.initializeApp();
    }

    // Initialize FCM background message handling
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    print("✅ Firebase initialized successfully");

  } catch (e) {
    print("❌ Firebase initialization error: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LandingPage(), // Ensure LandingPage is correctly implemented
    );
  }
}
