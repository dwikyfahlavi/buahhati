class MythFact {
  final String id; // Firestore document ID
  final String question;
  final String answer;
  bool isExpanded;

  MythFact({
    required this.id,
    required this.question,
    required this.answer,
    required this.isExpanded,
  });

  MythFact copyWith({
    String? id,
    String? question,
    String? answer,
    bool? isExpanded,
  }) {
    return MythFact(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }

  // Factory method to create an instance from Firestore data
  factory MythFact.fromFirestore(Map<String, dynamic> data, String id) {
    return MythFact(
      id: id,
      question: data['question'] as String,
      answer: data['answer'] as String,
      isExpanded: false,
    );
  }

  // Method to convert the model into a Firestore-compatible format
  Map<String, dynamic> toFirestore() {
    return {
      'question': question,
      'answer': answer,
    };
  }
}
