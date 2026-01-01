import 'package:buah_hati/use_case/drug/medicine_tracker_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MedicineTrackerAdminPage extends StatefulWidget {
  const MedicineTrackerAdminPage({super.key});

  @override
  State<MedicineTrackerAdminPage> createState() => _MedicineTrackerAdminPageState();
}

class _MedicineTrackerAdminPageState extends State<MedicineTrackerAdminPage> {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final MedicineTrackerBloc bloc = MedicineTrackerBloc();

  @override
  void initState() {
    super.initState();
    bloc.initData();
  }

  Widget _buildCalendar(Map<String, String> dateStatus) {
    final today = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(today.year, today.month);
    final firstDayOfWeek = DateTime(today.year, today.month, 1).weekday;
    final days = List<DateTime>.generate(
      daysInMonth,
      (i) => DateTime(today.year, today.month, i + 1),
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(today),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.calendar_month, color: Colors.blue[700]),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                7,
                (i) => Text(
                  DateFormat.E().format(DateTime(2020, 1, i + 6)),
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: daysInMonth + (firstDayOfWeek - 1),
                itemBuilder: (context, idx) {
                  if (idx < firstDayOfWeek - 1) {
                    return const SizedBox.shrink();
                  }
                  final date = days[idx - (firstDayOfWeek - 1)];
                  final formattedDate = _dateFormat.format(date);
                  final status = dateStatus[formattedDate];
                  final isToday = DateTime.now().day == date.day &&
                      DateTime.now().month == date.month &&
                      DateTime.now().year == date.year;

                  Color? bgColor;
                  if (status == 'green') {
                    bgColor = Colors.green[400];
                  } else if (status == 'red') {
                    bgColor = Colors.red[400];
                  } else {
                    bgColor = Colors.grey[200];
                  }

                  return GestureDetector(
                    onTap: () async {
                      if (date.isAfter(DateTime.now())) {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Tidak bisa memilih tanggal'),
                            content: const Text('Anda tidak dapat memilih tanggal setelah hari ini.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                        return;
                      }
                      await bloc.getDataByDate(date);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isToday ? Colors.blue[100] : bgColor,
                        borderRadius: BorderRadius.circular(10),
                        border: isToday ? Border.all(color: Colors.blue, width: 2) : null,
                        boxShadow: [
                          if (isToday)
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              color: isToday
                                  ? Colors.blue[900]
                                  : status == 'green'
                                      ? Colors.white
                                      : status == 'red'
                                          ? Colors.white
                                          : Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          if (status != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Icon(
                                status == 'green' ? Icons.check_circle : Icons.error,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformationList() {
    return StreamBuilder<List<Map<String, String>>>(
      stream: bloc.rowsStream,
      builder: (context, snapShot) {
        final rows = snapShot.data ?? [];
        if (rows.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[400], size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Pilih tanggal untuk melihat status pasien.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }
        final date = _dateFormat.parse(rows.first['date']!);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('d MMM yyyy').format(date),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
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
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color,
                        child: Text(
                          (item['name'] != null && item['name']!.isNotEmpty)
                              ? item['name']!.substring(0, 1).toUpperCase()
                              : '?',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        item['name'] ?? item['uuid']!,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        status == 'green'
                            ? 'Tepat waktu'
                            : status == 'red'
                                ? 'Telat'
                                : status,
                        style: TextStyle(color: color, fontWeight: FontWeight.w500),
                      ),
                      trailing: Icon(
                        status == 'green'
                            ? Icons.check_circle
                            : status == 'red'
                                ? Icons.error
                                : Icons.info_outline,
                        color: color,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Dashboard Pengingat Obat',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.blue),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => bloc.initData(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: StreamBuilder<Map<String, String>>(
        stream: bloc.dateStatusStream,
        builder: (context, snapshot) {
          final dateStatus = snapshot.data ?? {};
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(child: _buildCalendar(dateStatus)),
                const SizedBox(height: 18),
                Expanded(
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: _buildInformationList(),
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
