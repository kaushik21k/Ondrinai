import 'package:uuid/uuid.dart';

class SosMessage {
  final String messageId;
  final String senderDeviceId;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final String emergencyType;
  final String? textNote;
  final int hopCount;
  final int ttlHours;
  final bool isReceived;

  SosMessage({
    String? messageId,
    required this.senderDeviceId,
    DateTime? timestamp,
    this.latitude,
    this.longitude,
    required this.emergencyType,
    this.textNote,
    this.hopCount = 0,
    this.ttlHours = 24,
    this.isReceived = false,
  })  : messageId = messageId ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  // Check if message is expired
  bool get isExpired {
    final expiryTime = timestamp.add(Duration(hours: ttlHours));
    return DateTime.now().isAfter(expiryTime);
  }

  // Check if message can be forwarded
  bool get canForward {
    return hopCount < 5 && !isExpired;
  }

  // Create a copy for forwarding (increment hop count)
  SosMessage copyForForwarding(String forwarderDeviceId) {
    return SosMessage(
      messageId: messageId,
      senderDeviceId: senderDeviceId,
      timestamp: timestamp,
      latitude: latitude,
      longitude: longitude,
      emergencyType: emergencyType,
      textNote: textNote,
      hopCount: hopCount + 1,
      ttlHours: ttlHours,
      isReceived: true,
    );
  }

  // Convert to JSON for transmission
  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'senderDeviceId': senderDeviceId,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'latitude': latitude,
      'longitude': longitude,
      'emergencyType': emergencyType,
      'textNote': textNote,
      'hopCount': hopCount,
      'ttlHours': ttlHours,
      'isReceived': isReceived,
    };
  }

  // Create from JSON
  factory SosMessage.fromJson(Map<String, dynamic> json) {
    return SosMessage(
      messageId: json['messageId'],
      senderDeviceId: json['senderDeviceId'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      emergencyType: json['emergencyType'],
      textNote: json['textNote'],
      hopCount: json['hopCount'] ?? 0,
      ttlHours: json['ttlHours'] ?? 24,
      isReceived: json['isReceived'] ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SosMessage && other.messageId == messageId;
  }

  @override
  int get hashCode => messageId.hashCode;

  @override
  String toString() {
    return 'SosMessage(id: $messageId, type: $emergencyType, hops: $hopCount)';
  }
}