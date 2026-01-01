import 'package:buah_hati/data/services/local_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class MedicineTrackerBloc {
  final LocalStorage _localStorage = LocalStorage();
  final Map<String, String> _dateStatus = {};
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final List<Map<String, String>> rows = [];
  bool _isTodayMarked = false;
  String _todayKey = '';

  bool get isTodayMarked => _isTodayMarked;
  String get todayKey => _todayKey;

  final BehaviorSubject<Map<String, String>> _dateStatusSubject = BehaviorSubject<Map<String, String>>.seeded({});
  final BehaviorSubject<List<Map<String, String>>> _rowsSubject = BehaviorSubject<List<Map<String, String>>>.seeded([]);
  final BehaviorSubject<bool> _isTodayMarkedSubject = BehaviorSubject<bool>.seeded(false);

  ValueStream<Map<String, String>> get dateStatusStream => _dateStatusSubject.stream;
  ValueStream<List<Map<String, String>>> get rowsStream => _rowsSubject.stream;
  ValueStream<bool> get isTodayMarkedStream => _isTodayMarkedSubject.stream;

  initData() async {
    await _loadData();
  }

  Future<void> _loadData() async {
    DateTime today = DateTime.now();
    _todayKey = _dateFormat.format(today);

    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    Map<String, String> loadedData = {};

    // Try to load from Firestore first
    try {
      final uid = auth.currentUser?.uid;
      if (uid != null) {
        final doc = await firestore.collection('reminder').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          // Convert dynamic map to Map<String, String>
          data.forEach((key, value) {
            loadedData[key] = value?.toString() ?? '';
          });
        }
      }
    } catch (e) {
      // Fallback to local storage if Firestore fails
      loadedData = await _localStorage.loadDateStatus();
    }

    // If still empty, try local storage
    if (loadedData.isEmpty) {
      loadedData = await _localStorage.loadDateStatus();
    }

    _dateStatus.clear();
    _dateStatus.addAll(loadedData);
    setTodayMarked(_dateStatus.containsKey(_todayKey));
    _dateStatusSubject.add(_dateStatus);
  }

  Future<void> _saveData() async {
    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    await _localStorage.saveDateStatus(_dateStatus);
    await firestore.collection('reminder').doc(auth.currentUser?.uid).set(_dateStatus);
    _loadData();
  }

  Future<void> updateDateStatus(String date, String status) async {
    _dateStatus[date] = status;
    await _saveData();
  }

  Future<void> getDataByDate(DateTime date) async {
    rows.clear();
    final String formattedDate = _dateFormat.format(date);
    try {
      final reminderSnap = await FirebaseFirestore.instance.collection('reminder').get();
      final usersSnap = await FirebaseFirestore.instance.collection('users').get();

      // Build users map: uuid -> displayName (try common fields)
      final Map<String, String> usersMap = {};
      for (var u in usersSnap.docs) {
        final data = u.data();
        String name = '';
        if (data.containsKey('name')) {
          name = (data['name'] ?? '').toString();
        } else if (data.containsKey('fullName')) {
          name = (data['fullName'] ?? '').toString();
        } else if (data.containsKey('fullname')) {
          name = (data['fullname'] ?? '').toString();
        } else if (data.containsKey('displayName')) {
          name = (data['displayName'] ?? '').toString();
        }
        usersMap[u.id] = name.isNotEmpty ? name : u.id;
      }

      for (var doc in reminderSnap.docs) {
        final status = extractStatus(doc.data(), formattedDate: formattedDate);
        if (status != null) {
          final name = usersMap[doc.id] ?? doc.id;
          rows.add({'uuid': doc.id, 'name': name, 'status': status, 'date': formattedDate});
        }
      }
    } catch (e) {
      // Handle errors as needed
    }

    _rowsSubject.sink.add(rows);
  }

  // Helper to extract status for formattedDate from various shapes
  String? extractStatus(dynamic docData, {String? formattedDate}) {
    if (docData == null) return null;

    // If the doc data itself is a map with date keys
    if (docData is Map<String, dynamic>) {
      // direct key
      if (docData.containsKey(formattedDate)) {
        final v = docData[formattedDate];
        return v?.toString();
      }
      // maybe stored as list of maps: [{ "2025-11-10": "green" }, ...]
      for (var val in docData.values) {
        if (val is List) {
          for (var el in val) {
            if (el is Map && el.containsKey(formattedDate)) {
              return el[formattedDate]?.toString();
            }
          }
        } else if (val is Map && val.containsKey(formattedDate)) {
          return val[formattedDate]?.toString();
        }
      }
    }

    // If stored directly as a List at root
    if (docData is List) {
      for (var el in docData) {
        if (el is Map && el.containsKey(formattedDate)) {
          return el[formattedDate]?.toString();
        }
      }
    }

    // If someone saved a JSON string
    if (docData is String) {
      try {
        final parsed = docData;
        // skip expensive parsing; unlikely. Return null.
      } catch (_) {}
    }

    return null;
  }

  setTodayMarked(bool isMarked) {
    _isTodayMarked = isMarked;
    _isTodayMarkedSubject.add(_isTodayMarked);
  }

  void dispose() {
    _dateStatusSubject.close();
    _isTodayMarkedSubject.close();
  }
}
