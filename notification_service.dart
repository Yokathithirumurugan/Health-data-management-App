import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  final DatabaseReference _database = FirebaseDatabase.instance.ref("reminders");

  // Initialize notifications
  Future<void> initNotifications() async {
    tz.initializeTimeZones();

    // Initialize local notifications
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Request FCM permission
    NotificationSettings settings = await _firebaseMessaging.requestPermission();
    print('User granted permission: \${settings.authorizationStatus}');

    // Get FCM Token
    String? token = await _firebaseMessaging.getToken();
    print("FCM Token: \$token");

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Foreground message: \${message.notification?.title}");
      _showNotification(message);
    });
  }

  // Show notification locally
  Future<void> _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'medsure_channel',
      'MedSure Reminders',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      message.hashCode,
      message.notification?.title ?? 'New Notification',
      message.notification?.body ?? 'You have a new message',
      details,
    );
  }

  // Schedule a notification and store in Firebase
  Future<void> scheduleNotification(DateTime scheduledTime, String title, String body) async {
    final reminderId = scheduledTime.millisecondsSinceEpoch.toString();
    await _database.child(reminderId).set({
      'title': title,
      'body': body,
      'scheduledTime': scheduledTime.toIso8601String(),
    });

    print('Reminder scheduled at \$scheduledTime');

    // Local notification
    await _flutterLocalNotificationsPlugin.zonedSchedule(
      scheduledTime.hashCode,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medsure_channel',
          'MedSure Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
