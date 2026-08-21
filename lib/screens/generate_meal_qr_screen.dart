import 'package:flutter/material.dart';

import '../services/meal_service.dart';
import 'display_qr_screen.dart';

class GenerateMealQRScreen extends StatefulWidget {
  final String token;

  const GenerateMealQRScreen({
    super.key,
    required this.token,
  });

  @override
  State<GenerateMealQRScreen> createState() =>
      _GenerateMealQRScreenState();
}

class _GenerateMealQRScreenState
    extends State<GenerateMealQRScreen> {
  String? selectedMeal;
  String? selectedMealTitle;

  Map<String, dynamic> mealStatuses = {};
  bool isLoading = true;

  DateTime selectedDate = DateTime.now();

  String get formattedDate {
    return "${selectedDate.year}-"
        "${selectedDate.month.toString().padLeft(2, '0')}-"
        "${selectedDate.day.toString().padLeft(2, '0')}";
  }

  bool canGenerate(String mealValue) {
    switch (mealValue) {
      case "BREAKFAST":
        return true;

      case "LUNCH":
        return mealStatuses["BREAKFAST"]?["state"] == "ENDED";

      case "SNACKS":
        return mealStatuses["LUNCH"]?["state"] == "ENDED";

      case "DINNER":
        return mealStatuses["SNACKS"]?["state"] == "ENDED";

      default:
        return false;
    }
  }

  @override
  void initState() {
    super.initState();
    loadMealStatuses();
  }

  Future<void> loadMealStatuses() async {
    setState(() => isLoading = true);

    // Status checking removed - backend doesn't have getCurrentMeal endpoint
    // Admin can start any meal session directly
    if (!mounted) return;

    setState(() {
      mealStatuses = {};
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final meals = [
      {"title": "Breakfast", "value": "BREAKFAST", "icon": Icons.free_breakfast},
      {"title": "Lunch", "value": "LUNCH", "icon": Icons.lunch_dining},
      {"title": "Snacks", "value": "SNACKS", "icon": Icons.coffee},
      {"title": "Dinner", "value": "DINNER", "icon": Icons.dinner_dining},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Generate Meal QR"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Today's Date",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                ),
              ),
            ),

            const SizedBox(height: 24),

            Expanded(
              child: ListView(
                children: meals.map((meal) {
                  return _mealCard(meal);
                }).toList(),
              ),
            ),

            // Continue Button
            /*
            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (selectedMeal == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please select a meal."),
                      ),
                    );
                    return;
                  }

                  final result = await MealService.getCurrentMeal(
                    token: widget.token,
                    mealName: selectedMeal!,
                    sessionDate: formattedDate,
                  );

                  if (!context.mounted) return;

                  final messenger = ScaffoldMessenger.of(context);

                  if (result["success"] != true) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(result["message"]),
                      ),
                    );
                    return;
                  }

                  switch (result["state"]) {

                    case "NO_SESSION": {

                      final qrResult = await MealService.generateMealQR(
                        token: widget.token,
                        mealName: selectedMeal!,
                        sessionDate: formattedDate,
                      );

                      if (!context.mounted) return;

                      final qrMessenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);

                      if (!qrResult["success"]) {
                        qrMessenger.showSnackBar(
                          SnackBar(
                            content: Text(qrResult["message"]),
                          ),
                        );
                        return;
                      }

                      final session = qrResult["data"]["mealSession"];

                      navigator.push(
                        MaterialPageRoute(
                          builder: (_) => DisplayQRScreen(
                            token: widget.token,
                            // Without this the socket never joins the room and the live
                            // chit never moves -- it was missing at all four call sites.
                            sessionId: (session["_id"] ?? session["sessionId"])?.toString(),
                            mealName: session["mealName"],
                            qrToken: session["qrToken"],
                            sessionDate: session["sessionDate"],
                            day: session["day"],
                            redeemedCount: 0,
                          ),
                        ),
                      );

                      break;
                    }

                    case "ACTIVE": {

                      final session = result["mealSession"];
                      final redeemedCount = result["redeemedCount"];
                      final navigator = Navigator.of(context);
                      final currentContext = context;

                      showDialog(
                        context: currentContext,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text("Active Session"),
                            content: const Text(
                              "A QR session is already active for this meal.",
                            ),
                            actions: [

                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);

                                  navigator.push(
                                    MaterialPageRoute(
                                      builder: (_) => DisplayQRScreen(
                                        token: widget.token,
                                        // Without this the socket never joins the room and the live
                                        // chit never moves -- it was missing at all four call sites.
                                        sessionId: (session["_id"] ?? session["sessionId"])?.toString(),
                                        mealName: session["mealName"],
                                        qrToken: session["qrToken"],
                                        sessionDate: session["sessionDate"],
                                        day: session["day"],
                                        redeemedCount: redeemedCount,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text("View QR"),
                              ),

                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(dialogContext);

                                  final mealName = selectedMeal!;

                                  final endResult = await MealService.endMealSession(
                                    token: widget.token,
                                    mealName: mealName,
                                    sessionDate: formattedDate,
                                  );

                                  if (!context.mounted) return;

                                  final closeMessenger =
                                      ScaffoldMessenger.of(context);

                                  if (endResult["success"] == true) {
                                    closeMessenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "${mealName[0]}${mealName.substring(1).toLowerCase()} session closed successfully.",
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                    );

                                    setState(() {
                                      selectedMeal = null;
                                      selectedMealTitle = null;
                                    });
                                  } else {
                                    closeMessenger.showSnackBar(
                                      SnackBar(
                                        content: Text(endResult["message"]),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                child: const Text("Close Session"),
                              ),

                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                },
                                child: const Text("Cancel"),
                              ),
                            ],
                          );
                        },
                      );

                      break;
                    }

                    case "ENDED": {

                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            "This meal session has already been closed.",
                          ),
                        ),
                      );

                      break;
                    }
                  }
                },
                child: const Text("Continue"),
              ),
            ),
            */
          ],
        ),
      ),
    );
  }

  Widget _mealCard(
    Map<String, dynamic> meal,
  ) {
    final mealValue = meal["value"] as String;
    final result = mealStatuses[mealValue];

    String statusText = "Loading...";
    Color statusColor = Colors.grey;

    if (!isLoading && result != null) {
      switch (result["state"]) {
        case "ACTIVE":
          statusText = "Active";
          statusColor = Colors.green;
          break;

        case "NO_SESSION":
          if (canGenerate(mealValue)) {
            statusText = "Ready to Start";
            statusColor = Colors.blue;
          } else {
            statusText = "Not Started";
            statusColor = Colors.orange;
          }
          break;

        case "ENDED":
          statusText = "Closed";
          statusColor = Colors.red;
          break;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [

                Icon(
                  meal["icon"] as IconData,
                  size: 30,
                ),

                const SizedBox(width: 12),

                Text(
                  meal["title"],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                const Text(
                  "Status: ",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Spacer(),

                if (result != null && result["redeemedCount"] != null)
                  Row(
                    children: [
                      const Icon(
                        Icons.people,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${result["redeemedCount"]} Served",
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            const SizedBox(height: 16),

            if (!isLoading && result != null) ...[

              if (result["state"] == "NO_SESSION" && canGenerate(mealValue))
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.qr_code),
                    label: const Text("Generate QR"),
                    onPressed: () async {
                      try {
                        final qrResult = await MealService.generateMealQR(
                          token: widget.token,
                          mealType: mealValue,
                        );

                        if (!context.mounted) return;

                        if (!mounted) return;

                        final qrMessenger = ScaffoldMessenger.of(context);
                        final navigator = Navigator.of(context);

                        if (!qrResult["success"]) {
                          qrMessenger.showSnackBar(
                            SnackBar(
                              content: Text("Failed: ${qrResult["message"] ?? "Unknown error"}"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final session = qrResult["data"]?["mealSession"];
                        if (session == null || (session["qrToken"]?.toString().isEmpty ?? true)) {
                          qrMessenger.showSnackBar(
                            const SnackBar(
                              content: Text("Error: QR code not generated. Check backend response."),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        await navigator.push(
                          MaterialPageRoute(
                            builder: (_) => DisplayQRScreen(
                              token: widget.token,
                              sessionId: (session["sessionId"] ?? session["_id"])?.toString(),
                              mealName: session["mealName"] ?? mealValue,
                              qrToken: session["qrToken"].toString(),
                              sessionDate: session["sessionDate"] ?? DateTime.now().toString(),
                              day: session["day"] ?? "Today",
                              redeemedCount: 0,
                            ),
                          ),
                        );

                        if (!mounted) return;
                        await loadMealStatuses();
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Error: ${e.toString()}"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                ),

              if (result["state"] == "ACTIVE")
                Row(
                  children: [

                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.visibility),
                        label: const Text("View QR"),
                        onPressed: () async {
                          final session = result["mealSession"];
                          final redeemedCount = result["redeemedCount"];

                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DisplayQRScreen(
                                token: widget.token,
                                // Without this the socket never joins the room and the live
                                // chit never moves -- it was missing at all four call sites.
                                sessionId: (session["_id"] ?? session["sessionId"])?.toString(),
                                mealName: session["mealName"],
                                qrToken: session["qrToken"],
                                sessionDate: session["sessionDate"],
                                day: session["day"],
                                redeemedCount: redeemedCount,
                              ),
                            ),
                          );

                          if (!mounted) return;
                          await loadMealStatuses();
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.stop_circle),
                        label: const Text("Close"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text("Close ${meal["title"]} Session?"),
                              content: const Text(
                                "Once closed, students will no longer be able to redeem this meal.",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text("Cancel"),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text("Close Session"),
                                ),
                              ],
                            ),
                          );

                          if (confirm != true) return;

                          if (!mounted) return;

                          // Show loading dialog
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const AlertDialog(
                              content: Row(
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(width: 20),
                                  Text("Closing session..."),
                                ],
                              ),
                            ),
                          );

                          final sessionId = (result["mealSession"]["sessionId"] ?? result["mealSession"]["_id"])?.toString();

                          final endResult = await MealService.endMealSession(
                            token: widget.token,
                            sessionId: sessionId ?? "",
                          );

                          if (!mounted) return;

                          // Close loading dialog
                          Navigator.pop(context);

                          // Refresh immediately
                          await loadMealStatuses();

                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                endResult["data"]?["message"] ??
                                    endResult["message"] ??
                                    "Meal session ended successfully",
                              ),
                              backgroundColor:
                                  endResult["success"] ? Colors.green : Colors.red,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}