import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/token_service.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';
import '../theme.dart';

/// What the student sees about their own tokens.
///
/// PERIOD IS A CALENDAR RANGE, not a week/month toggle. A student asking
/// "what did I do with last week's tokens?" and one asking "how was
/// August?" both get answered by picking dates, and neither has to work
/// out which preset matches.
///
/// FIVE FIGURES, not four. The earlier version showed Given / Booked /
/// Eaten / Wasted, which made rows look wrong: book 2 lunches, eat 1, and
/// Wasted still read 0 — because the second lunch is still collectable
/// today. It only becomes wasted after the 11:59 PM job. The missing
/// number was Pending, so it is now shown.
class MyTokensScreen extends StatefulWidget {
  final String token;

  const MyTokensScreen({
    super.key,
    required this.token,
  });

  @override
  State<MyTokensScreen> createState() => _MyTokensScreenState();
}

class _MealSpec {
  final String key;
  final String label;

  const _MealSpec(this.key, this.label);
}

const List<_MealSpec> _meals = [
  _MealSpec("breakfast", "Breakfast"),
  _MealSpec("lunch", "Lunch"),
  _MealSpec("snacks", "Snacks"),
  _MealSpec("dinner", "Dinner"),
];

class _MyTokensScreenState extends State<MyTokensScreen> {
  bool isLoading = true;
  String? errorMessage;

  late DateTimeRange range;

  Map<String, dynamic> summary = {};
  List<dynamic> unusedDays = [];
  int unusedCount = 0;

  @override
  void initState() {
    super.initState();

    // Default to this month so far.
    final now = DateTime.now();

    range = DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month, now.day),
    );

    _load();
  }

  String _ymd(DateTime date) =>
      "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

  String _short(DateTime date) =>
      "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}";

  String get _rangeLabel {
    final sameYear = range.start.year == range.end.year;
    final tail = sameYear ? "${range.end.year}" : "";

    return "${_short(range.start)} - ${_short(range.end)} $tail".trim();
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: range,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      helpText: "Select a period",
      saveText: "Show",
    );

    if (picked == null) return;

    setState(() => range = picked);
    _load();
  }

  /// Quick presets, because most of the time a student wants one of these.
  void _preset(String which) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    setState(() {
      switch (which) {
        case "week":
          range = DateTimeRange(
            start: today.subtract(Duration(days: today.weekday % 7)),
            end: today,
          );
          break;
        case "month":
          range = DateTimeRange(
            start: DateTime(now.year, now.month, 1),
            end: today,
          );
          break;
        case "last30":
          range = DateTimeRange(
            start: today.subtract(const Duration(days: 29)),
            end: today,
          );
          break;
      }
    });

    _load();
  }

  Future<void> _load() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final from = _ymd(range.start);
      final to = _ymd(range.end);

      final results = await Future.wait([
        TokenService.getSummary(token: widget.token, from: from, to: to),
        TokenService.getUnused(token: widget.token, from: from, to: to),
      ]);

      if (!mounted) return;

      setState(() {
        summary = Map<String, dynamic>.from(results[0]["summary"] ?? {});
        unusedDays = List<dynamic>.from(results[1]["days"] ?? []);
        unusedCount = (results[1]["count"] ?? 0) as int;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });

      ErrorHandler.showError(context, e);
    }
  }

  int _stat(String mealKey, String field) {
    final meal = summary[mealKey];
    if (meal == null) return 0;
    return (meal[field] ?? 0) as int;
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------

  Widget _periodBar() {
    return Column(
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isLoading ? null : _pickRange,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 20,
                    color: AppTheme.inkMuted,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("PERIOD", style: AppTheme.label),
                        const SizedBox(height: 2),
                        Text(
                          _rangeLabel,
                          style: AppTheme.titleMedium.copyWith(fontSize: 15.5),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    "Change",
                    style: TextStyle(
                      color: AppTheme.steel,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _presetChip("This week", "week"),
            const SizedBox(width: 8),
            _presetChip("This month", "month"),
            const SizedBox(width: 8),
            _presetChip("Last 30 days", "last30"),
          ],
        ),
      ],
    );
  }

  Widget _presetChip(String label, String key) {
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(36),
          padding: EdgeInsets.zero,
          textStyle: const TextStyle(fontSize: 12.5),
        ),
        onPressed: isLoading ? null : () => _preset(key),
        child: Text(label, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  Widget _figure(String label, int value, Color color) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "$value",
            style: AppTheme.figure.copyWith(fontSize: 18, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTheme.label.copyWith(fontSize: 10, letterSpacing: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _mealCard(_MealSpec meal) {
    final remaining = _stat(meal.key, "remaining");
    final unused = _stat(meal.key, "unused");
    final pending = _stat(meal.key, "pending");

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(meal.label, style: AppTheme.titleMedium),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.steelSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "$remaining in wallet",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.steel,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                _figure("Given", _stat(meal.key, "allocated"), AppTheme.inkMuted),
                _figure("Booked", _stat(meal.key, "booked"), AppTheme.ink),
                _figure("Eaten", _stat(meal.key, "used"), AppTheme.success),
                // Booked, day not over — not wasted yet. Its absence was
                // what made these rows look like they did not add up.
                _figure(
                  "Waiting",
                  pending,
                  pending > 0 ? AppTheme.saffron : AppTheme.inkMuted,
                ),
                _figure(
                  "Missed",
                  unused,
                  unused > 0 ? AppTheme.alert : AppTheme.inkMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _unusedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text("MISSED MEALS", style: AppTheme.label),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            unusedCount == 0
                ? "You collected everything you booked."
                : "$unusedCount token${unusedCount == 1 ? "" : "s"} spent on meals you didn't collect. The admin returns these at month end.",
            style: AppTheme.bodyMuted,
          ),
        ),
        if (unusedDays.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppTheme.success,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text("Clean record", style: AppTheme.body),
                ],
              ),
            ),
          )
        else
          ...unusedDays.map((day) {
            final meals = List<dynamic>.from(day["unusedMeals"] ?? []);

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        day["date"]?.toString() ?? "",
                        style: AppTheme.titleMedium.copyWith(fontSize: 14),
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: meals.map((m) {
                          final spec = _meals.firstWhere(
                            (s) => s.key == m,
                            orElse: () => const _MealSpec("", ""),
                          );

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.alert.withValues(alpha: 0.09),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              spec.label,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.alert,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Tokens"),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _periodBar(),
                const SizedBox(height: AppTheme.gapLg),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (errorMessage != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          const Icon(Icons.wifi_off, color: AppTheme.alert),
                          const SizedBox(height: 10),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: AppTheme.body,
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: _load,
                            child: const Text("Try again"),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  ..._meals.map(_mealCard),
                  _unusedSection(),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}