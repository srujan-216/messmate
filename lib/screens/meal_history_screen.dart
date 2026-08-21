import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/meal_service.dart';
class MealHistoryScreen extends StatefulWidget {
  final String token;

  const MealHistoryScreen({
    super.key,
    required this.token,
  });

  @override
  State<MealHistoryScreen> createState() =>
      _MealHistoryScreenState();
}

class _MealHistoryScreenState
    extends State<MealHistoryScreen> {

  List history = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meal History"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : history.isEmpty
              ? const Center(
                  child: Text(
                    "No meal history found",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final meal = history[index];

                    final date = DateTime.parse(
                      meal["createdAt"],
                    ).toLocal();

                    debugPrint("Raw: ${meal["createdAt"]}");
                    debugPrint("Local: $date");

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.restaurant),
                        ),
                        title: Text(meal["mealName"]),
                        subtitle: Text(
                          DateFormat(
                            "dd MMM yyyy • hh:mm a",
                          ).format(date),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<void> loadHistory() async {
    try {
      final data = await MealService.getMealHistory(
        token: widget.token,
      );

      if (!mounted) return;

      setState(() {
        history = data["history"] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

}