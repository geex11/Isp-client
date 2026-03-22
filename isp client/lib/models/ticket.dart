import 'package:cloud_firestore/cloud_firestore.dart';

class Ticket {
  final String id;
  final String userId;
  final String subject;
  final List<dynamic> messages;
  final String status;
  final DateTime createdAt;

  Ticket({
    required this.id,
    required this.userId,
    required this.subject,
    required this.messages,
    required this.status,
    required this.createdAt,
  });

  factory Ticket.fromMap(Map<String, dynamic> data, String id) {
    return Ticket(
      id: id,
      userId: data['userId'] ?? '',
      subject: data['subject'] ?? '',
      messages: data['messages'] ?? [],
      status: data['status'] ?? 'open',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
