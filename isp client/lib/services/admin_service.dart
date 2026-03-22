import 'package:cloud_functions/cloud_functions.dart';

class AdminService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<void> notifyAdmin(String message, {String type = 'general'}) async {
    try {
      final result = await _functions.httpsCallable('notifyAdmin').call({
        'message': message,
        'type': type,
      });

      if (result.data['success'] != true) {
        throw Exception('Failed to send notification');
      }
    } catch (e) {
      throw Exception('Error notifying admin: $e');
    }
  }
}