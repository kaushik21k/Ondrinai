import 'dart:async';

class BatteryOptimizer {
  static Timer? _scanTimer;
  static Timer? _advertiseTimer;
  static bool _isLowPowerMode = false;

  // Adaptive scanning intervals based on battery and network conditions
  static const int _normalScanInterval = 2000; // 2 seconds
  static const int _lowPowerScanInterval = 10000; // 10 seconds
  static const int _normalAdvertiseInterval = 1000; // 1 second
  static const int _lowPowerAdvertiseInterval = 5000; // 5 seconds

  static void enableLowPowerMode() {
    _isLowPowerMode = true;
  }

  static void disableLowPowerMode() {
    _isLowPowerMode = false;
  }

  static int get scanInterval {
    return _isLowPowerMode ? _lowPowerScanInterval : _normalScanInterval;
  }

  static int get advertiseInterval {
    return _isLowPowerMode ? _lowPowerAdvertiseInterval : _normalAdvertiseInterval;
  }

  static void startAdaptiveScanning(Function scanFunction) {
    _scanTimer?.cancel();
    _scanTimer = Timer.periodic(
      Duration(milliseconds: scanInterval),
      (_) => scanFunction(),
    );
  }

  static void startAdaptiveAdvertising(Function advertiseFunction) {
    _advertiseTimer?.cancel();
    _advertiseTimer = Timer.periodic(
      Duration(milliseconds: advertiseInterval),
      (_) => advertiseFunction(),
    );
  }

  static void stopAllTimers() {
    _scanTimer?.cancel();
    _advertiseTimer?.cancel();
  }

  // Implement exponential backoff for failed connections
  static int calculateBackoffDelay(int attemptCount) {
    final baseDelay = 1000; // 1 second
    final maxDelay = 30000; // 30 seconds
    final delay = baseDelay * (1 << attemptCount.clamp(0, 5));
    return delay.clamp(baseDelay, maxDelay);
  }

  // Determine if we should attempt connection based on battery and conditions
  static bool shouldAttemptConnection({
    required int failedAttempts,
    required bool isLowBattery,
    required int connectedDevices,
  }) {
    // Don't attempt if too many failures
    if (failedAttempts > 5) return false;
    
    // Be more conservative in low battery mode
    if (isLowBattery && connectedDevices > 2) return false;
    
    // Limit connections in low power mode
    if (_isLowPowerMode && connectedDevices > 3) return false;
    
    return true;
  }
}