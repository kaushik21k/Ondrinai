import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/location_service.dart';
import '../state/sos_state.dart';

class SendSosScreen extends ConsumerStatefulWidget {
  const SendSosScreen({super.key});

  @override
  ConsumerState<SendSosScreen> createState() => _SendSosScreenState();
}

class _SendSosScreenState extends ConsumerState<SendSosScreen> {
  String _selectedEmergencyType = AppConstants.emergencyTypes.first;
  final TextEditingController _noteController = TextEditingController();
  bool _isLocationLoading = false;
  String? _locationText;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLocationLoading = true;
    });

    try {
      final position = await LocationService.getCurrentLocation();
      if (position != null) {
        setState(() {
          _locationText = 'Location: ${position.latitude.toStringAsFixed(6)}, '
              '${position.longitude.toStringAsFixed(6)}';
        });
      } else {
        setState(() {
          _locationText = 'Location: Unable to determine';
        });
      }
    } catch (e) {
      setState(() {
        _locationText = 'Location: Error getting location';
      });
    } finally {
      setState(() {
        _isLocationLoading = false;
      });
    }
  }

  Future<void> _sendSos() async {
    // Haptic feedback
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(duration: 500);
    }

    try {
      await ref.read(sosStateProvider.notifier).sendSosMessage(
        emergencyType: _selectedEmergencyType,
        textNote: _noteController.text.trim().isEmpty 
            ? null 
            : _noteController.text.trim(),
      );

      if (mounted) {
        // Show success dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.darkGrey,
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 32),
                SizedBox(width: 12),
                Text('SOS Sent', style: TextStyle(color: AppTheme.emergencyWhite)),
              ],
            ),
            content: const Text(
              'Your emergency message has been broadcast to nearby devices.',
              style: TextStyle(color: AppTheme.emergencyWhite),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Return to home
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send SOS: $e'),
            backgroundColor: AppTheme.emergencyRed,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sosState = ref.watch(sosStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Emergency SOS'),
        backgroundColor: AppTheme.emergencyRed,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Emergency Type Selection
              _buildEmergencyTypeSelector(),
              
              const SizedBox(height: 24),
              
              // Location Status
              _buildLocationStatus(),
              
              const SizedBox(height: 24),
              
              // Optional Note
              _buildNoteInput(),
              
              const Spacer(),
              
              // Send Button
              _buildSendButton(sosState.isLoading),
              
              const SizedBox(height: 16),
              
              // Cancel Button
              _buildCancelButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Emergency Type',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.darkGrey,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.emergencyRed),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedEmergencyType,
              isExpanded: true,
              dropdownColor: AppTheme.darkGrey,
              style: const TextStyle(color: AppTheme.emergencyWhite),
              items: AppConstants.emergencyTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Row(
                    children: [
                      Icon(
                        _getEmergencyIcon(type),
                        color: AppTheme.emergencyRed,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(type),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedEmergencyType = value;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkGrey,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.emergencyAmber.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isLocationLoading ? Icons.location_searching : Icons.location_on,
            color: AppTheme.emergencyAmber,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GPS Location',
                  style: TextStyle(
                    color: AppTheme.emergencyAmber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isLocationLoading 
                      ? 'Getting location...'
                      : _locationText ?? 'Location unavailable',
                  style: const TextStyle(
                    color: AppTheme.emergencyWhite,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (!_isLocationLoading)
            IconButton(
              icon: const Icon(Icons.refresh, color: AppTheme.emergencyAmber),
              onPressed: _getCurrentLocation,
            ),
        ],
      ),
    );
  }

  Widget _buildNoteInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Information (Optional)',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noteController,
          maxLines: 3,
          maxLength: 200,
          decoration: const InputDecoration(
            hintText: 'Brief description of the emergency...',
            counterStyle: TextStyle(color: AppTheme.emergencyWhite),
          ),
          style: const TextStyle(color: AppTheme.emergencyWhite),
        ),
      ],
    );
  }

  Widget _buildSendButton(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: isLoading ? null : _sendSos,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.emergencyRed,
          disabledBackgroundColor: AppTheme.emergencyRed.withOpacity(0.5),
        ),
        child: isLoading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppTheme.emergencyWhite,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('Sending SOS...'),
                ],
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emergency, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'SEND EMERGENCY SOS',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppTheme.emergencyWhite),
        ),
        child: const Text(
          'Cancel',
          style: TextStyle(
            color: AppTheme.emergencyWhite,
            fontSize: 16,
          ),
        ),
      ),
    );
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