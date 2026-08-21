import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'student_dashboard.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String token;
  final Map<String, dynamic> user;
  final String currentPassword;

  const ChangePasswordScreen({
    super.key,
    required this.token,
    required this.user,
    required this.currentPassword,
  });

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _newPasswordController =
      TextEditingController();

  final _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newPassword =
        _newPasswordController.text;

    final confirmPassword =
        _confirmPasswordController.text;

    if (newPassword != confirmPassword) {
      _showMessage(
        'New passwords do not match.',
      );
      return;
    }

    if (newPassword == widget.currentPassword) {
      _showMessage(
        'New password must be different from the temporary password.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result =
        await ApiService.changePassword(
      token: widget.token,
      currentPassword:
          widget.currentPassword,
      newPassword: newPassword,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      _showMessage(
        'Password changed successfully.',
      );

      final updatedUser =
          Map<String, dynamic>.from(
        widget.user,
      );

      updatedUser['mustChangePassword'] =
          false;

      Navigator.of(context)
          .pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) =>
              StudentDashboard(
            token: widget.token,
          ),
        ),
        (route) => false,
      );
    } else {
      _showMessage(
        result['message'] ??
            'Unable to change password.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'Change Password',
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.lock_reset,
                    size: 72,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Create a New Password',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'For security, you must change your temporary password before continuing to MessMate.',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 36),

                  TextFormField(
                    controller:
                        _newPasswordController,
                    obscureText:
                        _obscureNewPassword,
                    decoration:
                        InputDecoration(
                      labelText:
                          'New Password',
                      prefixIcon:
                          const Icon(
                        Icons.lock_outline,
                      ),
                      border:
                          const OutlineInputBorder(),
                      suffixIcon:
                          IconButton(
                        onPressed: () {
                          setState(() {
                            _obscureNewPassword =
                                !_obscureNewPassword;
                          });
                        },
                        icon: Icon(
                          _obscureNewPassword
                              ? Icons
                                  .visibility_outlined
                              : Icons
                                  .visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return 'New password is required';
                      }

                      if (value.length < 8) {
                        return 'Password must be at least 8 characters';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    controller:
                        _confirmPasswordController,
                    obscureText:
                        _obscureConfirmPassword,
                    onFieldSubmitted: (_) {
                      if (!_isLoading) {
                        _changePassword();
                      }
                    },
                    decoration:
                        InputDecoration(
                      labelText:
                          'Confirm New Password',
                      prefixIcon:
                          const Icon(
                        Icons.lock_outline,
                      ),
                      border:
                          const OutlineInputBorder(),
                      suffixIcon:
                          IconButton(
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword =
                                !_obscureConfirmPassword;
                          });
                        },
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons
                                  .visibility_outlined
                              : Icons
                                  .visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return 'Please confirm your new password';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : _changePassword,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.check,
                            ),
                      label: Text(
                        _isLoading
                            ? 'Changing Password...'
                            : 'Change Password',
                      ),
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
}