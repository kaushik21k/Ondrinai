import 'package:permission_handler/permission_handler.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class PermissionService {
  static Future<bool> requestAllPermissions() async {
    final permissions = [
      Permission.bluetooth,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
      Permission.locationWhenInUse,
      Permission.nearbyWifiDevices,
    ];

    Map<Permission, PermissionStatus> statuses = await permissions.request();
    
    // Check if all permissions are granted
    bool allGranted = statuses.values.every(
      (status) => status == PermissionStatus.granted
    );

    return allGranted;
  }

  static Future<bool> checkBluetoothEnabled() async {
    // This will be handled by native Android code
    return true; // Placeholder
  }

  static Future<bool> checkWifiEnabled() async {
    // This will be handled by native Android code
    return true; // Placeholder
  }

  static Future<bool> checkLocationEnabled() async {
    bool serviceEnabled = await Permission.location.serviceStatus.isEnabled;
    return serviceEnabled;
  }

  static Future<void> openBluetoothSettings() async {
    const intent = AndroidIntent(
      action: 'android.bluetooth.adapter.action.REQUEST_ENABLE',
    );
    await intent.launch();
  }

  static Future<void> openWifiSettings() async {
    const intent = AndroidIntent(
      action: 'android.settings.WIFI_SETTINGS',
    );
    await intent.launch();
  }

  static Future<void> openLocationSettings() async {
    const intent = AndroidIntent(
      action: 'android.settings.LOCATION_SOURCE_SETTINGS',
    );
    await intent.launch();
  }

  static Future<void> openAppSettings() async {
    await openAppSettings();
  }

  static Future<Map<String, bool>> getSystemStatus() async {
    return {
      'bluetooth': await checkBluetoothEnabled(),
      'wifi': await checkWifiEnabled(),
      'location': await checkLocationEnabled(),
      'permissions': await _checkAllPermissions(),
    };
  }

  static Future<bool> _checkAllPermissions() async {
    final permissions = [
      Permission.bluetooth,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
      Permission.locationWhenInUse,
      Permission.nearbyWifiDevices,
    ];

    for (Permission permission in permissions) {
      if (await permission.status != PermissionStatus.granted) {
        return false;
      }
    }
    return true;
  }

  static Future<int> getAndroidSdkVersion() async {
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    }
    return 0;
  }
}