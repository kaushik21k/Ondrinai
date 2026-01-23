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

class _HomeScreenState extends ConsumerState<HomeScreen> 
    with TickerProviderStateMixin {
  bool _isInitializing = true;
  String _statusMessage = 'Initializing Emergency Network...';
  
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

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
      duration: AppTheme.slowAnimation,
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 0.9,
      end: 1.1,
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
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.elasticOut,
    ));
    
    _pulseController.repeat(reverse: true);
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
    
    _fadeController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show initialization overlay if still initializing
    if (_isInitializing) {
      return _buildInitializationScreen();
    }

    // Show main home screen after initialization
    final networkStatus = ref.watch(networkStatusProvider);
    final deviceCount = ref.watch(deviceCountProvider);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(),
                  SliverPadding(
                    padding: const EdgeInsets.all(24.0),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildNetworkStatus(networkStatus, deviceCount),
                        const SizedBox(height: 32),
                        _buildQuickStats(),
                        const SizedBox(height: 40),
                        _buildMainSosButton(),
                        const SizedBox(height: 40),
                        _buildActionGrid(),
                        const SizedBox(height: 32),
                        _buildEmergencyTips(),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitializationScreen() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: AppTheme.emergencyGradient,
                          shape: BoxShape.circle,
                          boxShadow: AppTheme.emergencyShadow,
                        ),
                        child: const Icon(
                          Icons.emergency,
                          size: 50,
                          color: AppTheme.emergencyWhite,
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 32),
                
                Text(
                  'ONDRINAI',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  'Emergency Communication Network',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.emergencyAmber,
                  ),
                ),
                
                const SizedBox(height: 48),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Text(
                    _statusMessage,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 32),
                
                const CircularProgressIndicator(
                  color: AppTheme.emergencyRed,
                  strokeWidth: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'ONDRINAI',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        centerTitle: true,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.emergencyRed.withOpacity(0.1),
                Colors.transparent,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: const Icon(Icons.inbox, size: 20),
          ),
          onPressed: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const ReceivedSosScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween(begin: const Offset(1.0, 0.0), end: Offset.zero),
                    ),
                    child: child,
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildNetworkStatus(
    AsyncValue<bool> networkStatus, 
    AsyncValue<int> deviceCount
  ) {
    final isActive = networkStatus.value ?? false;
    final devices = deviceCount.value ?? 0;
    
    return AnimatedContainer(
      duration: AppTheme.normalAnimation,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive 
              ? [AppTheme.successGreen.withOpacity(0.2), AppTheme.successGreen.withOpacity(0.1)]
              : [AppTheme.emergencyRed.withOpacity(0.2), AppTheme.emergencyRed.withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppTheme.successGreen : AppTheme.emergencyRed,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isActive ? AppTheme.successGreen : AppTheme.emergencyRed).withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isActive ? AppTheme.successGreen : AppTheme.emergencyRed,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isActive ? Icons.wifi : Icons.wifi_off,
                  color: AppTheme.emergencyWhite,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isActive ? 'EMERGENCY MESH ACTIVE' : 'NETWORK OFFLINE',
                style: TextStyle(
                  color: isActive ? AppTheme.successGreen : AppTheme.emergencyRed,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.successGreen.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$devices nearby device${devices != 1 ? 's' : ''} connected',
                style: const TextStyle(
                  color: AppTheme.emergencyWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    final sosState = ref.watch(sosStateProvider);
    final sentCount = sosState.sentMessages.length;
    final receivedCount = sosState.receivedMessages.where((m) => !m.isExpired).length;
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.send,
            label: 'Sent',
            value: sentCount.toString(),
            color: AppTheme.infoBlue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.inbox,
            label: 'Received',
            value: receivedCount.toString(),
            color: AppTheme.emergencyAmber,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.emergencyWhite.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainSosButton() {
    return Center(
      child: GestureDetector(
        onLongPress: () async {
          if (await Vibration.hasVibrator() == true) {
            Vibration.vibrate(duration: 200);
          }
          
          if (context.mounted) {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const SendSosScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return ScaleTransition(
                    scale: animation.drive(
                      Tween(begin: 0.8, end: 1.0).chain(
                        CurveTween(curve: Curves.elasticOut),
                      ),
                    ),
                    child: child,
                  );
                },
              ),
            );
          }
        },
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  gradient: AppTheme.emergencyGradient,
                  shape: BoxShape.circle,
                  boxShadow: AppTheme.emergencyShadow,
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
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.emergencyWhite.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'HOLD 3 SEC',
                        style: TextStyle(
                          color: AppTheme.emergencyWhite,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActionGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildActionCard(
          icon: Icons.inbox,
          title: 'Received',
          subtitle: 'View messages',
          color: AppTheme.emergencyAmber,
          onTap: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const ReceivedSosScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween(begin: const Offset(1.0, 0.0), end: Offset.zero),
                    ),
                    child: child,
                  );
                },
              ),
            );
          },
        ),
        _buildActionCard(
          icon: Icons.send,
          title: 'Quick SOS',
          subtitle: 'Send emergency',
          color: AppTheme.warningOrange,
          onTap: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const SendSosScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return ScaleTransition(
                    scale: animation.drive(
                      Tween(begin: 0.8, end: 1.0).chain(
                        CurveTween(curve: Curves.elasticOut),
                      ),
                    ),
                    child: child,
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderColor),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.emergencyWhite.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyTips() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.emergencyAmber.withOpacity(0.3)),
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
                  color: AppTheme.emergencyAmber.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  color: AppTheme.emergencyAmber,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Emergency Protocol',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.emergencyAmber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTipItem('Press and hold the SOS button for 3 seconds'),
          _buildTipItem('Your location and emergency type will be shared'),
          _buildTipItem('Messages spread through nearby devices'),
          _buildTipItem('Works without internet or cellular service'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppTheme.emergencyAmber,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}