import 'package:flutter/material.dart';

import '../services/api_service.dart';

class ViewStudentsScreen extends StatefulWidget {
  final String token;

  const ViewStudentsScreen({
    super.key,
    required this.token,
  });

  @override
  State<ViewStudentsScreen> createState() =>
      _ViewStudentsScreenState();
}

class _ViewStudentsScreenState
    extends State<ViewStudentsScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _students = [];

  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ApiService.getStudents(
      token: widget.token,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      final List<dynamic> data =
          result['students'] ?? [];

      setState(() {
        _students = data
            .map(
              (student) =>
                  Map<String, dynamic>.from(
                student,
              ),
            )
            .toList();

        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage =
            result['message'] ??
            'Unable to load students';

        _isLoading = false;
      });
    }
  }

  Future<void> _changeStudentStatus(
    Map<String, dynamic> student,
  ) async {
    final String userId =
        student['userId']?.toString() ?? '';

    final bool currentlyActive =
        student['isActive'] == true;

    final bool newStatus = !currentlyActive;

    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            newStatus
                ? 'Activate Student'
                : 'Deactivate Student',
          ),
          content: Text(
            newStatus
                ? 'Activate the account for ${student['fullName']}?'
                : 'Deactivate the account for ${student['fullName']}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: Text(
                newStatus
                    ? 'Activate'
                    : 'Deactivate',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final result =
        await ApiService.updateStudentStatus(
      token: widget.token,
      userId: userId,
      isActive: newStatus,
    );

    if (!mounted) return;

    _showMessage(
      result['message'] ??
          (result['success'] == true
              ? 'Student status updated'
              : 'Unable to update student'),
    );

    if (result['success'] == true) {
      await _loadStudents();
    }
  }

  Future<void> _resetPassword(
    Map<String, dynamic> student,
  ) async {
    final String userId =
        student['userId']?.toString() ?? '';

    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Reset Password',
          ),
          content: Text(
            'Generate a new temporary password for ${student['fullName']}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Reset Password',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final result =
        await ApiService.resetStudentPassword(
      token: widget.token,
      userId: userId,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      _showMessage(
        result['message'] ??
            'Password reset successfully. A new temporary password has been sent to the student\'s college email.',
      );
    } else {
      _showMessage(
        result['message'] ??
            'Unable to reset password.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'View Students',
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadStudents,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 100),

          const Icon(
            Icons.error_outline,
            size: 60,
          ),

          const SizedBox(height: 16),

          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 20),

          Center(
            child: ElevatedButton(
              onPressed: _loadStudents,
              child: const Text('Try Again'),
            ),
          ),
        ],
      );
    }

    final filteredStudents = _students.where((student) {
      final query = _searchQuery.toLowerCase();

      return (student['fullName'] ?? '')
              .toString()
              .toLowerCase()
              .contains(query) ||
          (student['rollNumber'] ?? '')
              .toString()
              .toLowerCase()
              .contains(query) ||
          (student['userId'] ?? '')
              .toString()
              .toLowerCase()
              .contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search by name, roll number or ID',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),

        Expanded(
          child: filteredStudents.isEmpty
              ? ListView(
                  physics:
                      const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 100),

                    const Icon(
                      Icons.people_outline,
                      size: 70,
                    ),

                    const SizedBox(height: 18),

                    Text(
                      _students.isEmpty
                          ? 'No students found.'
                          : 'No students match your search.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  physics:
                      const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = filteredStudents[index];

                    return _studentCard(student);
                  },
                ),
        ),
      ],
    );
  }

  Widget _studentCard(
    Map<String, dynamic> student,
  ) {
    final String fullName =
        student['fullName']?.toString() ??
        'Unknown Student';

    final String userId =
        student['userId']?.toString() ?? '-';

    final String rollNumber =
        student['rollNumber']?.toString() ?? '-';

    final String email =
        student['email']?.toString() ?? '-';

    final String room =
        student['hostelRoomNumber']
                ?.toString() ??
            '-';

    final String department =
        student['department']?.toString() ??
        '-';

    final bool isActive =
        student['isActive'] == true;

    return Card(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(
                    fullName.isNotEmpty
                        ? fullName[0]
                            .toUpperCase()
                        : 'S',
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      // The generated login ID is normally just the
                      // roll number, which made this line print the same
                      // number twice. Only show the ID when it actually
                      // differs from the roll number.
                      Text(
                        userId == rollNumber
                            ? 'Roll $rollNumber'
                            : 'Roll $rollNumber  •  ID $userId',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),

                Chip(
                  label: Text(
                    isActive
                        ? 'Active'
                        : 'Inactive',
                  ),
                ),
              ],
            ),

            const Divider(height: 28),

            _detailRow(
              Icons.email_outlined,
              email,
            ),

            const SizedBox(height: 8),

            _detailRow(
              Icons.meeting_room_outlined,
              'Room: $room',
            ),

            const SizedBox(height: 8),

            _detailRow(
              Icons.school_outlined,
              'Department: $department',
            ),

            const SizedBox(height: 18),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    _resetPassword(student);
                  },
                  icon: const Icon(
                    Icons.lock_reset,
                  ),
                  label: const Text(
                    'Reset Password',
                  ),
                ),

                FilledButton.icon(
                  onPressed: () {
                    _changeStudentStatus(
                      student,
                    );
                  },
                  icon: Icon(
                    isActive
                        ? Icons.block
                        : Icons.check_circle_outline,
                  ),
                  label: Text(
                    isActive
                        ? 'Deactivate'
                        : 'Activate',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String value,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 19,
          color: Colors.grey,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(value),
        ),
      ],
    );
  }
}