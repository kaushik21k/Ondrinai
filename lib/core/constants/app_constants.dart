class AppConstants {
  // App Info
  static const String appName = 'Ondrinai';
  static const String appVersion = '1.0.0';
  
  // Emergency Types
  static const List<String> emergencyTypes = [
    'Medical Emergency',
    'Fire',
    'Accident',
    'Natural Disaster',
    'Security Threat',
    'General Emergency'
  ];
  
  // Network Configuration
  static const int bleAdvertisingInterval = 1000; // ms
  static const int bleScanInterval = 2000; // ms
  static const int messageRetryAttempts = 3;
  static const int messageTimeoutMs = 30000;
  static const int maxHopCount = 5;
  static const int defaultTtlHours = 24;
  
  // Storage Keys
  static const String deviceIdKey = 'device_id';
  static const String sosMessagesKey = 'sos_messages';
  static const String receivedMessagesKey = 'received_messages';
  
  // Permissions
  static const List<String> requiredPermissions = [
    'android.permission.BLUETOOTH',
    'android.permission.BLUETOOTH_ADMIN',
    'android.permission.ACCESS_FINE_LOCATION',
    'android.permission.ACCESS_COARSE_LOCATION',
    'android.permission.CHANGE_WIFI_STATE',
    'android.permission.ACCESS_WIFI_STATE',
    'android.permission.NEARBY_WIFI_DEVICES',
  ];
}