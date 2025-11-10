class Drug {
  final String id; // Firestore document ID
  final String name;
  final String dosage;
  final int time;

  Drug({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
  });

  // Factory method to create a Drug instance from Firestore data
  factory Drug.fromFirestore(Map<String, dynamic> data, String id) {
    return Drug(
      id: id,
      name: data['name'] as String,
      dosage: data['dosage'] as String,
      time: data['time'] as int,
    );
  }

  // Method to convert Drug instance to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'dosage': dosage,
      'time': time,
    };
  }
}
