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
  late AnimationController _fadeController;
  late AnimationController _progressController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _progressAnimation;
  
  bool _bluetoothReady = false;
  bool _wifiReady = false;
  bool _locationReady = false;
  bool _permissionsReady = false;
  bool _meshReady = false;
  
  String _statusMessage = 'Initializing Emergency Network...';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: AppTheme.normalAnimation,
      vsync: this,
    );
    
    _progressController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));
    
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));
    
    _pulseController.repeat(reverse: true);
    _fadeController.forward();
  }

  Future<void> _initializeApp() async {
    _updateProgress(0.1, 'Checking system requirements...');
    await Future.delayed(const Duration(milliseconds: 500));
    
    await _checkAndRequestPermissions();
    _updateProgress(0.4, 'Configuring emergency radios...');
    
    await _enableRadios();
    _updateProgress(0.7, 'Starting mesh network...');
    
    await _initializeMeshNetwork();
    _updateProgress(1.0, 'Emergency network ready!');
    
    if (_allSystemsReady) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const HomeScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: AppTheme.slowAnimation,
          ),
        );
      }
    }
  }

  void _updateProgress(double progress, String message) {
    setState(() {
      _progress = progress;
      _statusMessage = message;
    });
    _progressController.animateTo(progress);
  }

  Future<void> _checkAndRequestPermissions() async {
    _updateProgress(0.2, 'Requesting emergency permissions...');
    
    final granted = await PermissionService.requestAllPermissions();
    
    setState(() {
      _permissionsReady = granted;
    });
    
    if (!granted) {
      _updateProgress(0.2, 'Permissions required - tap to grant');
    }
  }

  Future<void> _enableRadios() async {
    _updateProgress(0.5, 'Enabling communication systems...');
    
    final status = await PermissionService.getSystemStatus();
    
    setState(() {
      _bluetoothReady = status['bluetooth'] ?? false;
      _wifiReady = status['wifi'] ?? false;
      _locationReady = status['location'] ?? false;
    });
    
    if (!_bluetoothReady || !_wifiReady || !_locationReady) {
      _updateProgress(0.5, 'System configuration required');
    }
  }

  Future<void> _initializeMeshNetwork() async {
    if (!_allRadiosReady) return;
    
    _updateProgress(0.8, 'Establishing emergency mesh network...');
    
    try {
      final meshService = MeshNetworkService();
      await meshService.initialize();
      
      setState(() {
        _meshReady = true;
      });
      
      _updateProgress(1.0, 'Emergency network active');
    } catch (e) {
      _updateProgress(0.8, 'Network initialization failed');
    }
  }

  bool get _allRadiosReady => _bluetoothReady && _wifiReady && _locationReady;
  bool get _allSystemsReady => _permissionsReady && _allRadiosReady && _meshReady;

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  
                  // App Logo with pulse animation
                  _buildAnimatedLogo(),
                  
                  const SizedBox(height: 40),
                  
                  // App Name and tagline
                  _buildAppTitle(),
                  
                  const SizedBox(height: 60),
                  
                  // Progress indicator
                  _buildProgressSection(),
                  
                  const SizedBox(height: 40),
                  
                  // System status indicators
                  _buildSystemStatus(),
                  
                  const Spacer(),
                  
                  // Action button (if needed)
                  if (!_permissionsReady || !_allRadiosReady)
                    _buildActionButton(),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: AppTheme.emergencyGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.emergencyRed.withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Icons.emergency,
              size: 70,
              color: AppTheme.emergencyWhite,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppTitle() {
    return Column(
      children: [
        Text(
          'ONDRINAI',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            letterSpacing: 4,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.emergencyAmber.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.emergencyAmber.withOpacity(0.3)),
          ),
          child: Text(
            'Emergency Communication Network',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.emergencyAmber,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderColor),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            children: [
              Text(
                _statusMessage,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return Column(
                    children: [
                      LinearProgressIndicator(
                        value: _progressAnimation.value,
                        backgroundColor: AppTheme.lightGrey,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _progress == 1.0 ? AppTheme.successGreen : AppTheme.emergencyRed,
                        ),
                        minHeight: 6,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(_progressAnimation.value * 100).toInt()}%',
                        style: TextStyle(
                          color: _progress == 1.0 ? AppTheme.successGreen : AppTheme.emergencyRed,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSystemStatus() {
    final statusItems = [
      ('Permissions', _permissionsReady),
      ('Bluetooth', _bluetoothReady),
      ('Wi-Fi', _wifiReady),
      ('Location', _locationReady),
      ('Mesh Network', _meshReady),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.infoBlue.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.settings,
                  color: AppTheme.infoBlue,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'System Status',
                style: TextStyle(
                  color: AppTheme.emergencyWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...statusItems.map((item) => _buildStatusItem(item.$1, item.$2)),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, bool isReady) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          AnimatedContainer(
            duration: AppTheme.fastAnimation,
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isReady ? AppTheme.successGreen : AppTheme.emergencyRed,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isReady ? AppTheme.successGreen : AppTheme.emergencyRed).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              isReady ? Icons.check : Icons.close,
              size: 16,
              color: AppTheme.emergencyWhite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.emergencyAmber, AppTheme.warningOrange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.emergencyAmber.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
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
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.settings, size: 24),
            const SizedBox(width: 12),
            Text(
              !_permissionsReady 
                  ? 'Grant Permissions'
                  : 'Enable System Services',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}