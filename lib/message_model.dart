import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String message;
  final String response;
  final String watchmanEmail;
  final String adminEmail;
  final Timestamp timestamp;

  Message({
    required this.message,
    required this.response,
    required this.watchmanEmail,
    required this.adminEmail,
    required this.timestamp,
  });

  factory Message.fromFirestore(Map<String, dynamic> firestore) {
    return Message(
      message: firestore['message'],
      response: firestore['response'],
      watchmanEmail: firestore['watchmanEmail'],
      adminEmail: firestore['adminEmail'],
      timestamp: firestore['timestamp'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'response': response,
      'watchmanEmail': watchmanEmail,
      'adminEmail': adminEmail,
      'timestamp': timestamp,
    };
  }
}
