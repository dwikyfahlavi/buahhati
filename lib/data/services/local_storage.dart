import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LocalStorage {
  static const String _dateStatusKey = 'dateStatus';
  static const String _isNotificationOn = 'isNotificationOn';

  // Save data to SharedPreferences
  Future<void> saveDateStatus(Map<String, String> dateStatus) async {
    final prefs = await SharedPreferences.getInstance();
    String encodedData = jsonEncode(dateStatus);
    await prefs.setString(_dateStatusKey, encodedData);
  }

  // Load data from SharedPreferences
  Future<Map<String, String>> loadDateStatus() async {
    final prefs = await SharedPreferences.getInstance();
    String? encodedData = prefs.getString(_dateStatusKey);

    if (encodedData != null) {
      return Map<String, String>.from(jsonDecode(encodedData));
    }
    return {};
  }

  Future<bool> loadNotificationState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isNotificationOn) ?? false;
  }

  Future<void> saveNotificationState(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isNotificationOn, value);
  }
}
