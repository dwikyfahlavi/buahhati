class ContentItem {
  final String id;
  final String type;
  final String title;
  final String url;

  ContentItem({
    required this.id,
    required this.type,
    required this.title,
    required this.url,
  });

  // Convert Firestore document to model
  factory ContentItem.fromFirestore(Map<String, dynamic> json, String id) {
    return ContentItem(
      id: id,
      type: json['type'],
      title: json['title'],
      url: json['url'],
    );
  }

  // Convert model to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'type': type,
      'title': title,
      'url': url,
    };
  }
}
