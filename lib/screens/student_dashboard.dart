import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../services/wallet_service.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';
import '../widgets/branding.dart';
import '../widgets/meal_wallet_card.dart';

import 'student_menu_screen.dart';
import 'login_screen.dart';
import 'redeem_meal_screen.dart';
import 'meal_history_screen.dart';
import 'student_profile_screen.dart';
import 'book_meals_screen.dart';
import 'my_tokens_screen.dart';

class StudentDashboard extends StatefulWidget {
  final String token;

  const StudentDashboard({
    super.key,
    required this.token,
  });

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  Map<String, dynamic>? wallet;
  bool isLoading = true;
  String studentName = "";

  /// The greeting reads DateTime.now() inside build, so it only changes
  /// when something else rebuilds the screen. Leave the app open from
  /// breakfast to lunch and it still says breakfast. A cheap ticker keeps
  /// it honest.
  Timer? _greetingTimer;

  @override
  void initState() {
    super.initState();
    loadStudentName();
    loadWallet();

    _greetingTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _greetingTimer?.cancel();
    super.dispose();
  }

  Future<void> loadStudentName() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      studentName = prefs.getString("fullName") ?? "";
    });
  }

  Future<void> loadWallet() async {
    try {
      final data = await WalletService.getWallet(widget.token);

      if (!mounted) return;

      setState(() {
        wallet = data;
        isLoading = false;
      });
    } catch (e) {
      if (!context.mounted) return;

      setState(() {
        isLoading = false;
      });

      ErrorHandler.showError(context, e);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text(
            "Are you sure you want to logout?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Cancel"),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Widget _dashboardCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding:
              const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [

              CircleAvatar(
                radius: 32,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(
                  icon,
                  color: color,
                  size: 34,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Student Dashboard"),
        centerTitle: true,
        actions: [

          IconButton(
            icon: const Icon(
              Icons.logout,
            ),
            onPressed: () async {
              await _logout(context);
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadWallet,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const CollegeHeader(subtitle: "Hostel Mess"),

            const SizedBox(height: 18),

            Text(
              "👋 Welcome Back",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              studentName,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Ready to enjoy your ${DateTime.now().hour < 12 ? "breakfast" : DateTime.now().hour < 16 ? "lunch" : DateTime.now().hour < 20 ? "dinner" : "meal"}?",
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 24),

            MealWalletCard(wallet: wallet),

            const SizedBox(height: 20),

            GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                                children: [

                  _dashboardCard(
                    context: context,
                    icon: Icons.qr_code_scanner,
                    title: "Redeem Meal",
                    color: Colors.green,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RedeemMealScreen(
                            token: widget.token,
                          ),
                        ),
                      );

                      if (!mounted) return;

                      loadWallet();
                    },
                  ),

                  _dashboardCard(
                    context: context,
                    icon: Icons.restaurant_menu,
                    title: "Menu",
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              StudentMenuScreen(
                            token: widget.token,
                          ),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    context: context,
                    icon: Icons.person,
                    title: "Profile",
                    color: Colors.purple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudentProfileScreen(),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    context: context,
                    icon: Icons.history,
                    title: "Meal History",
                    color: Colors.teal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MealHistoryScreen(
                            token: widget.token,
                          ),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    context: context,
                    icon: Icons.event_available,
                    title: "Book Meals",
                    color: Colors.blue,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookMealsScreen(token: widget.token),
                        ),
                      );
                      if (!mounted) return;
                      loadWallet();
                    },
                  ),

                  _dashboardCard(
                    context: context,
                    icon: Icons.confirmation_number_outlined,
                    title: "My Tokens",
                    color: Colors.deepPurple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MyTokensScreen(token: widget.token),
                        ),
                      );
                    },
                  ),
                ],
              ),

            const SizedBox(height: 28),

            const Center(child: AppCredit()),

            const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
  }
}