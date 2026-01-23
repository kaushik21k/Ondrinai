import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:nearby_connections/nearby_connections.dart';
import '../../features/sos/domain/models/sos_message.dart';
import '../../features/sos/data/sos_storage.dart';
import '../utils/battery_optimizer.dart';

class MeshNetworkService {
  static const String _serviceId = 'ondrinai_emergency_mesh';
  static const Strategy _strategy = Strategy.P2P_CLUSTER;
  
  bool _isAdvertising = false;
  bool _isDiscovering = false;
  final Set<String> _connectedDevices = {};
  final Set<String> _processedMessages = {};
  final Map<String, int> _connectionAttempts = {};
  
  StreamController<SosMessage>? _messageController;
  StreamController<int>? _deviceCountController;
  Timer? _cleanupTimer;
  Timer? _heartbeatTimer;

  Stream<SosMessage> get messageStream => 
      _messageController?.stream ?? const Stream.empty();
  
  Stream<int> get deviceCountStream => 
      _deviceCountController?.stream ?? const Stream.empty();

  Future<void> initialize() async {
    _messageController = StreamController<SosMessage>.broadcast();
    _deviceCountController = StreamController<int>.broadcast();
    
    // Start cleanup timer for expired messages
    _cleanupTimer = Timer.periodic(
      const Duration(minutes: 10),
      (_) => _cleanupExpiredMessages(),
    );
    
    // Start heartbeat timer to maintain connections
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _sendHeartbeat(),
    );
    
    await _startAdvertising();
    await _startDiscovery();
  }

  Future<void> _startAdvertising() async {
    if (_isAdvertising) return;
    
    try {
      final deviceId = await SosStorage.getDeviceId();
      
      await Nearby().startAdvertising(
        deviceId,
        _strategy,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
      
      _isAdvertising = true;
      print('Started advertising with device ID: $deviceId');
    } catch (e) {
      print('Error starting advertising: $e');
      // Retry after delay
      Timer(const Duration(seconds: 5), () => _startAdvertising());
    }
  }

  Future<void> _startDiscovery() async {
    if (_isDiscovering) return;
    
    try {
      await Nearby().startDiscovery(
        _serviceId,
        _strategy,
        onEndpointFound: _onEndpointFound,
        onEndpointLost: _onEndpointLost,
      );
      
      _isDiscovering = true;
      print('Started discovery for service: $_serviceId');
    } catch (e) {
      print('Error starting discovery: $e');
      // Retry after delay
      Timer(const Duration(seconds: 5), () => _startDiscovery());
    }
  }

  void _onConnectionInitiated(String endpointId, ConnectionInfo info) {
    print('Connection initiated with: $endpointId');
    // Auto-accept all connections for emergency mesh
    Nearby().acceptConnection(
      endpointId,
      onPayLoadRecieved: _onPayloadReceived,
    );
  }

  void _onConnectionResult(String endpointId, Status status) {
    if (status == Status.CONNECTED) {
      _connectedDevices.add(endpointId);
      _connectionAttempts.remove(endpointId);
      _deviceCountController?.add(_connectedDevices.length);
      
      print('Connected to device: $endpointId');
      
      // Send pending messages to newly connected device
      _sendPendingMessages(endpointId);
    } else {
      print('Connection failed with: $endpointId, status: $status');
      _connectionAttempts[endpointId] = (_connectionAttempts[endpointId] ?? 0) + 1;
    }
  }

  void _onDisconnected(String endpointId) {
    _connectedDevices.remove(endpointId);
    _deviceCountController?.add(_connectedDevices.length);
    print('Disconnected from device: $endpointId');
  }

  void _onEndpointFound(String endpointId, String name, String serviceId) {
    print('Found endpoint: $endpointId, name: $name');
    
    // Check if we should attempt connection
    final attempts = _connectionAttempts[endpointId] ?? 0;
    if (!BatteryOptimizer.shouldAttemptConnection(
      failedAttempts: attempts,
      isLowBattery: false, // TODO: Implement battery level checking
      connectedDevices: _connectedDevices.length,
    )) {
      return;
    }
    
    // Request connection to discovered device
    Nearby().requestConnection(
      name,
      endpointId,
      onConnectionInitiated: _onConnectionInitiated,
      onConnectionResult: _onConnectionResult,
      onDisconnected: _onDisconnected,
    );
  }

  void _onEndpointLost(String? endpointId) {
    if (endpointId != null) {
      _connectedDevices.remove(endpointId);
      _deviceCountController?.add(_connectedDevices.length);
      print('Lost endpoint: $endpointId');
    }
  }

  void _onPayloadReceived(String endpointId, Payload payload) {
    if (payload.type == PayloadType.BYTES) {
      try {
        final jsonString = String.fromCharCodes(payload.bytes!);
        final messageData = jsonDecode(jsonString);
        
        // Handle different message types
        if (messageData['type'] == 'heartbeat') {
          _handleHeartbeat(endpointId, messageData);
          return;
        }
        
        final message = SosMessage.fromJson(messageData);
        
        // Check if we've already processed this message
        if (_processedMessages.contains(message.messageId)) {
          return;
        }
        
        _processedMessages.add(message.messageId);
        
        // Save received message
        SosStorage.saveReceivedMessage(message);
        
        // Notify listeners
        _messageController?.add(message);
        
        print('Received SOS message: ${message.messageId}');
        
        // Forward message to other connected devices if it can be forwarded
        if (message.canForward) {
          _forwardMessageAsync(message, excludeEndpoint: endpointId);
        }
      } catch (e) {
        print('Error processing received message: $e');
      }
    }
  }

  void _handleHeartbeat(String endpointId, Map<String, dynamic> data) {
    // Update connection health
    print('Received heartbeat from: $endpointId');
  }

  Future<void> sendSosMessage(SosMessage message) async {
    // Save locally first
    await SosStorage.saveSentMessage(message);
    
    // Broadcast to all connected devices
    await _broadcastMessage(message);
    
    print('Sent SOS message: ${message.messageId}');
  }

  Future<void> _broadcastMessage(SosMessage message) async {
    if (_connectedDevices.isEmpty) {
      print('No connected devices to broadcast to');
      return;
    }
    
    try {
      final jsonString = jsonEncode(message.toJson());
      final bytes = Uint8List.fromList(jsonString.codeUnits);
      
      for (String endpointId in _connectedDevices) {
        try {
          await Nearby().sendBytesPayload(endpointId, bytes);
        } catch (e) {
          print('Failed to send to $endpointId: $e');
        }
      }
    } catch (e) {
      print('Error broadcasting message: $e');
    }
  }

  void _forwardMessageAsync(SosMessage message, {String? excludeEndpoint}) async {
    final deviceId = await SosStorage.getDeviceId();
    final forwardedMessage = message.copyForForwarding(deviceId);
    await _forwardMessage(forwardedMessage, excludeEndpoint: excludeEndpoint);
  }

  Future<void> _forwardMessage(SosMessage message, {String? excludeEndpoint}) async {
    if (_connectedDevices.isEmpty) return;
    
    try {
      final jsonString = jsonEncode(message.toJson());
      final bytes = Uint8List.fromList(jsonString.codeUnits);
      
      for (String endpointId in _connectedDevices) {
        if (endpointId != excludeEndpoint) {
          try {
            await Nearby().sendBytesPayload(endpointId, bytes);
          } catch (e) {
            print('Failed to forward to $endpointId: $e');
          }
        }
      }
    } catch (e) {
      print('Error forwarding message: $e');
    }
  }

  Future<void> _sendPendingMessages(String endpointId) async {
    try {
      final messages = await SosStorage.getAllMessages();
      final forwardableMessages = messages.where((m) => m.canForward).toList();
      
      for (SosMessage message in forwardableMessages) {
        try {
          final jsonString = jsonEncode(message.toJson());
          final bytes = Uint8List.fromList(jsonString.codeUnits);
          await Nearby().sendBytesPayload(endpointId, bytes);
          
          // Small delay to prevent overwhelming the connection
          await Future.delayed(const Duration(milliseconds: 100));
        } catch (e) {
          print('Failed to send pending message to $endpointId: $e');
        }
      }
    } catch (e) {
      print('Error sending pending messages: $e');
    }
  }

  Future<void> _sendHeartbeat() async {
    if (_connectedDevices.isEmpty) return;
    
    try {
      final heartbeat = {
        'type': 'heartbeat',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'deviceId': await SosStorage.getDeviceId(),
      };
      
      final jsonString = jsonEncode(heartbeat);
      final bytes = Uint8List.fromList(jsonString.codeUnits);
      
      for (String endpointId in _connectedDevices) {
        try {
          await Nearby().sendBytesPayload(endpointId, bytes);
        } catch (e) {
          print('Failed to send heartbeat to $endpointId: $e');
        }
      }
    } catch (e) {
      print('Error sending heartbeat: $e');
    }
  }

  Future<void> _cleanupExpiredMessages() async {
    await SosStorage.cleanExpiredMessages();
    
    // Clean processed message IDs (keep only recent ones)
    if (_processedMessages.length > 1000) {
      _processedMessages.clear();
    }
  }

  bool get isNetworkActive => _isAdvertising && _isDiscovering;
  int get connectedDeviceCount => _connectedDevices.length;

  Future<void> dispose() async {
    _cleanupTimer?.cancel();
    _heartbeatTimer?.cancel();
    
    try {
      await Nearby().stopAdvertising();
      await Nearby().stopDiscovery();
      await Nearby().stopAllEndpoints();
    } catch (e) {
      print('Error during cleanup: $e');
    }
    
    _isAdvertising = false;
    _isDiscovering = false;
    _connectedDevices.clear();
    
    await _messageController?.close();
    await _deviceCountController?.close();
  }
}