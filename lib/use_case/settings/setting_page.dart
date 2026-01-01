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
  final bool isAdmin;
  const SettingsPage(this.isAdmin, {super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isNotificationOn = false;
  final LocalStorage _localStorage = LocalStorage();

  @override
  void initState() {
    super.initState();
    _loadNotificationState();
  }

  Future<void> _loadNotificationState() async {
    final value = await _localStorage.loadNotificationState();
    if (mounted) setState(() => _isNotificationOn = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          "Pengaturan",
          style: TextStyle(
            color: AppColors.secondaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.secondaryColor),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            if (widget.isAdmin) ...[
              _SettingsCard(
                icon: Icons.add_circle_outline,
                title: 'Tambahkan Konten',
                onTap: _navigateToAddContent,
              ),
              _SettingsCard(
                icon: Icons.fact_check_outlined,
                title: 'Tambahkan Mitos Fakta',
                onTap: _navigateToAddMythFact,
              ),
              const SizedBox(height: 16),
            ],
            _SettingsSwitchCard(
              icon: Icons.notifications_active_outlined,
              title: 'Aktifkan Pengingat Obat Setiap Pukul 19:00',
              value: _isNotificationOn,
              onChanged: (value) async {
                setState(() => _isNotificationOn = value);
                await _localStorage.saveNotificationState(value);
                value ? await _scheduleNotification() : await _cancelNotifications();
              },
            ),
            const SizedBox(height: 16),
            _SettingsCard(
              icon: Icons.notifications,
              title: 'Test Notification',
              color: Colors.redAccent,
              onTap: _scheduleTestNotification,
            ),
            const SizedBox(height: 16),
            _SettingsCard(
              icon: Icons.logout,
              title: 'Logout',
              color: Colors.white,
              onTap: _logout,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _scheduleTestNotification() async {
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    final now = tz.TZDateTime.now(tz.local);
    final scheduledTime = now.add(const Duration(seconds: 5));

    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Notifications for testing purposes',
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Obatnya Menunggu!',
      'Jangan lupa minum obat yaa!',
      scheduledTime,
      notificationDetails,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test notification akan muncul dalam 5 detik!')),
      );
    }
  }

  Future<void> _scheduleNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'medicine_channel',
      'Medicine Reminder',
      channelDescription: 'Channel for daily medicine reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Pengingat Obat',
      'Sudah jam 19:00, jangan lupa minum obat yaa!',
      _nextInstanceOf19(),
      notificationDetails,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  tz.TZDateTime _nextInstanceOf19() {
    final now = tz.TZDateTime.now(tz.local);
    final scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, 19);
    return scheduledDate.isBefore(now) ? scheduledDate.add(const Duration(days: 1)) : scheduledDate;
  }

  Future<void> _cancelNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  void _navigateToAddContent() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddContentForm()));
  }

  void _navigateToAddMythFact() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMythFactForm()));
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil logout')),
        );
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout gagal: $e')),
        );
      }
    }
  }
}

class _SettingsCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: color?.withOpacity(0.1) ?? Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.primaryColor),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color ?? AppColors.primaryColor,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _SettingsSwitchCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryColor),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: Switch(
          value: value,
          activeColor: AppColors.primaryColor,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
