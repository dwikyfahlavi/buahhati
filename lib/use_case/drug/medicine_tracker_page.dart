import 'package:buah_hati/use_case/drug/medicine_tracker_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MedicineTrackerPage extends StatefulWidget {
  const MedicineTrackerPage({super.key});

  @override
  State<MedicineTrackerPage> createState() => _MedicineTrackerPageState();
}

class _MedicineTrackerPageState extends State<MedicineTrackerPage> {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final MedicineTrackerBloc bloc = MedicineTrackerBloc();

  @override
  void initState() {
    super.initState();
    bloc.initData().then((_) => _showDialogIfNeeded());
  }

  void _showDialogIfNeeded() {
    if (!bloc.isTodayMarked) {
      Future.delayed(Duration.zero, () => _showMarkMedicineDialog(bloc.todayKey));
    }
  }

  void _showMarkMedicineDialog(String date) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _MedicineDialog(
        onMark: (status) {
          _markMedicineTimeForToday(status, date);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _markMedicineTimeForToday(String status, String date) {
    bloc.updateDateStatus(date, status);
    bloc.setTodayMarked(true);
  }

  Widget _buildCalendar(Map<String, String> dateStatus) {
    final today = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(today.year, today.month);
    final days = List.generate(
      daysInMonth,
      (i) => DateTime(today.year, today.month, i + 1),
    );

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          physics: const BouncingScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: days.length,
          itemBuilder: (context, i) {
            final date = days[i];
            final formatted = _dateFormat.format(date);
            final status = dateStatus[formatted];
            final isToday = DateUtils.isSameDay(date, today);

            Color? bgColor;
            if (status == 'green') {
              bgColor = const Color(0xFF43A047); // HIV green
            } else if (status == 'red') {
              bgColor = const Color(0xFFD32F2F); // HIV red
            } else if (isToday) {
              bgColor = Colors.amber[200];
            } else {
              bgColor = Colors.grey[200];
            }

            return GestureDetector(
              onTap: () {
                if (date.isAfter(today)) {
                  showDialog(
                    context: context,
                    builder: (context) => const _InfoDialog(
                      title: 'Tidak bisa memilih tanggal',
                      content: 'Anda tidak dapat memilih tanggal setelah hari ini.',
                    ),
                  );
                } else {
                  _showMarkMedicineDialog(formatted);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bgColor,
                  boxShadow: isToday
                      ? [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 2,
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    color: status == null ? Colors.black87 : Colors.white,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    fontSize: isToday ? 18 : 16,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendDot(color: const Color(0xFF43A047), label: 'Tepat Waktu'),
        const SizedBox(width: 16),
        _LegendDot(color: const Color(0xFFD32F2F), label: 'Terlambat'),
        const SizedBox(width: 16),
        _LegendDot(color: Colors.amber[200]!, label: 'Hari Ini'),
      ],
    );
  }

  String _getStatusMessage(Map<String, String> dateStatus) {
    final green = dateStatus.values.where((s) => s == 'green').length;
    final red = dateStatus.values.where((s) => s == 'red').length;
    if (green == 0 && red == 0) return 'Belum ada obat yang dimakan';
    if (green == dateStatus.length) return 'Semua obat dimakan sebelum 19:00';
    if (red == dateStatus.length) return 'Semua obat dimakan setelah 19:00';
    return 'Obat dimakan: $green hari tepat waktu, $red hari terlambat';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        // backgroundColor: const Color(0xFF43A047),
        title: const Text('Pengingat Minum Obat', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<Map<String, String>>(
        stream: bloc.dateStatusStream,
        builder: (context, snapshot) {
          final dateStatus = snapshot.data ?? {};
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.medication, color: Color(0xFF43A047), size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Klik tanggal untuk menandai waktu minum obat Anda.',
                            style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(child: _buildCalendar(dateStatus)),
                const SizedBox(height: 12),
                _buildLegend(),
                const SizedBox(height: 18),
                Card(
                  color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Color(0xFF43A047)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _getStatusMessage(dateStatus),
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.circle, color: color, size: 16),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

class _MedicineDialog extends StatelessWidget {
  final void Function(String status) onMark;
  const _MedicineDialog({required this.onMark});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titlePadding: const EdgeInsets.only(left: 24, top: 20, right: 8),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Waktu Makan Obat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.close, size: 28),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: const Text('Apakah Anda makan obat pada waktu 19:00?', style: TextStyle(fontSize: 16)),
      actions: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF43A047),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          icon: const Icon(Icons.check, color: Colors.white),
          label: const Text('Tepat Waktu', style: TextStyle(color: Colors.white)),
          onPressed: () => onMark('green'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD32F2F),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          icon: const Icon(Icons.schedule, color: Colors.white),
          label: const Text('Terlambat', style: TextStyle(color: Colors.white)),
          onPressed: () => onMark('red'),
        ),
      ],
    );
  }
}

class _InfoDialog extends StatelessWidget {
  final String title;
  final String content;
  const _InfoDialog({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
