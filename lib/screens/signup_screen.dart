import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../constants/api_constants.dart';
import '../services/error_handler.dart';
import '../theme.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final emailController = TextEditingController();
  final fullNameController = TextEditingController();
  final rollNumberController = TextEditingController();
  final departmentController = TextEditingController();
  final roomNumberController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirm = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    fullNameController.dispose();
    rollNumberController.dispose();
    departmentController.dispose();
    roomNumberController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    final email = emailController.text.trim();
    final fullName = fullNameController.text.trim();
    final rollNumber = rollNumberController.text.trim();
    final department = departmentController.text.trim();
    final roomNumber = roomNumberController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (email.isEmpty || fullName.isEmpty || rollNumber.isEmpty ||
        department.isEmpty || roomNumber.isEmpty || password.isEmpty) {
      ErrorHandler.showError(context, 'All fields are required');
      return;
    }

    if (password != confirmPassword) {
      ErrorHandler.showError(context, 'Passwords do not match');
      return;
    }

    if (password.length < 6) {
      ErrorHandler.showError(context, 'Password must be at least 6 characters');
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/registration/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'fullName': fullName,
          'rollNumber': rollNumber,
          'department': department,
          'hostelRoomNumber': roomNumber,
          'password': password,
          'confirmPassword': confirmPassword,
        }),
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        ErrorHandler.showSuccess(context,
          'Registration submitted!\n\nWait for admin approval.\nYou will receive an email confirmation.');

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          }
        });
      } else {
        ErrorHandler.showError(context, data['message'] ?? 'Registration failed');
      }

      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ErrorHandler.showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sign Up for MessMate',
              style: AppTheme.displayLarge.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 8),
            Text(
              'Register to book meals and manage your tokens',
              style: AppTheme.bodyMuted,
            ),
            const SizedBox(height: 32),

            // Full Name
            TextField(
              controller: fullNameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Email
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Roll Number
            TextField(
              controller: rollNumberController,
              decoration: const InputDecoration(
                labelText: 'Roll Number',
                prefixIcon: Icon(Icons.badge_outlined),
                hintText: 'e.g., BT19CSE001',
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Department
            TextField(
              controller: departmentController,
              decoration: const InputDecoration(
                labelText: 'Department',
                prefixIcon: Icon(Icons.school_outlined),
                hintText: 'e.g., CSE, ECE, EEE',
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Room Number
            TextField(
              controller: roomNumberController,
              decoration: const InputDecoration(
                labelText: 'Hostel Room Number',
                prefixIcon: Icon(Icons.meeting_room_outlined),
                hintText: 'e.g., A-101',
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Password
            TextField(
              controller: passwordController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => obscurePassword = !obscurePassword),
                ),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Confirm Password
            TextField(
              controller: confirmPasswordController,
              obscureText: obscureConfirm,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                ),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _signup(),
            ),
            const SizedBox(height: 28),

            // Sign Up Button
            FilledButton(
              onPressed: isLoading ? null : _signup,
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text('Create Account'),
            ),
            const SizedBox(height: 16),

            // Already have account
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Already have an account? ', style: AppTheme.bodyMuted),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Sign In'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Info box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.saffron.withValues(alpha: 0.1),
                border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📋 Registration Process',
                    style: AppTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '1. Submit your registration\n'
                    '2. Admin reviews your details\n'
                    '3. Get approval notification\n'
                    '4. Login with your credentials',
                    style: AppTheme.body,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
