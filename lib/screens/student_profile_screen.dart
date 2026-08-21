import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState
    extends State<StudentProfileScreen> {
  String fullName = "";
  String userId = "";
  String rollNumber = "";
  String department = "";
  String hostelRoomNumber = "";
  String email = "";

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      fullName = prefs.getString("fullName") ?? "";
      userId = prefs.getString("userId") ?? "";
      rollNumber = prefs.getString("rollNumber") ?? "";
      department = prefs.getString("department") ?? "";
      hostelRoomNumber =
          prefs.getString("hostelRoomNumber") ?? "";
      email = prefs.getString("email") ?? "";
    });
  }

  Widget _profileTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(
          value.isEmpty ? "-" : value,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Profile"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          _profileTile(
            Icons.person,
            "Full Name",
            fullName,
          ),

          // User ID and roll number are the same value for students, so
          // showing both was just a duplicated row.
          _profileTile(
            Icons.badge,
            "Roll Number / User ID",
            rollNumber.isEmpty ? userId : rollNumber,
          ),

          _profileTile(
            Icons.apartment,
            "Department",
            department,
          ),

          _profileTile(
            Icons.meeting_room,
            "Room Number",
            hostelRoomNumber,
          ),

          _profileTile(
            Icons.email,
            "Email",
            email,
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}