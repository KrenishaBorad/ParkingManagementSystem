import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  String id;
  String title;
  String description;
  DateTime timestamp;
  Map<String, int> reactions;

  Note({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.reactions,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'timestamp': timestamp,
      'reactions': reactions,
    };
  }

  static Note fromMap(String id, Map<String, dynamic> map) {
    return Note(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      reactions: Map<String, int>.from(map['reactions'] ?? {}),
    );
  }
}
