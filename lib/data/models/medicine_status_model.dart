class MedicineStatus {
  final String date;
  final String status; // 'green' or 'red'

  MedicineStatus({required this.date, required this.status});

  factory MedicineStatus.fromJson(Map<String, dynamic> json) {
    return MedicineStatus(
      date: json['date'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'status': status,
    };
  }
}
