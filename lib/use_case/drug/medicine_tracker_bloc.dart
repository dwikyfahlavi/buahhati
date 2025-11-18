import 'package:buah_hati/data/services/local_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class MedicineTrackerBloc {
  final LocalStorage _localStorage = LocalStorage();
  final Map<String, String> _dateStatus = {};
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  bool _isTodayMarked = false;
  String _todayKey = '';

  bool get isTodayMarked => _isTodayMarked;
  String get todayKey => _todayKey;

  final BehaviorSubject<Map<String, String>> _dateStatusSubject =
      BehaviorSubject<Map<String, String>>.seeded({});
  final BehaviorSubject<bool> _isTodayMarkedSubject =
      BehaviorSubject<bool>.seeded(false);

  ValueStream<Map<String, String>> get dateStatusStream =>
      _dateStatusSubject.stream;
  ValueStream<bool> get isTodayMarkedStream => _isTodayMarkedSubject.stream;

  initData() async {
    await _loadData();
  }

  Future<void> _loadData() async {
    DateTime today = DateTime.now();
    _todayKey = _dateFormat.format(today);
    Map<String, String> loadedData = await _localStorage.loadDateStatus();
    _dateStatus.addAll(loadedData);
    setTodayMarked(_dateStatus.containsKey(_todayKey));
    _dateStatusSubject.add(_dateStatus);
  }

  Future<void> _saveData() async {
    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    await _localStorage.saveDateStatus(_dateStatus);
    await firestore
        .collection('reminder')
        .doc(auth.currentUser?.uid)
        .set(_dateStatus);
    _loadData();
  }

  Future<void> updateDateStatus(String date, String status) async {
    _dateStatus[date] = status;
    await _saveData();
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
