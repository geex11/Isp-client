// dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment.dart';
import '../models/ticket.dart';

class DbService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> getAccountStatus(String uid) async {
    final doc = await _db.collection('clients').doc(uid).get();
    if (doc.exists && doc.data()!.containsKey('status')) {
      return doc.get('status') as String;
    }
    return 'active';
  }

  Future<Map<String, DateTime?>> getSubscriptionDates(String uid) async {
    final doc = await _db.collection('clients').doc(uid).get();
    if (!doc.exists) return {'start': null, 'end': null};

    final data = doc.data();
    if (data == null) return {'start': null, 'end': null};

    DateTime? parse(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
      if (value is DateTime) return value;
      return null;
    }

    return {
      'start': parse(data['subscriptionStart']),
      'end': parse(data['subscriptionEnd']),
    };
  }

  Future<List<Payment>> getPayments(String uid) async {
    final snap = await _db
        .collection('payments')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => Payment.fromMap(d.data(), d.id)).toList();
  }

  Stream<List<Ticket>> ticketsStream(String uid) {
    return _db
        .collection('tickets')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Ticket.fromMap(d.data(), d.id)).toList());
  }

  Future<void> submitTicket(String uid, String subject, String message) async {
    await _db.collection('tickets').add({
      'userId': uid,
      'subject': subject,
      'messages': [
        {
          'from': 'user',
          'text': message,
          'createdAt': DateTime.now().millisecondsSinceEpoch,
        }
      ],
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addReply(String ticketId, String from, String text) async {
    final msg = {
      'from': from,
      'text': text,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };
    await _db.collection('tickets').doc(ticketId).update({
      'messages': FieldValue.arrayUnion([msg]),
    });
  }

  Future<int> getLastTicketViewAt(String uid) async {
    final doc = await _db.collection('clients').doc(uid).get();
    if (!doc.exists) return 0;
    final data = doc.data();
    if (data == null) return 0;
    final value = data['lastTicketViewAt'];
    if (value is int) return value;
    if (value is Timestamp) return value.millisecondsSinceEpoch;
    return 0;
  }

  Future<void> setLastTicketViewAt(String uid, int timestamp) async {
    await _db.collection('clients').doc(uid).set({
      'lastTicketViewAt': timestamp,
    }, SetOptions(merge: true));
  }
}
