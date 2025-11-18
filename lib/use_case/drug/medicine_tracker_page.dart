import 'package:buah_hati/use_case/drug/medicine_tracker_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MedicineTrackerPage extends StatefulWidget {
  const MedicineTrackerPage({super.key});

  @override
  _MedicineTrackerPageState createState() => _MedicineTrackerPageState();
}

class _MedicineTrackerPageState extends State<MedicineTrackerPage> {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  MedicineTrackerBloc bloc = MedicineTrackerBloc();

  @override
  void initState() {
    super.initState();
    bloc.initData().then((_) {
      _showDialogIfNeeded();
    });
  }

  void _showDialogIfNeeded() {
    if (!bloc.isTodayMarked) {
      Future.delayed(
          Duration.zero, () => _showMarkMedicineDialog(bloc.todayKey));
    }
  }

  void _showMarkMedicineDialog(String date) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          titlePadding: const EdgeInsets.only(left: 24, top: 16),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // SizedBox(width: 2),
              const Text('Waktu Makan Obat', style: TextStyle(fontSize: 20)),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  size: 32,
                ),
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
              ),
            ],
          ),
          content: const Text('Apakah Anda makan obat pada waktu 19:00?'),
          actions: [
            TextButton(
              onPressed: () {
                // Mark as submitted for today and save status
                _markMedicineTimeForToday('green', date);
                Navigator.of(context).pop();
              },
              child: const Text('Tepat Waktu'),
            ),
            TextButton(
              onPressed: () {
                _markMedicineTimeForToday('red', date);
                // Leave the dialog to appear again later
                Navigator.of(context).pop();
              },
              child: const Text('Terlambat'),
            ),
          ],
        );
      },
    );
  }

  void _markMedicineTimeForToday(String status, String date) {
    bloc.updateDateStatus(date, status);
    bloc.setTodayMarked(true);
  }

  Widget _buildCalendar(Map<String, String> dateStatus) {
    DateTime today = DateTime.now();
    List<DateTime> days = List.generate(
      31,
      (index) => DateTime(today.year, today.month, index + 1),
    );

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7, // Days in a week
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: days.length,
      itemBuilder: (context, index) {
        DateTime date = days[index];
        String formattedDate = _dateFormat.format(date);
        String? status = dateStatus[formattedDate];

        return GestureDetector(
          onTap: () {
            final DateTime now = DateTime.now();
            final DateTime tappedDate =
                DateTime(date.year, date.month, date.day);
            final DateTime today = DateTime(now.year, now.month, now.day);

            if (tappedDate.isAfter(today)) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Tidak bisa memilih tanggal'),
                  content: const Text(
                      'Anda tidak dapat memilih tanggal setelah hari ini.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
              return;
            } else {
              _showMarkMedicineDialog(formattedDate);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: status == 'green'
                  ? Colors.green
                  : status == 'red'
                      ? Colors.red
                      : Colors.grey[200],
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('d').format(date),
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInformationList() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.circle, color: Colors.green, size: 16),
              const SizedBox(width: 8),
              SizedBox(
                width: MediaQuery.of(context).size.width - 56,
                child: const Text(
                  'Hijau: Anda makan obat pada waktu yang tepat (sebelum 19:00)',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.circle, color: Colors.red, size: 16),
              SizedBox(width: 8),
              Text(
                'Merah: Anda makan obat setelah 19:00',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  getStatusMessage(Map<String, String> dateStatus) {
    int greenCount =
        dateStatus.values.where((status) => status == 'green').length;
    int redCount = dateStatus.values.where((status) => status == 'red').length;

    if (greenCount == 0 && redCount == 0) {
      return 'Belum ada obat yang dimakan';
    }

    if (greenCount == 31) {
      return 'Semua obat dimakan sebelum 19:00';
    }

    if (redCount == 31) {
      return 'Semua obat dimakan setelah 19:00';
    }

    return 'Obat dimakan: $greenCount hari tepat waktu, $redCount hari terlambat';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengingat Minum Obat'),
      ),
      body: StreamBuilder(
          stream: bloc.dateStatusStream,
          builder: (context, snapshot) {
            Map<String, String> dateStatus = snapshot.data ?? {};
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Text(
                    'Klik pada tanggal untuk menandai waktu makan obat',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _buildCalendar(dateStatus),
                  ),
                  const SizedBox(height: 16),
                  _buildInformationList(),
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      getStatusMessage(dateStatus),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }),
    );
  }
}
