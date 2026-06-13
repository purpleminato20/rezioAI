import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../providers/app_state.dart';

class MessageQueueService {
  static const String _queueKey = 'pending_messages_queue';

  static Future<void> queueMessage(Message message) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_queueKey) ?? [];
    queue.add(jsonEncode(message.toJson()));
    await prefs.setStringList(_queueKey, queue);
  }

  static Future<List<Message>> getPendingMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_queueKey) ?? [];
    return queue
        .map((m) => Message.fromJson(jsonDecode(m)))
        .toList();
  }

  static Future<void> removeMessage(String messageId) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_queueKey) ?? [];
    queue.removeWhere((m) {
      final msg = Message.fromJson(jsonDecode(m));
      return msg.id == messageId;
    });
    await prefs.setStringList(_queueKey, queue);
  }

  static Future<void> clearQueue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_queueKey);
  }

  static Future<int> getPendingCount() async {
    final prefs = await SharedPreferences.getInstance();
    final queue = prefs.getStringList(_queueKey) ?? [];
    return queue.length;
  }
}
