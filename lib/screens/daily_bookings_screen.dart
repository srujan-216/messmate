import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
// Routed through api_client so a 401 clears the session.
import '../services/api_client.dart' as http;

import '../constants/api_constants.dart';
import '../theme.dart';

/// What the kitchen needs: how many students booked each meal on a day.
///
/// Big numbers up top, per-student list underneath.
class DailyBookingsScreen extends StatefulWidget {
  final String token;

  const DailyBookingsScreen({
    super.key,
    required this.token,
  });

  @override
  State<DailyBookingsScreen> createState() => _DailyBookingsScreenState();
}

const List<String> _mealKeys = ["breakfast", "lunch", "snacks", "dinner"];

const Map<String, String> _mealLabels = {
  "breakfast": "Breakfast",
  "lunch": "Lunch",
  "snacks": "Snacks",
  "dinner": "Dinner",
};

const Map<String, String> _mealEmoji = {
  "breakfast": "🍳",
  "lunch": "🍛",
  "snacks": "🥪",
  "dinner": "🍽",
};

class _DailyBookingsScreenState extends State<DailyBookingsScreen> {
  DateTime day = DateTime.now();

  bool isLoading = true;
  String? errorMessage;

  Map<String, dynamic> summary = {};
  List<dynamic> students = [];

  int totalStudents = 0;
  int totalMeals = 0;
  String source = "";
  bool isPast = false;
  String dateLabel = "";

  /// Polls while the day is still open so the kitchen sees bookings land
  /// without pulling to refresh. Cancelled the moment the 22:30 cron has
  /// finalised the day -- a settled number cannot change, so polling it
  /// would just be noise on the network.
  Timer? _pollTimer;

  /// Quiet refresh: no spinner, no scroll jump. A poll that flickers the
  /// whole screen every half minute is worse than no poll at all.
  bool _isPolling = false;

  DateTime? _lastUpdated;

  static const Duration _pollInterval = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  /// Start polling only for a day that can still change: PENDING means the
  /// cutoff has not passed and students are still booking.
  void _syncPolling() {
    final shouldPoll = source == "PENDING" || (source == "NO_DATA" && !isPast);

    if (!shouldPoll) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }

    _pollTimer ??= Timer.periodic(_pollInterval, (_) {
      if (!mounted) return;
      _load(quiet: true);
    });
  }

  String get _dateParam =>
      "${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";

  bool get _isToday {
    final now = DateTime.now();
    return day.year == now.year && day.month == now.month && day.day == now.day;
  }

  Future<void> _load({bool quiet = false}) async {
    if (quiet) {
      _isPolling = true;
    } else {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final headers = {"Authorization": "Bearer ${widget.token}"};

      final responses = await Future.wait([
        http.get(
          Uri.parse(
              "${ApiConstants.baseUrl}/reports/daily-summary?date=$_dateParam"),
          headers: headers,
        ),
        http.get(
          Uri.parse("${ApiConstants.baseUrl}/reports/daily?date=$_dateParam"),
          headers: headers,
        ),
      ]);

      final summaryData = jsonDecode(responses[0].body);
      final listData = jsonDecode(responses[1].body);

      if (responses[0].statusCode != 200) {
        throw Exception(summaryData["message"] ?? "Failed to load summary");
      }

      if (!mounted) return;

      setState(() {
        summary = Map<String, dynamic>.from(summaryData["summary"] ?? {});
        totalStudents = (summaryData["totalStudents"] ?? 0) as int;
        totalMeals = (summaryData["totalMeals"] ?? 0) as int;
        source = summaryData["source"]?.toString() ?? "";
        isPast = summaryData["isPast"] == true;
        dateLabel = summaryData["date"]?.toString() ?? "";

        students = responses[1].statusCode == 200
            ? List<dynamic>.from(listData["report"] ?? [])
            : [];

        isLoading = false;
        _isPolling = false;
        _lastUpdated = DateTime.now();
      });

      _syncPolling();
    } catch (e) {
      if (!mounted) return;

      // A failed poll keeps the last good numbers on screen. Only a
      // failed deliberate load is worth showing an error for.
      if (quiet) {
        _isPolling = false;
        return;
      }

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(2025),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );

    if (picked != null) {
      setState(() => day = picked);
      _load();
    }
  }

  int _count(String meal, String field) {
    final data = summary[meal];
    if (data == null) return 0;
    return (data[field] ?? 0) as int;
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------

  Widget _dateBar() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() =>
                          day = day.subtract(const Duration(days: 1)));
                      _load();
                    },
            ),
            TextButton.icon(
              onPressed: isLoading ? null : _pickDate,
              icon: const Icon(Icons.calendar_today, size: 17),
              label: Text(
                dateLabel.isEmpty ? "..." : dateLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() => day = day.add(const Duration(days: 1)));
                      _load();
                    },
            ),
          ],
        ),
      ),
    );
  }

  String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return "$h:$m ${t.hour < 12 ? 'am' : 'pm'}";
  }

  String get _footerText {
    switch (source) {
      case "PENDING":
        return _lastUpdated == null
            ? "Booking open until 10:30 PM tonight — numbers may still change"
            : "Live · updated ${_clock(_lastUpdated!)} · closes 10:30 PM";
      case "NO_DATA":
        return isPast
            ? "No bookings were recorded for this day"
            : "Nothing booked yet";
      default:
        return isPast
            ? "Final — booking closed"
            : "Booking closed at 10:30 PM last night · $totalStudents active students";
    }
  }

  Widget _mealCountStrip() {
    final notFinal = source == "PENDING";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.steel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _mealKeys.map((meal) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _mealEmoji[meal]!,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${_count(meal, "booked")}",
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    _mealLabels[meal]!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // A dot that brightens mid-poll -- enough to show the number
              // is being kept fresh, not enough to distract the kitchen.
              if (notFinal) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isPolling
                        ? Colors.amber.shade200
                        : Colors.amber.shade200.withValues(alpha: 0.45),
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  _footerText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: notFinal ? Colors.amber.shade200 : Colors.white60,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mealCard(String meal) {
    final booked = _count(meal, "booked");
    final redeemed = _count(meal, "redeemed");
    final pending = _count(meal, "pending");
    final unused = _count(meal, "unused");

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Text(_mealEmoji[meal]!, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _mealLabels[meal]!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unused > 0
                        ? "$redeemed collected · $unused no-show"
                        : "$redeemed collected · $pending waiting",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "$booked",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.steel,
                    height: 1.1,
                  ),
                ),
                Text(
                  "booked",
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case "REDEEMED":
        return Colors.green;
      case "AVAILABLE":
        return Colors.blue;
      case "UNUSED":
        return Colors.red;
      default:
        return Colors.grey.shade400;
    }
  }

  Widget _statusDot(String? status, String letter) {
    final isOff = status == null || status == "NOT_AVAILABLE";

    return Container(
      margin: const EdgeInsets.only(left: 5),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isOff
            ? Colors.grey.shade200
            : _statusColor(status).withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: isOff ? Colors.grey.shade400 : _statusColor(status),
        ),
      ),
    );
  }

  Widget _studentList() {
    if (students.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Text(
            source == "PENDING"
                ? "Per-student list appears after the 10:30 PM cut-off."
                : "No bookings were recorded for this day.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
          child: Row(
            children: [
              Text(
                "Students (${students.length})",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                "B  L  S  D",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        ...students.map((student) {
          return Card(
            elevation: 1,
            margin: const EdgeInsets.only(bottom: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student["name"]?.toString() ?? "—",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                          ),
                        ),
                        Text(
                          student["rollNumber"]?.toString() ?? "",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _statusDot(student["breakfast"]?.toString(), "B"),
                  _statusDot(student["lunch"]?.toString(), "L"),
                  _statusDot(student["snacks"]?.toString(), "S"),
                  _statusDot(student["dinner"]?.toString(), "D"),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          children: [
            _legend(Colors.green, "Collected"),
            _legend(Colors.blue, "Booked"),
            _legend(Colors.red, "No-show"),
            _legend(Colors.grey.shade400, "Not booked"),
          ],
        ),
      ],
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Bookings"),
        centerTitle: true,
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        actions: [
          if (!_isToday)
            TextButton(
              onPressed: () {
                setState(() => day = DateTime.now());
                _load();
              },
              child: const Text(
                "Today",
                style: TextStyle(color: AppTheme.steel),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _dateBar(),
            const SizedBox(height: 14),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (errorMessage != null)
              Card(
                elevation: 0,
                color: Colors.red.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.red.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Icon(Icons.cloud_off, color: Colors.red.shade700),
                      const SizedBox(height: 10),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red.shade900),
                      ),
                      const SizedBox(height: 10),
                      TextButton(onPressed: _load, child: const Text("Retry")),
                    ],
                  ),
                ),
              )
            else ...[
              _mealCountStrip(),
              const SizedBox(height: 16),
              ..._mealKeys.map(_mealCard),
              const SizedBox(height: 8),
              _studentList(),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}