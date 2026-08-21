import 'package:flutter/material.dart';

import '../services/api_service.dart';

class CreateStudentScreen extends StatefulWidget {
  final String token;

  const CreateStudentScreen({
    super.key,
    required this.token,
  });

  @override
  State<CreateStudentScreen> createState() =>
      _CreateStudentScreenState();
}

class _CreateStudentScreenState
    extends State<CreateStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _rollNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roomController = TextEditingController();
  final _departmentController = TextEditingController();

  bool _isCreating = false;

  Future<void> _createStudent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final result = await ApiService.createStudent(
      token: widget.token,
      fullName: _fullNameController.text.trim(),
      rollNumber: _rollNumberController.text.trim(),
      phone: _phoneController.text.trim(),
      hostelRoomNumber: _roomController.text.trim(),
      department: _departmentController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      _isCreating = false;
    });

    if (result['success'] == true) {
      _clearForm();

      _showMessage(
        'Student account created successfully.\n'
        'Login credentials have been sent to the student\'s college email.',
      );
    } else {
      _showMessage(
        result['message'] ??
            'Unable to create student.',
      );
    }
  }

  void _clearForm() {
    _fullNameController.clear();
    _rollNumberController.clear();
    _phoneController.clear();
    _roomController.clear();
    _departmentController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _rollNumberController.dispose();
    _phoneController.dispose();
    _roomController.dispose();
    _departmentController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Student',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Student Details',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Create a new student account. A college email and temporary password will be generated automatically.',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 28),

                _buildField(
                  controller: _fullNameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  requiredField: true,
                ),

                const SizedBox(height: 16),

                _buildField(
                  controller: _rollNumberController,
                  label: 'Roll Number',
                  icon: Icons.badge_outlined,
                  requiredField: true,
                ),

                const SizedBox(height: 16),

                _buildField(
                  controller: _phoneController,
                  label: 'Phone',
                  icon: Icons.phone_outlined,
                  keyboardType:
                      TextInputType.phone,
                ),

                const SizedBox(height: 16),

                _buildField(
                  controller: _roomController,
                  label: 'Hostel Room Number',
                  icon: Icons.meeting_room_outlined,
                ),

                const SizedBox(height: 16),

                _buildField(
                  controller:
                      _departmentController,
                  label: 'Department',
                  icon: Icons.school_outlined,
                ),

                const SizedBox(height: 30),

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isCreating
                        ? null
                        : _createStudent,
                    icon: _isCreating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.person_add_alt_1,
                          ),
                    label: Text(
                      _isCreating
                          ? 'Creating...'
                          : 'Create Student',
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? hint,
    bool requiredField = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText:
            requiredField ? '$label *' : label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: requiredField
          ? (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return '$label is required';
              }

              return null;
            }
          : null,
    );
  }
}