import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/mesh_network_service.dart';
import '../../../../core/theme/app_theme.dart';
import 'home_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  bool _bluetoothReady = false;
  bool _wifiReady = false;
  bool _locationReady = false;
  bool _permissionsReady = false;
  bool _meshReady = false;
  
  String _statusMessage = 'Initializing Emergency Network...';

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _pulseController.repeat(reverse: true);
    
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _checkAndRequestPermissions();
    await _enableRadios();
    await _initializeMeshNetwork();
    
    if (_allSystemsReady) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    }
  }

  Future<void> _checkAndRequestPermissions() async {
    setState(() {
      _statusMessage = 'Requesting Emergency Permissions...';
    });
    
    final granted = await PermissionService.requestAllPermissions();
    
    setState(() {
      _permissionsReady = granted;
      if (!granted) {
        _statusMessage = 'Permissions Required - Tap to Grant';
      }
    });
  }

  Future<void> _enableRadios() async {
    setState(() {
      _statusMessage = 'Enabling Emergency Radios...';
    });
    
    final status = await PermissionService.getSystemStatus();
    
    setState(() {
      _bluetoothReady = status['bluetooth'] ?? false;
      _wifiReady = status['wifi'] ?? false;
      _locationReady = status['location'] ?? false;
    });
    
    if (!_bluetoothReady || !_wifiReady || !_locationReady) {
      setState(() {
        _statusMessage = 'System Configuration Required';
      });
    }
  }

  Future<void> _initializeMeshNetwork() async {
    if (!_allRadiosReady) return;
    
    setState(() {
      _statusMessage = 'Starting Emergency Mesh Network...';
    });
    
    try {
      final meshService = MeshNetworkService();
      await meshService.initialize();
      
      setState(() {
        _meshReady = true;
        _statusMessage = 'Emergency Network Active';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Network Initialization Failed';
      });
    }
  }

  bool get _allRadiosReady => _bluetoothReady && _wifiReady && _locationReady;
  bool get _allSystemsReady => _permissionsReady && _allRadiosReady && _meshReady;

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.emergencyBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Title
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 120,
                      height: 120,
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
                        size: 60,
                        color: AppTheme.emergencyWhite,
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 32),
              
              // App Name
              Text(
                'ONDRINAI',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  letterSpacing: 4,
                  fontWeight: FontWeight.w900,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Emergency Communication Network',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.emergencyAmber,
                ),
              ),
              
              const SizedBox(height: 48),
              
              // Status Message
              Text(
                _statusMessage,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 32),
              
              // System Status Indicators
              _buildSystemStatus(),
              
              const SizedBox(height: 48),
              
              // Action Button (if needed)
              if (!_permissionsReady || !_allRadiosReady)
                _buildActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSystemStatus() {
    return Column(
      children: [
        _buildStatusItem('Permissions', _permissionsReady),
        const SizedBox(height: 12),
        _buildStatusItem('Bluetooth', _bluetoothReady),
        const SizedBox(height: 12),
        _buildStatusItem('Wi-Fi', _wifiReady),
        const SizedBox(height: 12),
        _buildStatusItem('Location', _locationReady),
        const SizedBox(height: 12),
        _buildStatusItem('Mesh Network', _meshReady),
      ],
    );
  }

  Widget _buildStatusItem(String label, bool isReady) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: isReady ? Colors.green : AppTheme.emergencyRed,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isReady ? Icons.check : Icons.close,
            size: 14,
            color: AppTheme.emergencyWhite,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    return ElevatedButton(
      onPressed: () async {
        if (!_permissionsReady) {
          await PermissionService.requestAllPermissions();
        } else if (!_bluetoothReady) {
          await PermissionService.openBluetoothSettings();
        } else if (!_wifiReady) {
          await PermissionService.openWifiSettings();
        } else if (!_locationReady) {
          await PermissionService.openLocationSettings();
        }
        
        // Re-check status after user action
        await Future.delayed(const Duration(seconds: 1));
        await _enableRadios();
        await _initializeMeshNetwork();
      },
      child: Text(
        !_permissionsReady 
            ? 'Grant Permissions'
            : 'Enable System Services',
      ),
    );
  }
}