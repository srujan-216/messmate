import 'package:flutter/material.dart';

import '../services/admin_token_service.dart';
import '../theme.dart';

/// Three admin jobs in one screen:
///   Allocate    weekly 7/7/7/7 to all or selected students
///   Approve     a student who missed the 10:30 PM cut-off
///   Month End   return tokens spent on meals booked and skipped
class AdminTokensScreen extends StatefulWidget {
  final String token;

  const AdminTokensScreen({
    super.key,
    required this.token,
  });

  @override
  State<AdminTokensScreen> createState() => _AdminTokensScreenState();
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

/// Case-insensitive match on name or roll number.
List<dynamic> _filterStudents(List<dynamic> students, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return students;

  return students.where((s) {
    final name = (s["fullName"] ?? "").toString().toLowerCase();
    final roll = (s["rollNumber"] ?? "").toString().toLowerCase();
    return name.contains(q) || roll.contains(q);
  }).toList();
}

class _AdminTokensScreenState extends State<AdminTokensScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppTheme.alert : AppTheme.success,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Token Management"),
        centerTitle: true,
        // Explicit colours -- the default light AppBar made white tab
        // labels invisible.
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppTheme.ink,
          unselectedLabelColor: AppTheme.inkMuted,
          indicatorColor: AppTheme.saffron,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          tabs: const [
            Tab(text: "Allocate"),
            Tab(text: "Approve"),
            Tab(text: "Month End"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _AllocateTab(token: widget.token, onResult: _toast),
          _ApproveTab(token: widget.token, onResult: _toast),
          _MonthEndTab(token: widget.token, onResult: _toast),
        ],
      ),
    );
  }
}

// ====================================================================
// TAB 1 - WEEKLY ALLOCATION
// ====================================================================

class _AllocateTab extends StatefulWidget {
  final String token;
  final void Function(String, {bool error}) onResult;

  const _AllocateTab({required this.token, required this.onResult});

  @override
  State<_AllocateTab> createState() => _AllocateTabState();
}

class _AllocateTabState extends State<_AllocateTab> {
  bool isLoading = true;
  bool isSaving = false;
  String? loadError;

  List<dynamic> students = [];
  Set<String> selected = {};
  bool allStudents = true;

  final searchController = TextEditingController();
  String search = "";

  final Map<String, TextEditingController> counts = {
    for (final meal in _mealKeys) meal: TextEditingController(text: "7"),
  };

  /// The Sunday of the week being allocated.
  ///
  /// The server dedupes on this exact date, so it is always snapped to a
  /// Sunday -- picking a Wednesday would look like a different week and
  /// would happily allocate the same students a second time.
  DateTime weekStart = _sundayOf(DateTime.now());

  static DateTime _sundayOf(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return d.subtract(Duration(days: d.weekday % 7));
  }

  /// A mid-week start, for a student who joins partway through.
  ///
  /// This does NOT move their week. weekOf stays the Sunday, so the
  /// server's "already allocated this week" check still covers them and
  /// they still appear in the Sunday-week allocation report. All it does
  /// is cut the token counts down to the days they will actually be here.
  DateTime? prorateFrom;

  /// Days from prorateFrom through Saturday, inclusive.
  int get _daysRemaining {
    final from = prorateFrom;
    if (from == null) return 7;

    final end = weekStart.add(const Duration(days: 6));
    return end.difference(from).inDays + 1;
  }

  static const _dayNames = [
    "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
  ];

  String get _prorateLabel {
    final from = prorateFrom!;
    final end = weekStart.add(const Duration(days: 6));
    return "${_dayNames[from.weekday % 7]}-${_dayNames[end.weekday % 7]}"
        " · $_daysRemaining day${_daysRemaining == 1 ? '' : 's'}";
  }

  void _applyCounts(int value) {
    for (final meal in _mealKeys) {
      counts[meal]!.text = "$value";
    }
  }

  Future<void> _pickProrate() async {
    final weekEnd = weekStart.add(const Duration(days: 6));

    final picked = await showDatePicker(
      context: context,
      initialDate: prorateFrom ?? weekStart,
      firstDate: weekStart,
      lastDate: weekEnd,
      helpText: "First day the student will eat",
    );

    if (picked == null || !mounted) return;

    setState(() {
      prorateFrom = DateTime(picked.year, picked.month, picked.day);
      _applyCounts(_daysRemaining);
    });
  }

  void _clearProrate() {
    setState(() {
      prorateFrom = null;
      _applyCounts(7);
    });
  }

  String get _weekParam =>
      "${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}";

  bool get _isCurrentWeek =>
      weekStart == _sundayOf(DateTime.now());

  String get _weekLabel {
    final end = weekStart.add(const Duration(days: 6));
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    return "${weekStart.day} ${months[weekStart.month - 1]}"
        " – ${end.day} ${months[end.month - 1]} ${end.year}";
  }

  Future<void> _pickWeek() async {
    // Flutter's stock day picker. Whatever day is chosen is snapped back
    // to that week's Sunday before use -- the server dedupes allocations
    // on the exact Sunday, so a mid-week date would read as a different
    // week and let the same students be allocated twice.
    final picked = await showDatePicker(
      context: context,
      initialDate: weekStart,
      firstDate: DateTime.now().subtract(const Duration(days: 120)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      helpText: "Pick any day in the week to allocate",
    );

    if (picked == null || !mounted) return;

    setState(() {
      weekStart = _sundayOf(picked);

      // A start date from the old week would sit outside the new one.
      prorateFrom = null;
      _applyCounts(7);
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    searchController.dispose();
    for (final controller in counts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final list = await AdminTokenService.getStudents(widget.token);

      if (!mounted) return;

      setState(() {
        students = list.where((s) => s["role"] == "STUDENT").toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  Future<void> _allocate() async {
    final values = <String, int>{};

    for (final meal in _mealKeys) {
      final parsed = int.tryParse(counts[meal]!.text.trim());

      if (parsed == null || parsed < 0) {
        widget.onResult("${_mealLabels[meal]} must be a whole number.",
            error: true);
        return;
      }

      values[meal] = parsed;
    }

    if (values.values.every((v) => v == 0)) {
      widget.onResult("Nothing to allocate — all four are zero.", error: true);
      return;
    }

    if (!allStudents && selected.isEmpty) {
      widget.onResult("Select at least one student.", error: true);
      return;
    }

    setState(() => isSaving = true);

    try {
      final result = await AdminTokenService.allocate(
        token: widget.token,
        studentIds: allStudents ? "ALL" : selected.toList(),
        breakfast: values["breakfast"]!,
        lunch: values["lunch"]!,
        snacks: values["snacks"]!,
        dinner: values["dinner"]!,
        weekOf: _weekParam,
      );

      if (!mounted) return;

      setState(() => isSaving = false);

      final skipped = result["skipped"] ?? 0;

      widget.onResult(
        "${result["message"]}"
        "${skipped > 0 ? " ($skipped already had this week's tokens.)" : ""}",
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);
      widget.onResult(e.toString().replaceFirst("Exception: ", ""), error: true);
    }
  }

  Widget _countField(String meal) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextField(
          controller: counts[meal],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            labelText: _mealLabels[meal],
            border: const OutlineInputBorder(),
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, color: Colors.red.shade700, size: 40),
              const SizedBox(height: 12),
              Text(loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(onPressed: _load, child: const Text("Retry")),
            ],
          ),
        ),
      );
    }

    final visible = _filterStudents(students, search);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Tokens per student",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: isSaving ? null : _pickWeek,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: "Week of",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today, size: 18),
                    suffixIcon: const Icon(Icons.arrow_drop_down),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _weekLabel,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (_isCurrentWeek)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "This week",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (prorateFrom == null)
                    TextButton.icon(
                      onPressed: isSaving ? null : _pickProrate,
                      icon: const Icon(Icons.event_available, size: 17),
                      label: const Text("Joining mid-week?"),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                  else
                    InputChip(
                      avatar: const Icon(Icons.event_available, size: 16),
                      label: Text("From $_prorateLabel"),
                      onPressed: isSaving ? null : _pickProrate,
                      onDeleted: isSaving ? null : _clearProrate,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(children: _mealKeys.map(_countField).toList()),
              if (prorateFrom != null) ...[
                const SizedBox(height: 6),
                Text(
                  "Pro-rated to $_daysRemaining day${_daysRemaining == 1 ? '' : 's'}."
                  " Their week still runs from ${_weekLabel.split(' – ').first},"
                  " so the next Sunday allocation covers them normally.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text("All students")),
                  ButtonSegment(value: false, label: Text("Selected")),
                ],
                selected: {allStudents},
                onSelectionChanged: (value) {
                  setState(() => allStudents = value.first);
                },
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: allStudents
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      "Will allocate to all ${students.length} active student(s)\n"
                      "for the week of $_weekLabel.\n\n"
                      "Students who already received tokens for that week are skipped automatically.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) => setState(() => search = value),
                        decoration: InputDecoration(
                          hintText: "Search name or roll number",
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: search.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    searchController.clear();
                                    setState(() => search = "");
                                  },
                                ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${selected.length} selected",
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                final ids = visible
                                    .map((s) => s["_id"].toString())
                                    .toSet();

                                if (ids.every(selected.contains)) {
                                  selected.removeAll(ids);
                                } else {
                                  selected.addAll(ids);
                                }
                              });
                            },
                            child: Text(
                              search.isEmpty
                                  ? "Select all"
                                  : "Select ${visible.length} shown",
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: visible.isEmpty
                          ? Center(
                              child: Text(
                                "No student matches \"$search\"",
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            )
                          : ListView.builder(
                              itemCount: visible.length,
                              itemBuilder: (context, index) {
                                final student = visible[index];
                                final id = student["_id"].toString();

                                return CheckboxListTile(
                                  value: selected.contains(id),
                                  title: Text(
                                      student["fullName"]?.toString() ?? "—"),
                                  subtitle: Text(
                                      student["rollNumber"]?.toString() ?? ""),
                                  onChanged: (checked) {
                                    setState(() {
                                      if (checked == true) {
                                        selected.add(id);
                                      } else {
                                        selected.remove(id);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: isSaving ? null : _allocate,
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add_circle_outline),
                label: Text(isSaving ? "Allocating..." : "Allocate Tokens"),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ====================================================================
// TAB 2 - LATE BOOKING APPROVAL
// ====================================================================

class _ApproveTab extends StatefulWidget {
  final String token;
  final void Function(String, {bool error}) onResult;

  const _ApproveTab({required this.token, required this.onResult});

  @override
  State<_ApproveTab> createState() => _ApproveTabState();
}

class _ApproveTabState extends State<_ApproveTab> {
  final searchController = TextEditingController();
  String search = "";

  bool isLoading = true;
  bool isSaving = false;
  String? loadError;

  List<dynamic> students = [];
  Map<String, dynamic>? picked;

  String day = "today";
  Map<String, bool> meals = {for (final m in _mealKeys) m: false};

  Map<String, dynamic>? lastResult;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final list = await AdminTokenService.getStudents(widget.token);

      if (!mounted) return;

      setState(() {
        students = list.where((s) => s["role"] == "STUDENT").toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  Future<void> _approve() async {
    if (picked == null) {
      widget.onResult("Pick a student first.", error: true);
      return;
    }

    if (!meals.values.any((v) => v)) {
      widget.onResult("Select at least one meal.", error: true);
      return;
    }

    setState(() => isSaving = true);

    try {
      final result = await AdminTokenService.approveBooking(
        token: widget.token,
        rollNumber: picked!["rollNumber"].toString(),
        date: day,
        meals: meals,
      );

      if (!mounted) return;

      setState(() {
        isSaving = false;
        lastResult = result;
        meals = {for (final m in _mealKeys) m: false};
      });

      widget.onResult(result["message"]?.toString() ?? "Approved.");
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);
      widget.onResult(e.toString().replaceFirst("Exception: ", ""), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, color: Colors.red.shade700, size: 40),
              const SizedBox(height: 12),
              Text(loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(onPressed: _load, child: const Text("Retry")),
            ],
          ),
        ),
      );
    }

    // --- no student chosen yet: show search + list ------------------------
    if (picked == null) {
      final visible = _filterStudents(students, search);

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              autofocus: false,
              onChanged: (value) => setState(() => search = value),
              decoration: InputDecoration(
                hintText: "Search name or roll number",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          setState(() => search = "");
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Text(
                      "No student matches \"$search\"",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  )
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final student = visible[index];

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.steelSoft,
                          child: Text(
                            (student["fullName"] ?? "?")
                                .toString()
                                .characters
                                .first
                                .toUpperCase(),
                            style: TextStyle(
                              color: AppTheme.steel,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(student["fullName"]?.toString() ?? "—"),
                        subtitle:
                            Text(student["rollNumber"]?.toString() ?? ""),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => setState(() {
                          picked = Map<String, dynamic>.from(student);
                          lastResult = null;
                        }),
                      );
                    },
                  ),
          ),
        ],
      );
    }

    // --- student chosen: approve form -------------------------------------
    // Back returns to the student list first, so an admin who picked the
    // wrong person is not thrown out of Token Management entirely.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        setState(() {
          picked = null;
          meals = {for (final m in _mealKeys) m: false};
          lastResult = null;
        });
      },
      child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.steelSoft,
              child: Icon(Icons.person, color: AppTheme.steel),
            ),
            title: Text(
              picked!["fullName"]?.toString() ?? "—",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(picked!["rollNumber"]?.toString() ?? ""),
            trailing: TextButton.icon(
              onPressed: () => setState(() {
                picked = null;
                meals = {for (final m in _mealKeys) m: false};
                lastResult = null;
              }),
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text("Back"),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: AppTheme.steelSoft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppTheme.hairline),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              "For students who missed the 10:30 PM cut-off. "
              "Approving activates one token per meal, exactly as booking would.",
              style: TextStyle(
                fontSize: 13.5,
                color: AppTheme.ink,
                height: 1.4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: "today", label: Text("Today")),
            ButtonSegment(value: "tomorrow", label: Text("Tomorrow")),
          ],
          selected: {day},
          onSelectionChanged: (value) => setState(() => day = value.first),
        ),
        const SizedBox(height: 10),
        ..._mealKeys.map(
          (meal) => CheckboxListTile(
            value: meals[meal],
            title: Text("${_mealEmoji[meal]}  ${_mealLabels[meal]}"),
            onChanged: (checked) {
              setState(() => meals[meal] = checked ?? false);
            },
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: isSaving ? null : _approve,
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(isSaving ? "Approving..." : "Approve Meal"),
          ),
        ),
        if (lastResult != null) ...[
          const SizedBox(height: 20),
          Card(
            elevation: 1,
            color: AppTheme.success.withValues(alpha: 0.07),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Approved: ${(lastResult!["approved"] ?? []).join(", ")}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  if ((lastResult!["skipped"] ?? []).isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "Skipped: ${(lastResult!["skipped"] ?? []).join(", ")}",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                  const Divider(height: 20),
                  Text(
                    "Tokens left — "
                    "B ${lastResult!["wallet"]?["breakfastTokens"] ?? 0} · "
                    "L ${lastResult!["wallet"]?["lunchTokens"] ?? 0} · "
                    "S ${lastResult!["wallet"]?["snacksTokens"] ?? 0} · "
                    "D ${lastResult!["wallet"]?["dinnerTokens"] ?? 0}",
                    style: TextStyle(color: Colors.grey.shade800),
                  ),
                ],
              ),
            ),
          ),
        ],
        ],
      ),
    );
  }
}

// ====================================================================
// TAB 3 - MONTH END RETURN
// ====================================================================

class _MonthEndTab extends StatefulWidget {
  final String token;
  final void Function(String, {bool error}) onResult;

  const _MonthEndTab({required this.token, required this.onResult});

  @override
  State<_MonthEndTab> createState() => _MonthEndTabState();
}

class _MonthEndTabState extends State<_MonthEndTab> {
  late int year;
  late int month;

  bool isBusy = false;
  Map<String, dynamic>? preview;

  static const List<String> _monthNames = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
  ];

  @override
  void initState() {
    super.initState();

    // Default to last month -- the current one cannot be settled yet.
    final now = DateTime.now();
    final previous = DateTime(now.year, now.month - 1);
    year = previous.year;
    month = previous.month;
  }

  String get _param => "$year-${month.toString().padLeft(2, '0')}";
  String get _label => "${_monthNames[month - 1]} $year";

  bool get _canGoForward {
    final now = DateTime.now();
    final limit = DateTime(now.year, now.month - 1);
    return DateTime(year, month).isBefore(limit);
  }

  void _shift(int delta) {
    setState(() {
      month += delta;

      if (month > 12) {
        month = 1;
        year += 1;
      } else if (month < 1) {
        month = 12;
        year -= 1;
      }

      preview = null;
    });
  }

  Future<void> _run({required bool dryRun}) async {
    setState(() => isBusy = true);

    try {
      final result = await AdminTokenService.reissueUnused(
        token: widget.token,
        month: _param,
        dryRun: dryRun,
      );

      if (!mounted) return;

      setState(() {
        isBusy = false;
        preview = dryRun ? result : null;
      });

      if (!dryRun) {
        widget.onResult(result["message"]?.toString() ?? "Done.");
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => isBusy = false);
      widget.onResult(e.toString().replaceFirst("Exception: ", ""), error: true);
    }
  }

  Future<void> _confirm() async {
    final detail = List<dynamic>.from(preview?["detail"] ?? []);

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Return unused tokens?"),
        content: Text(
          "This credits tokens back to ${detail.length} student(s) for $_label.\n\n"
          "It can only be done once per month.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Return tokens"),
          ),
        ],
      ),
    );

    if (ok == true) await _run(dryRun: false);
  }

  @override
  Widget build(BuildContext context) {
    final detail = List<dynamic>.from(preview?["detail"] ?? []);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: isBusy ? null : () => _shift(-1),
              ),
              Text(
                _label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: (isBusy || !_canGoForward) ? null : () => _shift(1),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: isBusy ? null : () => _run(dryRun: true),
              icon: const Icon(Icons.search),
              label: Text(isBusy ? "Checking..." : "Preview unused tokens"),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: preview == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      "Preview first to see who wasted tokens in $_label.\n\n"
                      "A month can only be settled after it has ended, and only once.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, height: 1.5),
                    ),
                  ),
                )
              : detail.isEmpty
                  ? Center(
                      child: Text(
                        "No unused tokens in $_label.",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    )
                  : ListView.builder(
                      itemCount: detail.length,
                      itemBuilder: (context, index) {
                        final row = detail[index];
                        final counts =
                            Map<String, dynamic>.from(row["counts"] ?? {});

                        final parts = _mealKeys
                            .where((m) => (counts[m] ?? 0) > 0)
                            .map((m) => "${_mealLabels[m]} ${counts[m]}")
                            .join(" · ");

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.alert.withValues(alpha: 0.10),
                            child: Text(
                              "${row["total"]}",
                              style: TextStyle(
                                color: AppTheme.alert,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(row["fullName"]?.toString() ?? "—"),
                          subtitle: Text(
                            "${row["rollNumber"]}  ·  $parts",
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        );
                      },
                    ),
        ),
        if (preview != null && detail.isNotEmpty)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: isBusy ? null : _confirm,
                  icon: const Icon(Icons.undo),
                  label: Text("Return tokens to ${detail.length} student(s)"),
                ),
              ),
            ),
          ),
      ],
    );
  }
}