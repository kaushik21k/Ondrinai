import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models/sos_message.dart';
import '../../../core/constants/app_constants.dart';

class SosStorage {
  static const String _sentMessagesKey = 'sent_sos_messages';
  static const String _receivedMessagesKey = 'received_sos_messages';

  // Save sent SOS message
  static Future<void> saveSentMessage(SosMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final messages = await getSentMessages();
    messages.add(message);
    
    final jsonList = messages.map((m) => m.toJson()).toList();
    await prefs.setString(_sentMessagesKey, jsonEncode(jsonList));
  }

  // Save received SOS message
  static Future<void> saveReceivedMessage(SosMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final messages = await getReceivedMessages();
    
    // Check for duplicates
    if (messages.any((m) => m.messageId == message.messageId)) {
      return; // Already exists
    }
    
    messages.add(message);
    
    final jsonList = messages.map((m) => m.toJson()).toList();
    await prefs.setString(_receivedMessagesKey, jsonEncode(jsonList));
  }

  // Get all sent messages
  static Future<List<SosMessage>> getSentMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_sentMessagesKey);
    
    if (jsonString == null) return [];
    
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => SosMessage.fromJson(json)).toList();
  }

  // Get all received messages
  static Future<List<SosMessage>> getReceivedMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_receivedMessagesKey);
    
    if (jsonString == null) return [];
    
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => SosMessage.fromJson(json)).toList();
  }

  // Get all messages (sent + received)
  static Future<List<SosMessage>> getAllMessages() async {
    final sent = await getSentMessages();
    final received = await getReceivedMessages();
    
    final all = [...sent, ...received];
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    return all;
  }

  // Clean expired messages
  static Future<void> cleanExpiredMessages() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Clean sent messages
    final sentMessages = await getSentMessages();
    final validSent = sentMessages.where((m) => !m.isExpired).toList();
    final sentJsonList = validSent.map((m) => m.toJson()).toList();
    await prefs.setString(_sentMessagesKey, jsonEncode(sentJsonList));
    
    // Clean received messages
    final receivedMessages = await getReceivedMessages();
    final validReceived = receivedMessages.where((m) => !m.isExpired).toList();
    final receivedJsonList = validReceived.map((m) => m.toJson()).toList();
    await prefs.setString(_receivedMessagesKey, jsonEncode(receivedJsonList));
  }

  // Check if message exists (to prevent duplicates)
  static Future<bool> messageExists(String messageId) async {
    final allMessages = await getAllMessages();
    return allMessages.any((m) => m.messageId == messageId);
  }

  // Get device ID
  static Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString(AppConstants.deviceIdKey);
    
    if (deviceId == null) {
      deviceId = DateTime.now().millisecondsSinceEpoch.toString();
      await prefs.setString(AppConstants.deviceIdKey, deviceId);
    }
    
    return deviceId;
  }
}