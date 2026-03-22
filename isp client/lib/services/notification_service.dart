import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> listenForReplies(String userId) {
    return _db
        .collection('tickets')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final replies = <Map<String, dynamic>>[];
      
      for (var doc in snap.docs) {
        final data = doc.data();
        final messages = List.from(data['messages'] ?? []);
        
        // Find admin replies (from: 'admin')
        for (var msg in messages) {
          if (msg['from'] == 'admin') {
            replies.add({
              'ticketId': doc.id,
              'subject': data['subject'] ?? 'Support Ticket',
              'message': msg['text'] ?? '',
              'time': msg['createdAt'] ?? 0,
            });
          }
        }
      }
      
      return replies;
    });
  }
}
