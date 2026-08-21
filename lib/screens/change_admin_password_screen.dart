import 'package:flutter/material.dart';

import '../services/api_service.dart';

/// Change password for the logged-in admin.
///
/// The file this replaces was empty (0 bytes), which is why the dashboard
/// showed "coming soon" instead of opening anything.
class ChangeAdminPasswordScreen extends StatefulWidget {
  final String token;

  const ChangeAdminPasswordScreen({
    super.key,
    required this.token,
  });

  @override
  State<ChangeAdminPasswordScreen> createState() =>
      _ChangeAdminPasswordScreenState();
}

class _ChangeAdminPasswordScreenState extends State<ChangeAdminPasswordScreen> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool showCurrent = false;
  bool showNew = false;
  bool isSaving = false;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _submit() async {
    final current = currentController.text;
    final next = newController.text;
    final confirm = confirmController.text;

    if (current.isEmpty || next.isEmpty) {
      _toast("Fill in both password fields.", error: true);
      return;
    }

    if (next.length < 6) {
      _toast("New password must be at least 6 characters.", error: true);
      return;
    }

    if (next != confirm) {
      _toast("New passwords do not match.", error: true);
      return;
    }

    if (next == current) {
      _toast("New password must be different from the current one.",
          error: true);
      return;
    }

    setState(() => isSaving = true);

    try {
      final result = await ApiService.changePassword(
        token: widget.token,
        currentPassword: current,
        newPassword: next,
      );

      if (!mounted) return;

      setState(() => isSaving = false);

      if (result["success"] == true) {
        _toast("Password changed successfully.");
        Navigator.pop(context);
      } else {
        _toast(
          result["message"]?.toString() ?? "Could not change password.",
          error: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);
      _toast(e.toString().replaceFirst("Exception: ", ""), error: true);
    }
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    VoidCallback? onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: onToggle == null
              ? null
              : IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: onToggle,
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAF4),
        elevation: 0,
        title: const Text(
          "Change Password",
          style: TextStyle(
            color: Color(0xFF1F211D),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Choose something you haven't used elsewhere. You'll stay signed in on this device.",
            style: TextStyle(color: Colors.grey, height: 1.4),
          ),

          const SizedBox(height: 24),

          _field(
            controller: currentController,
            label: "Current password",
            obscure: !showCurrent,
            onToggle: () => setState(() => showCurrent = !showCurrent),
          ),

          _field(
            controller: newController,
            label: "New password",
            obscure: !showNew,
            onToggle: () => setState(() => showNew = !showNew),
          ),

          _field(
            controller: confirmController,
            label: "Confirm new password",
            obscure: !showNew,
          ),

          const SizedBox(height: 8),

          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: isSaving ? null : _submit,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check),
              label: Text(isSaving ? "Saving..." : "Update Password"),
            ),
          ),
        ],
      ),
    );
  }
}