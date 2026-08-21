import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';
import '../theme.dart';
import 'admin_dashboard.dart';
import 'student_dashboard.dart';
import 'change_password_screen.dart';
import 'signup_screen.dart';

/// Login.
///
/// The backdrop is a steel thali seen from above — concentric rings and
/// katori circles, drawn as vector so it stays sharp and weighs nothing.
/// It sits at low contrast behind the form: recognisable if you look,
/// invisible if you're just signing in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final userIdController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscure = true;
  bool isLoading = false;

  late final AnimationController _intro;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    userIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final userId = userIdController.text.trim();
    final password = passwordController.text;

    if (userId.isEmpty || password.isEmpty) {
      ErrorHandler.showError(context, "Enter your ID and password to continue.");
      return;
    }

    setState(() => isLoading = true);

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final result = await ApiService.login(
        userId: userId,
        password: password,
      );

      if (!mounted) return;

      if (result["success"] != true) {
        setState(() => isLoading = false);
        ErrorHandler.showError(context, result["message"]?.toString() ?? "Those details didn't match.");
        return;
      }

      final token = result["token"]?.toString() ?? "";
      final user = Map<String, dynamic>.from(result["user"] ?? {});

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString("token", token);
      await prefs.setString("fullName", user["fullName"] ?? "");
      await prefs.setString("userId", user["userId"] ?? "");
      await prefs.setString("rollNumber", user["rollNumber"] ?? "");
      await prefs.setString("department", user["department"] ?? "");
      await prefs.setString("hostelRoomNumber", user["hostelRoomNumber"] ?? "");
      await prefs.setString("email", user["email"] ?? "");
      await prefs.setString("role", user["role"] ?? "");

      // Token is stored in SharedPreferences above

      if (!mounted) return;

      setState(() => isLoading = false);

      final mustChange = user["mustChangePassword"] == true;
      final isAdmin = (user["role"] ?? "") == "ADMIN";

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => mustChange
              ? ChangePasswordScreen(
                  token: token,
                  user: user,
                  currentPassword: password,
                )
              : isAdmin
                  ? AdminDashboard(token: token)
                  : StudentDashboard(token: token),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
      ErrorHandler.showError(context, e);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _fade(int order, Widget child) {
    final start = (order * 0.12).clamp(0.0, 0.7);

    final animation = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, (start + 0.5).clamp(0.0, 1.0),
          curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => Opacity(
        opacity: animation.value,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - animation.value)),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Thali backdrop, anchored top-right and bleeding off screen.
          Positioned(
            top: -110,
            right: -130,
            child: SizedBox(
              width: 420,
              height: 420,
              child: CustomPaint(painter: _ThaliPainter()),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _fade(
                        0,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppTheme.steel,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.local_dining,
                                color: Colors.white,
                                size: 27,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Text(
                              "MessMate",
                              style: AppTheme.displayLarge.copyWith(
                                fontSize: 40,
                                letterSpacing: -1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Your meal tokens, without the paper.",
                              style: AppTheme.bodyMuted.copyWith(fontSize: 15),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      _fade(
                        1,
                        TextField(
                          controller: userIdController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: "Roll number or Admin ID",
                            prefixIcon: Icon(Icons.badge_outlined, size: 21),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      _fade(
                        2,
                        TextField(
                          controller: passwordController,
                          obscureText: obscure,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _login(),
                          decoration: InputDecoration(
                            labelText: "Password",
                            prefixIcon:
                                const Icon(Icons.lock_outline, size: 21),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 21,
                              ),
                              onPressed: () =>
                                  setState(() => obscure = !obscure),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      _fade(
                        3,
                        FilledButton(
                          onPressed: isLoading ? null : _login,
                          child: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text("Sign in"),
                        ),
                      ),

                      const SizedBox(height: 28),

                      _fade(
                        4,
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Text("FIRST TIME?", style: AppTheme.label),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      _fade(
                        5,
                        Column(
                          children: [
                            Text(
                              "Use the temporary password the mess admin emailed you. "
                              "You'll set your own on the way in.",
                              textAlign: TextAlign.center,
                              style: AppTheme.bodyMuted.copyWith(fontSize: 13.5),
                            ),
                            const SizedBox(height: 20),
                            OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SignupScreen()),
                              ),
                              icon: const Icon(Icons.person_add_outlined),
                              label: const Text("Create New Account"),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.saffron,
                                side: BorderSide(color: AppTheme.saffron),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A steel thali from above: outer rim, inner well, and three katori
/// circles set around the edge. Drawn at low contrast — it should read as
/// texture, not illustration.
class _ThaliPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppTheme.steel.withValues(alpha: 0.07)
      ..strokeWidth = 1.6;

    // Plate rings.
    canvas.drawCircle(centre, radius * 0.98, ring);
    canvas.drawCircle(centre, radius * 0.86, ring);
    canvas.drawCircle(centre, radius * 0.52, ring);

    // Katori bowls, evenly spaced around the rim.
    final bowl = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppTheme.saffron.withValues(alpha: 0.16)
      ..strokeWidth = 1.6;

    for (int i = 0; i < 3; i++) {
      final angle = (math.pi * 2 / 3) * i + math.pi * 0.62;

      final position = Offset(
        centre.dx + math.cos(angle) * radius * 0.69,
        centre.dy + math.sin(angle) * radius * 0.69,
      );

      canvas.drawCircle(position, radius * 0.15, bowl);
      canvas.drawCircle(position, radius * 0.11, bowl);
    }

    // One filled bowl, so the saffron reads as intentional.
    final filled = Offset(
      centre.dx + math.cos(math.pi * 0.62) * radius * 0.69,
      centre.dy + math.sin(math.pi * 0.62) * radius * 0.69,
    );

    canvas.drawCircle(
      filled,
      radius * 0.11,
      Paint()..color = AppTheme.saffron.withValues(alpha: 0.07),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}