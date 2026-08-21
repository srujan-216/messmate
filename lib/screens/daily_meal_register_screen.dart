import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:messmate/services/meal_service.dart';

class DailyMealRegisterScreen extends StatefulWidget {
  final String token;

  const DailyMealRegisterScreen({
    super.key,
    required this.token,
  });

  @override
  State<DailyMealRegisterScreen> createState() =>
      _DailyMealRegisterScreenState();
}

class _DailyMealRegisterScreenState
    extends State<DailyMealRegisterScreen> {

  bool _isLoading = true;

  DateTime _selectedDate = DateTime.now();

  List<dynamic> breakfast = [];
  List<dynamic> lunch = [];
  List<dynamic> snacks = [];
  List<dynamic> dinner = [];

  @override
  void initState() {
    super.initState();
    _loadRegister();
  }

  Future<void> _loadRegister() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response =
          await MealService.getRecentRedemptions(
        token: widget.token,
        date: DateFormat("yyyy-MM-dd")
            .format(_selectedDate),
      );

      if (!mounted) return;

      setState(() {
        breakfast = response["breakfast"] ?? [];
        lunch = response["lunch"] ?? [];
        snacks = response["snacks"] ?? [];
        dinner = response["dinner"] ?? [];

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2035),
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = picked;
    });

    _loadRegister();
  }

  Widget _buildMealSection({
    required String title,
    required IconData icon,
    required List<dynamic> students,
  }) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: Icon(icon),
        title: Text(
          "$title (${students.length})",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        children: students.isEmpty
            ? const [
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      "No meals served",
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ]
            : [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor:
                        WidgetStatePropertyAll(Colors.grey.shade200),
                    columns: const [
                      DataColumn(
                        label: Text(
                          "Token",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Roll Number",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          "Student Name",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows: List.generate(
                      students.length,
                      (index) {
                        final student = students[index];

                        return DataRow(
                          color: WidgetStatePropertyAll(
                            index.isEven
                                ? Colors.white
                                : Colors.grey.shade100,
                          ),
                          cells: [
                            DataCell(
                              Text(student["tokenNo"].toString()),
                            ),
                            DataCell(
                              Text(student["rollNumber"]),
                            ),
                            DataCell(
                              Text(student["fullName"]),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Meal Register"),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [

                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: Text(
                        DateFormat("dd MMM yyyy")
                            .format(_selectedDate),
                      ),
                      trailing: ElevatedButton(
                        onPressed: _pickDate,
                        child: const Text("Change"),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildMealSection(
                    title: "Breakfast",
                    icon: Icons.free_breakfast,
                    students: breakfast,
                  ),

                  const SizedBox(height: 12),

                  _buildMealSection(
                    title: "Lunch",
                    icon: Icons.lunch_dining,
                    students: lunch,
                  ),

                  const SizedBox(height: 12),

                  _buildMealSection(
                    title: "Snacks",
                    icon: Icons.coffee,
                    students: snacks,
                  ),

                  const SizedBox(height: 12),

                  _buildMealSection(
                    title: "Dinner",
                    icon: Icons.dinner_dining,
                    students: dinner,
                  ),

                ],
              ),
            ),
    );
  }
}