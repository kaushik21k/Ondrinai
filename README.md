# Ondrinai - Emergency Communication App

A fully software-based offline emergency communication app that enables SOS message transfer between phones without internet or cellular network, using Bluetooth Low Energy (BLE) for discovery and Wi-Fi Direct for data transfer.

## Features

- **Offline Emergency Communication**: Send and receive SOS messages without internet or cellular service
- **Mesh Network**: Automatic peer-to-peer message forwarding through nearby devices
- **Emergency-Grade UI**: Professional, high-contrast design optimized for emergency situations
- **Automatic Radio Management**: Automatically enables Bluetooth, Wi-Fi, and Location services
- **Battery Optimized**: Adaptive scanning intervals and power management
- **Message Persistence**: Store-and-forward capability for delayed message delivery

## Architecture

### Core Components

- **Flutter Frontend**: Cross-platform UI with emergency-focused design
- **Mesh Network Service**: BLE discovery + Wi-Fi Direct data transfer
- **SOS Message System**: Structured emergency messages with GPS coordinates
- **Local Storage**: Encrypted message persistence using SharedPreferences
- **Permission Management**: Automatic system service enablement

### Message Flow

1. Phone A presses SOS button
2. Message stored locally with GPS coordinates
3. BLE advertising broadcasts device presence
4. Phone B discovers Phone A via BLE scanning
5. Wi-Fi Direct connection established for data transfer
6. SOS message transmitted and stored on Phone B
7. Message appears in Phone B's received messages
8. Message forwarded to other nearby devices (store-carry-forward)

## Technical Implementation

### Network Stack
- **Discovery**: Bluetooth Low Energy (BLE) advertising/scanning
- **Data Transfer**: Nearby Connections API (Wi-Fi Direct/Wi-Fi Aware)
- **Mesh Protocol**: Store-carry-forward with hop count limiting
- **Message Encryption**: Basic XOR encryption for privacy

### SOS Message Structure
```dart
{
  messageId: UUID,
  senderDeviceId: String,
  timestamp: DateTime,
  latitude: double?,
  longitude: double?,
  emergencyType: String,
  textNote: String?,
  hopCount: int,
  ttlHours: int
}
```

### Emergency Types
- Medical Emergency
- Fire
- Accident
- Natural Disaster
- Security Threat
- General Emergency

## Setup Instructions

### Prerequisites
- Flutter SDK 3.10.7+
- Android SDK (API level 21+)
- Android device with BLE and Wi-Fi capabilities

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ondrinai
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Android permissions**
   The app requires the following permissions (already configured in AndroidManifest.xml):
   - Bluetooth (BLE advertising/scanning)
   - Location (required for BLE on Android)
   - Wi-Fi (Wi-Fi Direct connections)
   - Nearby Wi-Fi devices (Android 13+)

4. **Build and run**
   ```bash
   flutter run
   ```

### Android Configuration

The app automatically handles:
- Runtime permission requests
- Bluetooth enablement
- Wi-Fi enablement
- Location service activation

If automatic enablement fails, users are guided through manual system settings.

## Usage

### Sending SOS Messages

1. **Quick SOS**: Press and hold the main SOS button for 3 seconds
2. **Detailed SOS**: Use "Quick SOS" button to add emergency type and notes
3. **Automatic Location**: GPS coordinates are automatically included
4. **Mesh Broadcasting**: Message spreads to all nearby devices

### Receiving SOS Messages

1. **Automatic Reception**: Messages appear automatically when nearby devices send SOS
2. **Message List**: View all received emergency messages
3. **Message Details**: Tap messages to see full details including location and timestamps
4. **Auto-Forwarding**: Received messages are automatically forwarded to other nearby devices

### Network Status

- **Green Status**: Emergency mesh network is active
- **Device Count**: Shows number of nearby emergency-capable devices
- **Offline Mode**: App works completely offline

## Battery Optimization

- **Adaptive Scanning**: Scanning intervals adjust based on battery level
- **Connection Limiting**: Limits simultaneous connections in low power mode
- **Exponential Backoff**: Failed connection attempts use increasing delays
- **Message Cleanup**: Expired messages are automatically removed

## Security Features

- **Message Encryption**: Basic XOR encryption for message privacy
- **Device Fingerprinting**: Unique device identification
- **Message Integrity**: Hash verification for message authenticity
- **No Cloud Dependency**: All data stays on local devices

## File Structure

```
lib/
├── core/
│   ├── constants/          # App constants and configuration
│   ├── services/           # Core services (mesh, location, permissions)
│   ├── theme/              # Emergency UI theme
│   └── utils/              # Utility functions (crypto, battery)
├── features/
│   └── sos/
│       ├── data/           # Data layer (storage)
│       ├── domain/         # Domain models (SOS message)
│       └── presentation/   # UI screens and state management
└── main.dart               # App entry point
```

## Dependencies

### Core Dependencies
- `flutter_riverpod`: State management
- `nearby_connections`: P2P networking
- `permission_handler`: Runtime permissions
- `geolocator`: GPS location services
- `shared_preferences`: Local storage

### Utility Dependencies
- `uuid`: Unique message IDs
- `crypto`: Message encryption
- `intl`: Date/time formatting
- `vibration`: Haptic feedback

## Platform Support

- **Primary**: Android (API 21+)
- **Future**: iOS support planned
- **Requirements**: BLE, Wi-Fi, GPS capabilities

## Emergency Protocol

1. **System Readiness**: Ensure all radios are enabled
2. **SOS Activation**: Press and hold SOS button
3. **Message Creation**: Add emergency type and optional details
4. **Automatic Broadcasting**: Message spreads through mesh network
5. **Continuous Forwarding**: Messages propagate to maximize reach

## Limitations

- **Range**: Limited by Bluetooth/Wi-Fi Direct range (~100m)
- **Battery**: Continuous scanning impacts battery life
- **Platform**: Currently Android-only implementation
- **Encryption**: Basic encryption (not military-grade)

## Contributing

This is an emergency communication system. Contributions should prioritize:
1. Reliability and stability
2. Battery efficiency
3. Network robustness
4. User safety

## License

[Add appropriate license for emergency communication software]

## Emergency Disclaimer

This app is designed to supplement, not replace, official emergency services. Always contact local emergency services (911, 112, etc.) when available.
