import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/sos_message.dart';
import '../../data/sos_storage.dart';
import '../../../../core/services/mesh_network_service.dart';
import '../../../../core/services/location_service.dart';

// SOS State
class SosState {
  final List<SosMessage> sentMessages;
  final List<SosMessage> receivedMessages;
  final bool isLoading;
  final String? error;

  SosState({
    this.sentMessages = const [],
    this.receivedMessages = const [],
    this.isLoading = false,
    this.error,
  });

  SosState copyWith({
    List<SosMessage>? sentMessages,
    List<SosMessage>? receivedMessages,
    bool? isLoading,
    String? error,
  }) {
    return SosState(
      sentMessages: sentMessages ?? this.sentMessages,
      receivedMessages: receivedMessages ?? this.receivedMessages,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// SOS State Notifier
class SosStateNotifier extends Notifier<SosState> {
  late final MeshNetworkService _meshService;

  @override
  SosState build() {
    _meshService = ref.read(meshNetworkServiceProvider);
    _initialize();
    return SosState();
  }

  void _initialize() {
    // Listen to incoming messages
    _meshService.messageStream.listen((message) {
      _addReceivedMessage(message);
    });
    
    // Load existing messages
    loadMessages();
  }

  Future<void> loadMessages() async {
    state = state.copyWith(isLoading: true);
    
    try {
      final sent = await SosStorage.getSentMessages();
      final received = await SosStorage.getReceivedMessages();
      
      state = state.copyWith(
        sentMessages: sent,
        receivedMessages: received,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load messages: $e',
        isLoading: false,
      );
    }
  }

  Future<void> sendSosMessage({
    required String emergencyType,
    String? textNote,
  }) async {
    state = state.copyWith(isLoading: true);
    
    try {
      // Get current location
      final position = await LocationService.getCurrentLocation();
      
      // Get device ID
      final deviceId = await SosStorage.getDeviceId();
      
      // Create SOS message
      final message = SosMessage(
        senderDeviceId: deviceId,
        emergencyType: emergencyType,
        textNote: textNote,
        latitude: position?.latitude,
        longitude: position?.longitude,
      );
      
      // Send via mesh network
      await _meshService.sendSosMessage(message);
      
      // Update state
      final updatedSent = [...state.sentMessages, message];
      state = state.copyWith(
        sentMessages: updatedSent,
        isLoading: false,
      );
      
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to send SOS: $e',
        isLoading: false,
      );
    }
  }

  void _addReceivedMessage(SosMessage message) {
    // Check if message already exists
    final exists = state.receivedMessages.any(
      (m) => m.messageId == message.messageId
    );
    
    if (!exists) {
      final updatedReceived = [...state.receivedMessages, message];
      state = state.copyWith(receivedMessages: updatedReceived);
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  List<SosMessage> get allMessages {
    final all = [...state.sentMessages, ...state.receivedMessages];
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all;
  }

  List<SosMessage> get recentReceivedMessages {
    return state.receivedMessages
        .where((m) => !m.isExpired)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}

// Providers
final meshNetworkServiceProvider = Provider<MeshNetworkService>((ref) {
  return MeshNetworkService();
});

final sosStateProvider = NotifierProvider<SosStateNotifier, SosState>(() {
  return SosStateNotifier();
});

// Network status provider
final networkStatusProvider = StreamProvider<bool>((ref) {
  final meshService = ref.watch(meshNetworkServiceProvider);
  return Stream.periodic(const Duration(seconds: 2))
      .map((_) => meshService.isNetworkActive);
});

// Device count provider
final deviceCountProvider = StreamProvider<int>((ref) {
  final meshService = ref.watch(meshNetworkServiceProvider);
  return meshService.deviceCountStream;
});