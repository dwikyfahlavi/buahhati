import 'dart:io';

import 'package:buah_hati/data/services/navigation_service.dart';
import 'package:buah_hati/utils/app_routes.dart';
import 'package:buah_hati/utils/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: const FirebaseOptions(
    appId: '1:285159455706:android:f57526c6987fa229221ee3',
    messagingSenderId: '285159455706',
    projectId: 'buah-hati-b45ac',
    apiKey: 'AIzaSyCiHarQtSEVeu9lxtjNSVHm5rQpIUokEk4',
  )); // Initialize Firebase
  await requestExactAlarmPermission(); // Request exact alarm permission
  requestNotificationPermission(); // Request notification permission
  initializeNotifications(); // initialize notifications
  runApp(const MyApp());
}

Future<void> initializeNotifications() async {
  // Initialize timezone for notifications
  tz.initializeTimeZones();

  tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

  // Initialize the local notifications plugin
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
  );
}

Future<void> requestExactAlarmPermission() async {
  if (Platform.isAndroid && (await Permission.scheduleExactAlarm.isDenied)) {
    // Request the exact alarm permission
    final status = await Permission.scheduleExactAlarm.request();
    if (status.isGranted) {
      print('Exact alarm permission granted');
    } else {
      print('Exact alarm permission denied');
    }
  }
}

Future<void> requestNotificationPermission() async {
  if (Platform.isAndroid) {
    final status = await Permission.notification.request();
    if (status.isGranted) {
      print('Notification permission granted');
    } else {
      print('Notification permission denied');
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final double textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return MaterialApp(
      title: 'Buah Hati',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(textScaleFactor),
      navigatorKey: NavigationService.navigatorKey,
      onGenerateRoute: AppRoutes.generateRoute,
      initialRoute: AppRoutes.splash,
    );
  }
}
