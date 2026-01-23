import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../state/sos_state.dart';
import '../../domain/models/sos_message.dart';

class ReceivedSosScreen extends ConsumerWidget {
  const ReceivedSosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sosState = ref.watch(sosStateProvider);
    final receivedMessages = sosState.receivedMessages
        .where((m) => !m.isExpired)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Received SOS Messages'),
        backgroundColor: AppTheme.emergencyRed,
      ),
      body: receivedMessages.isEmpty
          ? _buildEmptyState(context)
          : _buildMessageList(context, receivedMessages),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 80,
              color: AppTheme.emergencyWhite.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No Emergency Messages',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.emergencyWhite.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'When nearby devices send SOS messages,\nthey will appear here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.emergencyWhite.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList(BuildContext context, List<SosMessage> messages) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return _buildMessageCard(context, message);
      },
    );
  }

  Widget _buildMessageCard(BuildContext context, SosMessage message) {
    final timeAgo = _getTimeAgo(message.timestamp);
    final distance = _calculateDistance(message);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppTheme.darkGrey,
      child: InkWell(
        onTap: () => _showMessageDetails(context, message),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with emergency type and time
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.emergencyRed,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getEmergencyIcon(message.emergencyType),
                          size: 16,
                          color: AppTheme.emergencyWhite,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          message.emergencyType,
                          style: const TextStyle(
                            color: AppTheme.emergencyWhite,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeAgo,
                    style: TextStyle(
                      color: AppTheme.emergencyWhite.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Message content
              if (message.textNote != null && message.textNote!.isNotEmpty) ...[
                Text(
                  message.textNote!,
                  style: const TextStyle(
                    color: AppTheme.emergencyWhite,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              
              // Location and distance info
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppTheme.emergencyAmber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    distance ?? 'Location unknown',
                    style: TextStyle(
                      color: AppTheme.emergencyAmber,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  if (message.hopCount > 0) ...[
                    Icon(
                      Icons.share,
                      size: 16,
                      color: AppTheme.emergencyWhite.withOpacity(0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${message.hopCount} hop${message.hopCount != 1 ? 's' : ''}',
                      style: TextStyle(
                        color: AppTheme.emergencyWhite.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessageDetails(BuildContext context, SosMessage message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkGrey,
        title: Row(
          children: [
            Icon(
              _getEmergencyIcon(message.emergencyType),
              color: AppTheme.emergencyRed,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message.emergencyType,
                style: const TextStyle(color: AppTheme.emergencyWhite),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Time', DateFormat('MMM dd, yyyy HH:mm').format(message.timestamp)),
            const SizedBox(height: 8),
            _buildDetailRow('Device ID', message.senderDeviceId),
            const SizedBox(height: 8),
            if (message.latitude != null && message.longitude != null) ...[
              _buildDetailRow('Coordinates', 
                '${message.latitude!.toStringAsFixed(6)}, ${message.longitude!.toStringAsFixed(6)}'),
              const SizedBox(height: 8),
            ],
            _buildDetailRow('Hops', '${message.hopCount}'),
            const SizedBox(height: 8),
            _buildDetailRow('Expires', DateFormat('MMM dd, yyyy HH:mm').format(
              message.timestamp.add(Duration(hours: message.ttlHours)))),
            if (message.textNote != null && message.textNote!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Message:',
                style: TextStyle(
                  color: AppTheme.emergencyAmber,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message.textNote!,
                style: const TextStyle(color: AppTheme.emergencyWhite),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: AppTheme.emergencyWhite),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: TextStyle(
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
    // For now, return a placeholder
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
}