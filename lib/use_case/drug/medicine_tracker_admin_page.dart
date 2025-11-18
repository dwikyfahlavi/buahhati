import 'package:buah_hati/use_case/drug/medicine_tracker_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MedicineTrackerAdminPage extends StatefulWidget {
  const MedicineTrackerAdminPage({super.key});

  @override
  _MedicineTrackerAdminPageState createState() =>
      _MedicineTrackerAdminPageState();
}

class _MedicineTrackerAdminPageState extends State<MedicineTrackerAdminPage> {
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

  /// New: when tapping a date, fetch 'reminder' and 'users', combine by doc.id (UUID)
  Future<void> _showUsersForDateDialog(DateTime date) async {
    final String formattedDate = _dateFormat.format(date);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final reminderSnap =
          await FirebaseFirestore.instance.collection('reminder').get();
      final usersSnap =
          await FirebaseFirestore.instance.collection('users').get();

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

      // Helper to extract status for formattedDate from various shapes
      String? extractStatus(dynamic docData) {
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

      final List<Map<String, String>> rows = [];
      for (var doc in reminderSnap.docs) {
        final status = extractStatus(doc.data());
        if (status != null) {
          final name = usersMap[doc.id] ?? doc.id;
          rows.add({'uuid': doc.id, 'name': name, 'status': status});
        }
      }

      // close loading
      Navigator.of(context).pop();

      // show result dialog
      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: const BoxDecoration(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12))),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat('d MMM yyyy').format(date),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        )
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (rows.isEmpty)
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            'Tidak ada data pengingat untuk tanggal ini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 16),
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        itemCount: rows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final item = rows[idx];
                          final status = item['status'] ?? '';
                          final color = status == 'green'
                              ? Colors.green
                              : status == 'red'
                                  ? Colors.red
                                  : Colors.grey;
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color,
                                child: Text(
                                  (item['name'] != null &&
                                          item['name']!.isNotEmpty)
                                      ? item['name']!
                                          .substring(0, 1)
                                          .toUpperCase()
                                      : '?',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(item['name'] ?? item['uuid']!),
                              subtitle: Text(
                                status == 'green'
                                    ? 'Tepat waktu'
                                    : status == 'red'
                                        ? 'Telat'
                                        : status,
                                style: TextStyle(color: color),
                              ),
                              trailing: Icon(
                                status == 'green'
                                    ? Icons.check_circle
                                    : Icons.error,
                                color: color,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Tutup'),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      // close loading and show error
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Terjadi kesalahan'),
          content: Text(e.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            )
          ],
        ),
      );
    }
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
              // New behavior: show all users + their status for the tapped date
              _showUsersForDateDialog(date);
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
