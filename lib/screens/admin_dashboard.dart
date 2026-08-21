import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../services/meal_service.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';

import 'reports_screen.dart';
import 'manage_menu_screen.dart';
import 'create_student_screen.dart';
import 'view_students_screen.dart';
import 'login_screen.dart';
import 'generate_meal_qr_screen.dart';
import 'admin_tokens_screen.dart';
import 'daily_bookings_screen.dart';
import 'change_admin_password_screen.dart';
import 'manage_registrations_screen.dart';

import '../widgets/branding.dart';

class AdminDashboard extends StatefulWidget {
  final String token;

  const AdminDashboard({
    super.key,
    required this.token,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  Map<String, dynamic>? overview;
  bool isLoadingOverview = false;

  String adminName = "";
  String adminId = "";
  String adminEmail = "";

  static const List<String> _titles = ['Dashboard', 'Profile'];

  @override
  void initState() {
    super.initState();
    loadOverview();
    _loadAdmin();
  }

  Future<void> _loadAdmin() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      adminName = prefs.getString("fullName") ?? "Admin";
      adminId = prefs.getString("userId") ?? "-";
      adminEmail = prefs.getString("email") ?? "-";
    });
  }

  // =========================================================
  // NAVIGATION HELPERS
  // =========================================================

  void _open(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> loadOverview() async {
    try {
      setState(() => isLoadingOverview = true);

      final data = await MealService.getAdminOverview(token: widget.token);

      if (!mounted) return;

      setState(() {
        overview = data;
        isLoadingOverview = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingOverview = false);
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    // Back from the Profile tab returns to Home instead of closing the app.
    // The tabs are an IndexedStack, not routes, so without this Android's
    // back button pops the dashboard itself and exits.
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAF4),

        appBar: AppBar(
          backgroundColor: const Color(0xFFF8FAF4),
          elevation: 0,
          title: Text(
            _titles[_selectedIndex],
            style: const TextStyle(
              color: Color(0xFF1F211D),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        body: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHome(),
            _buildProfileSection(),
          ],
        ),

        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HOME
  // =========================================================

  Widget _buildHome() {
    return RefreshIndicator(
      onRefresh: loadOverview,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CollegeHeader(subtitle: "Hostel Mess"),

            const SizedBox(height: 20),

            Text(
              adminName.isEmpty ? 'Welcome, Admin' : 'Welcome, $adminName',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F211D),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manage students, meal tokens, bookings and menus.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),

            const SizedBox(height: 26),

            _buildOverviewCards(),

            const SizedBox(height: 28),

            const Text(
              "Quick Actions",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.qr_code_scanner,
              title: 'Generate Meal QR',
              subtitle: 'Start a meal session and show the QR',
              onTap: () => _open(GenerateMealQRScreen(token: widget.token)),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.today,
              title: 'Daily Bookings',
              subtitle: 'See how many meals to prepare',
              onTap: () => _open(DailyBookingsScreen(token: widget.token)),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.confirmation_number,
              title: 'Token Management',
              subtitle: 'Weekly allocation, late approvals, month-end returns',
              onTap: () => _open(AdminTokensScreen(token: widget.token)),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.people,
              title: 'Manage Students',
              subtitle: 'Create and manage student accounts',
              onTap: () => _open(_StudentsHub(token: widget.token)),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.assignment_ind,
              title: 'Pending Registrations',
              subtitle: 'Review and approve student registrations',
              onTap: () => _open(ManageRegistrationsScreen(token: widget.token)),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.restaurant_menu,
              title: 'Manage Menu',
              subtitle: 'Publish menus for students to view',
              onTap: () => _open(ManageMenuScreen(token: widget.token)),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.bar_chart,
              title: 'Reports',
              subtitle: 'Students, meals, redemptions, tokens — with Excel export',
              onTap: () => _open(ReportsScreen(token: widget.token)),
            ),

            const AppCredit(),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // PROFILE
  // =========================================================

  Widget _buildProfileSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: const Color(0xFFE9EFE3),
                  child: Text(
                    adminName.isEmpty
                        ? "A"
                        : adminName.characters.first.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4F7047),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  adminName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EFE3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    "Administrator",
                    style: TextStyle(
                      color: Color(0xFF4F7047),
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Card(
            elevation: 1,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _detailRow(Icons.badge_outlined, "Admin ID", adminId),
                const Divider(height: 1),
                _detailRow(Icons.email_outlined, "Email", adminEmail),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _dashboardCard(
            icon: Icons.lock_outline,
            title: 'Change Password',
            subtitle: 'Update your account password',
            onTap: () => _open(
              ChangeAdminPasswordScreen(token: widget.token),
            ),
          ),

          const SizedBox(height: 16),

          _dashboardCard(
            icon: Icons.logout,
            title: 'Logout',
            subtitle: 'Sign out of MessMate',
            onTap: _logout,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4F7047), size: 22),
          const SizedBox(width: 14),
          Text(
            label,
            style: const TextStyle(fontSize: 15, color: Colors.grey),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // TODAY'S OVERVIEW
  // =========================================================

  Widget _buildOverviewCards() {
    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.dashboard),
        title: const Text(
          "Today's Overview",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onExpansionChanged: (expanded) {
          if (expanded) loadOverview();
        },
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          _overviewRow(
            Icons.people,
            "Registered Students",
            overview == null ? "--" : overview!["students"].toString(),
          ),
          const Divider(),
          _overviewRow(
            Icons.qr_code,
            "Active Session",
            overview?["activeSession"] == null
                ? "None"
                : overview!["activeSession"]["mealName"],
          ),
          const Divider(),
          _overviewRow(
            Icons.restaurant,
            overview?["activeSession"] == null
                ? "Today's Redeemed"
                : "${overview!["activeSession"]["mealName"]} Redeemed",
            overview == null ? "--" : overview!["redeemedCount"].toString(),
          ),
          const Divider(),
          _overviewRow(
            Icons.today,
            "Today",
            overview == null ? "--" : overview!["today"],
          ),
        ],
      ),
    );
  }

  Widget _overviewRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4F7047)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 16)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // DASHBOARD CARD
  // =========================================================

  Widget _dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EFE3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF4F7047),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 17),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// STUDENTS HUB
//
// The Students tab was removed from the bottom bar, so its two
// actions live here as a pushed screen instead. Back behaves
// normally because this IS a route.
// ============================================================

class _StudentsHub extends StatelessWidget {
  final String token;

  const _StudentsHub({required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAF4),
        elevation: 0,
        title: const Text(
          "Students",
          style: TextStyle(
            color: Color(0xFF1F211D),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _card(
            context,
            Icons.person_add_alt,
            "Add Student",
            "Create a new student account",
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CreateStudentScreen(token: token),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _card(
            context,
            Icons.groups,
            "View Students",
            "Browse, search and manage accounts",
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ViewStudentsScreen(token: token),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EFE3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF4F7047),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 17),
            ],
          ),
        ),
      ),
    );
  }
}