import 'package:buah_hati/data/services/local_storage.dart';
import 'package:buah_hati/main.dart';
import 'package:buah_hati/use_case/education/education_add_page.dart';
import 'package:buah_hati/use_case/myth_fact/myth_fact_add_page.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  SettingsPageState createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  bool _isAuthenticated = false; // Tracks if the password is correct
  final String correctPassword =
      'admin123'; // Replace with your desired password
  bool _isNotificationOn = false;
  final LocalStorage _localStorage = LocalStorage();

  @override
  void initState() {
    _localStorage.loadNotificationState().then((value) {
      setState(() {
        _isNotificationOn = value;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pengaturan",
            style: TextStyle(
              color: AppColors.secondaryColor,
            )),
        backgroundColor: AppColors.backgroundColor,
      ),
      body: ListView(
        children: [
          ExpansionTile(
            title: const Text('Masuk sebagai Admin'),
            initiallyExpanded: _isAuthenticated,
            onExpansionChanged: (isExpanded) async {
              if (!_isAuthenticated) {
                bool success = await _showPasswordDialog(context);
                if (success) {
                  setState(() {
                    _isAuthenticated = true;
                  });
                }
              }
            },
            children: _isAuthenticated
                ? [
                    ListTile(
                      title: const Text('Tambahkan Konten'),
                      onTap: () {
                        // Navigate to Add Content screen
                        _navigateToAddContent();
                      },
                    ),
                    ListTile(
                      title: const Text('Tambahkan Mitos Fakta'),
                      onTap: () {
                        // Navigate to Add Myth Fact screen
                        _navigateToAddMythFact();
                      },
                    ),
                  ]
                : [],
          ),
          SwitchListTile(
            title: const Text('Aktifkan Pengingat Obat Setiap Pukul 19:00'),
            value: _isNotificationOn,
            onChanged: (value) async {
              setState(() {
                _isNotificationOn = value;
              });
              await _localStorage.saveNotificationState(value);
              if (value) {
                await _scheduleNotification();
              } else {
                await _cancelNotifications();
              }
            },
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _scheduleTestNotification,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('Test Notification'),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () async {
                try {
                  // Sign out using Firebase Auth and navigate to login route
                  await FirebaseAuth.instance.signOut();
                  setState(() {
                    _isAuthenticated = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Berhasil logout')),
                  );
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (route) => false);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Logout gagal: $e')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
              ),
              child: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _showPasswordDialog(BuildContext context) async {
    final TextEditingController passwordController = TextEditingController();
    bool isAuthenticated = false;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Masukkan Password'),
          content: TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Password'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (passwordController.text == 'admin123') {
                  isAuthenticated = true;
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Mohon maaf password salah !')),
                  );
                }
                Navigator.of(context).pop();
              },
              child: const Text('Masuk'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );

    return isAuthenticated;
  }

  Future<void> _scheduleTestNotification() async {
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    final now = tz.TZDateTime.now(tz.local);
    final scheduledTime =
        now.add(const Duration(seconds: 5)); // Test in 5 seconds

    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Notifications for testing purposes',
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
        0, // Unique ID
        'Obatnya Menunggu!', // Title
        'Jangan lupa minum obat yaa!', // Body
        scheduledTime,
        notificationDetails,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Test notification akan muncul dalam 5 detik!')),
    );
  }

  Future<void> _scheduleNotification() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'medicine_channel',
      'Medicine Reminder',
      channelDescription: 'Channel for daily medicine reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidNotificationDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
        0,
        'Pengingat Obat',
        'Sudah jam 19:00, jangan lupa minum obat yaa!',
        _nextInstanceOf19(),
        notificationDetails,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
  }

  tz.TZDateTime _nextInstanceOf19() {
    final now = tz.TZDateTime.now(tz.local);

    final scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, 19);

    final adjustedDate = scheduledDate.isBefore(now)
        ? scheduledDate.add(const Duration(days: 1))
        : scheduledDate;

    return adjustedDate;
  }

  Future<void> _cancelNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  void _navigateToAddContent() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddContentForm()),
    );
  }

  void _navigateToAddMythFact() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddMythFactForm()),
    );
  }
}
