import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/permission_service.dart';
import '../state/sos_state.dart';
import 'send_sos_screen.dart';
import 'received_sos_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isInitializing = true;
  String _statusMessage = 'Initializing Emergency Network...';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Request permissions
    setState(() {
      _statusMessage = 'Requesting Emergency Permissions...';
    });
    
    final granted = await PermissionService.requestAllPermissions();

    if (granted) {
      // Initialize mesh network
      setState(() {
        _statusMessage = 'Starting Emergency Mesh Network...';
      });
      
      try {
        final meshService = ref.read(meshNetworkServiceProvider);
        await meshService.initialize();
        
        setState(() {
          _statusMessage = 'Emergency Network Active';
        });
      } catch (e) {
        setState(() {
          _statusMessage = 'Network Initialization Failed';
        });
      }
    }

    // Finish initialization
    setState(() {
      _isInitializing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show initialization overlay if still initializing
    if (_isInitializing) {
      return Scaffold(
        backgroundColor: AppTheme.emergencyBlack,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Loading indicator
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.emergencyRed,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.emergencyRed.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.emergency,
                    size: 40,
                    color: AppTheme.emergencyWhite,
                  ),
                ),
                
                const SizedBox(height: 32),
                
                Text(
                  'ONDRINAI',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    letterSpacing: 4,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                Text(
                  _statusMessage,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 24),
                
                const CircularProgressIndicator(
                  color: AppTheme.emergencyRed,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Show main home screen after initialization
    final networkStatus = ref.watch(networkStatusProvider);
    final deviceCount = ref.watch(deviceCountProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('ONDRINAI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ReceivedSosScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Network Status Banner
              _buildNetworkStatus(networkStatus, deviceCount),
              
              const SizedBox(height: 48),
              
              // Emergency Instructions
              _buildInstructions(context),
              
              const Spacer(),
              
              // Main SOS Button
              _buildSosButton(context),
              
              const SizedBox(height: 32),
              
              // Secondary Actions
              _buildSecondaryActions(context),
              
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkStatus(
    AsyncValue<bool> networkStatus, 
    AsyncValue<int> deviceCount
  ) {
    final isActive = networkStatus.value ?? false;
    final devices = deviceCount.value ?? 0;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.2) : AppTheme.emergencyRed.withOpacity(0.2),
        border: Border.all(
          color: isActive ? Colors.green : AppTheme.emergencyRed,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isActive ? Icons.wifi : Icons.wifi_off,
                color: isActive ? Colors.green : AppTheme.emergencyRed,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                isActive ? 'EMERGENCY MESH ACTIVE' : 'NETWORK OFFLINE',
                style: TextStyle(
                  color: isActive ? Colors.green : AppTheme.emergencyRed,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 8),
            Text(
              '$devices nearby device${devices != 1 ? 's' : ''}',
              style: const TextStyle(
                color: AppTheme.emergencyWhite,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInstructions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.emergencyAmber.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.emergencyAmber,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Emergency Protocol',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.emergencyAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '• Press and hold the SOS button for 3 seconds\n'
            '• Your location and emergency type will be shared\n'
            '• Messages spread through nearby devices\n'
            '• Works without internet or cellular service',
            style: TextStyle(
              color: AppTheme.emergencyWhite,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSosButton(BuildContext context) {
    return GestureDetector(
      onLongPress: () async {
        // Haptic feedback
        if (await Vibration.hasVibrator() == true) {
          Vibration.vibrate(duration: 200);
        }
        
        // Navigate to SOS sending screen
        if (context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const SendSosScreen(),
            ),
          );
        }
      },
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: AppTheme.emergencyRed,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.emergencyRed.withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 8,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.emergency,
              size: 80,
              color: AppTheme.emergencyWhite,
            ),
            const SizedBox(height: 8),
            Text(
              'SOS',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.emergencyWhite,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'HOLD 3 SEC',
              style: TextStyle(
                color: AppTheme.emergencyWhite,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(
          context,
          icon: Icons.inbox,
          label: 'Received',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ReceivedSosScreen(),
              ),
            );
          },
        ),
        _buildActionButton(
          context,
          icon: Icons.send,
          label: 'Quick SOS',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const SendSosScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        decoration: BoxDecoration(
          color: AppTheme.darkGrey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.emergencyRed.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppTheme.emergencyWhite,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.emergencyWhite,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}