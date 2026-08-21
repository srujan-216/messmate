import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../constants/api_constants.dart';
import '../services/error_handler.dart';
import '../theme.dart';

class ManageRegistrationsScreen extends StatefulWidget {
  final String token;

  const ManageRegistrationsScreen({super.key, required this.token});

  @override
  State<ManageRegistrationsScreen> createState() => _ManageRegistrationsScreenState();
}

class _ManageRegistrationsScreenState extends State<ManageRegistrationsScreen> {
  List<dynamic> pendingRegistrations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingRegistrations();
  }

  Future<void> _loadPendingRegistrations() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/registration/pending'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        setState(() {
          pendingRegistrations = data['registrations'] ?? [];
          isLoading = false;
        });
      } else {
        ErrorHandler.showError(context, data['message'] ?? 'Failed to load registrations');
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ErrorHandler.showError(context, e);
    }
  }

  Future<void> _approveRegistration(String registrationId, String email) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Registration'),
        content: Text('Approve registration for $email?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Approve'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmed) return;

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/registration/$registrationId/approve'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        ErrorHandler.showSuccess(context, 'Registration approved! Account created.');
        _loadPendingRegistrations();
      } else {
        ErrorHandler.showError(context, data['message'] ?? 'Approval failed');
      }
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showError(context, e);
    }
  }

  Future<void> _rejectRegistration(String registrationId, String email) async {
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Registration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reject registration for $email?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason (optional)',
                hintText: 'e.g., Invalid email format',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmed) {
      reasonController.dispose();
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/registration/$registrationId/reject'),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'reason': reasonController.text}),
      ).timeout(const Duration(seconds: 30));

      reasonController.dispose();

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        ErrorHandler.showSuccess(context, 'Registration rejected.');
        _loadPendingRegistrations();
      } else {
        ErrorHandler.showError(context, data['message'] ?? 'Rejection failed');
      }
    } catch (e) {
      reasonController.dispose();
      if (!mounted) return;
      ErrorHandler.showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Registrations'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : pendingRegistrations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 64,
                        color: Colors.green.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Pending Registrations',
                        style: AppTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'All registration requests have been processed',
                        style: AppTheme.bodyMuted,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPendingRegistrations,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pendingRegistrations.length,
                    itemBuilder: (context, index) {
                      final reg = pendingRegistrations[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          reg['fullName'] ?? 'Unknown',
                                          style: AppTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          reg['email'] ?? 'No email',
                                          style: AppTheme.bodySmall.copyWith(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'PENDING',
                                      style: AppTheme.label.copyWith(
                                        color: Colors.orange.shade800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),
                              Divider(),
                              const SizedBox(height: 12),

                              // Details
                              _buildDetailRow('Roll Number', reg['rollNumber'] ?? '-'),
                              _buildDetailRow('Department', reg['department'] ?? '-'),
                              _buildDetailRow('Room Number', reg['hostelRoomNumber'] ?? '-'),
                              _buildDetailRow(
                                'Applied On',
                                _formatDate(reg['createdAt']),
                              ),

                              const SizedBox(height: 16),

                              // Action Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _rejectRegistration(
                                        reg['_id'],
                                        reg['email'] ?? 'User',
                                      ),
                                      icon: const Icon(Icons.close),
                                      label: const Text('Reject'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side: const BorderSide(color: Colors.red),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () => _approveRegistration(
                                        reg['_id'],
                                        reg['email'] ?? 'User',
                                      ),
                                      icon: const Icon(Icons.check),
                                      label: const Text('Approve'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                    ),
                                  ),
                                ],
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.bodySmall.copyWith(color: Colors.grey.shade600)),
          Text(value, style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Unknown';
    try {
      final dt = DateTime.parse(date.toString());
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return 'Unknown';
    }
  }
}
