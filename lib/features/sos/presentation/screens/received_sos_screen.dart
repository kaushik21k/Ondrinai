import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../state/sos_state.dart';
import '../../domain/models/sos_message.dart';

class ReceivedSosScreen extends ConsumerStatefulWidget {
  const ReceivedSosScreen({super.key});

  @override
  ConsumerState<ReceivedSosScreen> createState() => _ReceivedSosScreenState();
}

class _ReceivedSosScreenState extends ConsumerState<ReceivedSosScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  String _filterType = 'All';
  
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: AppTheme.normalAnimation,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final sosState = ref.watch(sosStateProvider);
    final allMessages = sosState.receivedMessages
        .where((m) => !m.isExpired)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    final filteredMessages = _filterType == 'All' 
        ? allMessages
        : allMessages.where((m) => m.emergencyType == _filterType).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(allMessages.length),
                if (allMessages.isNotEmpty) _buildFilterChips(allMessages),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: filteredMessages.isEmpty
                      ? SliverFillRemaining(
                          child: _buildEmptyState(context),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _buildMessageCard(
                                context, 
                                filteredMessages[index],
                                index,
                              );
                            },
                            childCount: filteredMessages.length,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(int messageCount) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: const Icon(Icons.arrow_back, size: 20),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Emergency Messages',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '$messageCount active message${messageCount != 1 ? 's' : ''}',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.emergencyWhite.withOpacity(0.7),
              ),
            ),
          ],
        ),
        centerTitle: false,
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
            child: const Icon(Icons.refresh, size: 20),
          ),
          onPressed: () {
            ref.read(sosStateProvider.notifier).loadMessages();
          },
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildFilterChips(List<SosMessage> messages) {
    final emergencyTypes = ['All', ...messages.map((m) => m.emergencyType).toSet()];
    
    return SliverToBoxAdapter(
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: emergencyTypes.length,
          itemBuilder: (context, index) {
            final type = emergencyTypes.elementAt(index);
            final isSelected = _filterType == type;
            final count = type == 'All' 
                ? messages.length 
                : messages.where((m) => m.emergencyType == type).length;
            
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilterChip(
                selected: isSelected,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (type != 'All') ...[
                      Icon(
                        _getEmergencyIcon(type),
                        size: 16,
                        color: isSelected ? AppTheme.emergencyWhite : AppTheme.emergencyRed,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(type == 'All' ? 'All' : type.split(' ').first),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? AppTheme.emergencyWhite.withOpacity(0.2)
                            : AppTheme.emergencyRed.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        count.toString(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppTheme.emergencyWhite : AppTheme.emergencyRed,
                        ),
                      ),
                    ),
                  ],
                ),
                onSelected: (selected) {
                  setState(() {
                    _filterType = type;
                  });
                },
                backgroundColor: AppTheme.cardBackground,
                selectedColor: AppTheme.emergencyRed,
                checkmarkColor: AppTheme.emergencyWhite,
                side: BorderSide(
                  color: isSelected ? AppTheme.emergencyRed : AppTheme.borderColor,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Icon(
                Icons.inbox_outlined,
                size: 64,
                color: AppTheme.emergencyWhite.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _filterType == 'All' 
                  ? 'No Emergency Messages'
                  : 'No $_filterType Messages',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.emergencyWhite.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _filterType == 'All'
                  ? 'When nearby devices send SOS messages,\nthey will appear here.'
                  : 'No messages of this type have been\nreceived recently.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.emergencyWhite.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 32),
            if (_filterType != 'All')
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _filterType = 'All';
                  });
                },
                icon: const Icon(Icons.clear_all),
                label: const Text('Show All Messages'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.cardBackground,
                  foregroundColor: AppTheme.emergencyWhite,
                  side: const BorderSide(color: AppTheme.borderColor),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageCard(BuildContext context, SosMessage message, int index) {
    final timeAgo = _getTimeAgo(message.timestamp);
    final distance = _calculateDistance(message);

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: InkWell(
                  onTap: () => _showMessageDetails(context, message),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMessageHeader(message, timeAgo),
                        const SizedBox(height: 16),
                        if (message.textNote != null && message.textNote!.isNotEmpty)
                          _buildMessageContent(message),
                        _buildMessageFooter(message, distance),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageHeader(SosMessage message, String timeAgo) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getEmergencyColor(message.emergencyType).withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getEmergencyIcon(message.emergencyType),
            size: 20,
            color: _getEmergencyColor(message.emergencyType),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.emergencyType,
                style: const TextStyle(
                  color: AppTheme.emergencyWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Device: ${message.senderDeviceId.substring(0, 8)}...',
                style: TextStyle(
                  color: AppTheme.emergencyWhite.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.emergencyAmber.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            timeAgo,
            style: const TextStyle(
              color: AppTheme.emergencyAmber,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageContent(SosMessage message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Text(
        message.textNote!,
        style: const TextStyle(
          color: AppTheme.emergencyWhite,
          fontSize: 14,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildMessageFooter(SosMessage message, String? distance) {
    return Row(
      children: [
        _buildInfoChip(
          icon: Icons.location_on,
          text: distance ?? 'Location unknown',
          color: AppTheme.infoBlue,
        ),
        const SizedBox(width: 12),
        if (message.hopCount > 0)
          _buildInfoChip(
            icon: Icons.share,
            text: '${message.hopCount} hop${message.hopCount != 1 ? 's' : ''}',
            color: AppTheme.emergencyAmber,
          ),
        const Spacer(),
        _buildPriorityIndicator(message.emergencyType),
      ],
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityIndicator(String emergencyType) {
    final priority = _getEmergencyPriority(emergencyType);
    final color = _getPriorityColor(priority);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        priority,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showMessageDetails(BuildContext context, SosMessage message) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getEmergencyColor(message.emergencyType).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _getEmergencyIcon(message.emergencyType),
                      color: _getEmergencyColor(message.emergencyType),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.emergencyType,
                          style: const TextStyle(
                            color: AppTheme.emergencyWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _getEmergencyPriority(message.emergencyType),
                          style: TextStyle(
                            color: _getPriorityColor(_getEmergencyPriority(message.emergencyType)),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Time', DateFormat('MMM dd, yyyy HH:mm').format(message.timestamp)),
              _buildDetailRow('Device ID', message.senderDeviceId),
              if (message.latitude != null && message.longitude != null)
                _buildDetailRow('Coordinates', 
                  '${message.latitude!.toStringAsFixed(6)}, ${message.longitude!.toStringAsFixed(6)}'),
              _buildDetailRow('Hops', '${message.hopCount}'),
              _buildDetailRow('Expires', DateFormat('MMM dd, yyyy HH:mm').format(
                message.timestamp.add(Duration(hours: message.ttlHours)))),
              if (message.textNote != null && message.textNote!.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Message:',
                  style: TextStyle(
                    color: AppTheme.emergencyAmber,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.lightGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    message.textNote!,
                    style: const TextStyle(
                      color: AppTheme.emergencyWhite,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppTheme.emergencyAmber,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.emergencyWhite,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  String? _calculateDistance(SosMessage message) {
    if (message.latitude == null || message.longitude == null) {
      return null;
    }
    // This would need current location to calculate actual distance
    return 'Distance unknown';
  }

  IconData _getEmergencyIcon(String type) {
    switch (type) {
      case 'Medical Emergency':
        return Icons.medical_services;
      case 'Fire':
        return Icons.local_fire_department;
      case 'Accident':
        return Icons.car_crash;
      case 'Natural Disaster':
        return Icons.warning;
      case 'Security Threat':
        return Icons.security;
      default:
        return Icons.emergency;
    }
  }

  Color _getEmergencyColor(String type) {
    switch (type) {
      case 'Medical Emergency':
        return AppTheme.emergencyRed;
      case 'Fire':
        return AppTheme.warningOrange;
      case 'Accident':
        return AppTheme.emergencyAmber;
      case 'Natural Disaster':
        return Colors.purple;
      case 'Security Threat':
        return AppTheme.darkCrimson;
      default:
        return AppTheme.emergencyRed;
    }
  }

  String _getEmergencyPriority(String type) {
    switch (type) {
      case 'Medical Emergency':
      case 'Fire':
        return 'CRITICAL';
      case 'Accident':
      case 'Security Threat':
        return 'HIGH';
      case 'Natural Disaster':
        return 'URGENT';
      default:
        return 'NORMAL';
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'CRITICAL':
        return AppTheme.emergencyRed;
      case 'HIGH':
        return AppTheme.warningOrange;
      case 'URGENT':
        return AppTheme.emergencyAmber;
      default:
        return AppTheme.infoBlue;
    }
  }
}