import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  final String id;
  final String userId;
  final double amount;
  final String status;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.userId,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory Payment.fromMap(Map<String, dynamic> data, String id) {
    return Payment(
      id: id,
      userId: data['userId'] ?? '',
      amount: (data['amount'] as num).toDouble(),
      status: data['status'] ?? 'UNPAID',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
