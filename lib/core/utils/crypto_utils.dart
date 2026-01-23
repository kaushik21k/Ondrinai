import 'dart:convert';
import 'package:crypto/crypto.dart';

class CryptoUtils {
  // Simple encryption for SOS messages (basic obfuscation)
  static String encryptMessage(String message, String key) {
    final messageBytes = utf8.encode(message);
    final keyBytes = utf8.encode(key);
    
    final encrypted = <int>[];
    for (int i = 0; i < messageBytes.length; i++) {
      encrypted.add(messageBytes[i] ^ keyBytes[i % keyBytes.length]);
    }
    
    return base64Encode(encrypted);
  }

  // Simple decryption for SOS messages
  static String decryptMessage(String encryptedMessage, String key) {
    try {
      final encryptedBytes = base64Decode(encryptedMessage);
      final keyBytes = utf8.encode(key);
      
      final decrypted = <int>[];
      for (int i = 0; i < encryptedBytes.length; i++) {
        decrypted.add(encryptedBytes[i] ^ keyBytes[i % keyBytes.length]);
      }
      
      return utf8.decode(decrypted);
    } catch (e) {
      return encryptedMessage; // Return original if decryption fails
    }
  }

  // Generate message hash for integrity checking
  static String generateMessageHash(String message) {
    final bytes = utf8.encode(message);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Verify message integrity
  static bool verifyMessageHash(String message, String hash) {
    return generateMessageHash(message) == hash;
  }

  // Generate device fingerprint
  static String generateDeviceFingerprint(String deviceId) {
    final bytes = utf8.encode('$deviceId-ondrinai-emergency');
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 16);
  }
}