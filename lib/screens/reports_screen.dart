import 'dart:convert';

import 'package:flutter/material.dart';
// Routed through api_client so a 401 clears the session.
import '../services/api_client.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../constants/api_constants.dart';
import '../theme.dart';

/// Every report, viewable on screen and downloadable as .xlsx.
///
///   students        full student list + current wallet balances
///   daily           per-student meal status for a day
///   redemptions     every scan on a day, with token numbers
///   allocations     who received tokens in a given week, and from whom
///   monthly-unused  tokens wasted per student in a month
class ReportsScreen extends StatefulWidget {
  final String token;

  const ReportsScreen({
    super.key,
    required this.token,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

enum _Period { none, day, week, month }

class _ReportSpec {
  final String type;
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final _Period period;

  const _ReportSpec({
    required this.type,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    required this.period,
  });
}

const List<_ReportSpec> _reports = [
  _ReportSpec(
    type: "students",
    label: "Student Details",
    description: "Every student with contact details and tokens left",
    icon: Icons.groups,
    color: Colors.indigo,
    period: _Period.none,
  ),
  _ReportSpec(
    type: "daily",
    label: "Daily Meal Report",
    description: "Who booked, collected, or skipped each meal",
    icon: Icons.today,
    color: Colors.teal,
    period: _Period.day,
  ),
  _ReportSpec(
    type: "redemptions",
    label: "Redemption Report",
    description: "Every scan with its token number and time",
    icon: Icons.qr_code_scanner,
    color: Colors.green,
    period: _Period.day,
  ),
  _ReportSpec(
    type: "allocations",
    label: "Weekly Token Allocation",
    description: "Tokens issued that week, and by which admin",
    icon: Icons.add_circle_outline,
    color: AppTheme.steel,
    period: _Period.week,
  ),
  _ReportSpec(
    type: "monthly-unused",
    label: "Monthly Unused Tokens",
    description: "Tokens spent on meals nobody collected",
    icon: Icons.error_outline,
    color: Colors.red,
    period: _Period.month,
  ),
];

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
        centerTitle: true,
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "Tap to view on screen, or download as Excel.",
            style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
          ),
          const SizedBox(height: 14),
          ..._reports.map(
            (spec) => Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportViewScreen(
                        token: widget.token,
                        spec: spec,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: spec.color.withValues(alpha: 0.14),
                        child: Icon(spec.icon, color: spec.color),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              spec.label,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              spec.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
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

// ====================================================================
// ONE REPORT
// ====================================================================

class ReportViewScreen extends StatefulWidget {
  final String token;
  final _ReportSpec spec;

  const ReportViewScreen({
    super.key,
    required this.token,
    required this.spec,
  });

  @override
  State<ReportViewScreen> createState() => _ReportViewScreenState();
}

class _ReportViewScreenState extends State<ReportViewScreen> {
  bool isLoading = true;
  String? errorMessage;

  List<dynamic> columns = [];
  List<dynamic> rows = [];
  String subtitle = "";

  DateTime anchor = DateTime.now();

  static const List<String> _monthNames = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Query string for the current period selection.
  String get _query {
    switch (widget.spec.period) {
      case _Period.day:
        return "date=${_ymd(anchor)}";
      case _Period.week:
        // Backend wants the Sunday of that week.
        final sunday = anchor.subtract(
          Duration(days: anchor.weekday % 7),
        );
        return "weekOf=${_ymd(sunday)}";
      case _Period.month:
        return "month=${anchor.year}-${_two(anchor.month)}";
      case _Period.none:
        return "";
    }
  }

  String _two(int value) => value.toString().padLeft(2, "0");

  String _ymd(DateTime date) =>
      "${date.year}-${_two(date.month)}-${_two(date.day)}";

  String get _periodLabel {
    switch (widget.spec.period) {
      case _Period.day:
        return "${_two(anchor.day)}/${_two(anchor.month)}/${anchor.year}";
      case _Period.week:
        final sunday = anchor.subtract(Duration(days: anchor.weekday % 7));
        return "Week of ${_two(sunday.day)}/${_two(sunday.month)}";
      case _Period.month:
        return "${_monthNames[anchor.month - 1]} ${anchor.year}";
      case _Period.none:
        return "";
    }
  }

  void _shift(int direction) {
    setState(() {
      switch (widget.spec.period) {
        case _Period.day:
          anchor = anchor.add(Duration(days: direction));
          break;
        case _Period.week:
          anchor = anchor.add(Duration(days: 7 * direction));
          break;
        case _Period.month:
          anchor = DateTime(anchor.year, anchor.month + direction, 1);
          break;
        case _Period.none:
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
      final url =
          "${ApiConstants.baseUrl}/reports/${widget.spec.type}?$_query";

      final response = await http.get(
        Uri.parse(url),
        headers: {"Authorization": "Bearer ${widget.token}"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw Exception(data["message"] ?? "Failed to load report");
      }

      if (!mounted) return;

      setState(() {
        columns = List<dynamic>.from(data["columns"] ?? []);
        rows = List<dynamic>.from(data["rows"] ?? []);
        subtitle = data["subtitle"]?.toString() ?? "";
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  Future<void> _download() async {
    // The token goes in the query string because a browser download
    // cannot carry an Authorization header.
    final url = "${ApiConstants.baseUrl}/reports/${widget.spec.type}/excel"
        "?$_query${_query.isEmpty ? "" : "&"}token=${widget.token}";

    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not start the download")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.spec.label),
        centerTitle: true,
        backgroundColor: AppTheme.canvas,
        foregroundColor: AppTheme.ink,
        actions: [
          IconButton(
            tooltip: "Download Excel",
            icon: const Icon(Icons.download),
            onPressed: rows.isEmpty ? null : _download,
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.spec.period != _Period.none)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              elevation: 2,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: isLoading ? null : () => _shift(-1),
                  ),
                  Text(
                    _periodLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: isLoading ? null : () => _shift(1),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                Text(
                  isLoading ? "Loading..." : "${rows.length} row(s)",
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
                const Spacer(),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.cloud_off,
                                  color: Colors.red.shade700, size: 40),
                              const SizedBox(height: 12),
                              Text(errorMessage!, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _load,
                                child: const Text("Retry"),
                              ),
                            ],
                          ),
                        ),
                      )
                    : rows.isEmpty
                        ? Center(
                            child: Text(
                              "Nothing to show for this period.",
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(
                                  widget.spec.color.withValues(alpha: 0.08),
                                ),
                                columns: columns
                                    .map(
                                      (column) => DataColumn(
                                        label: Text(
                                          column["header"]?.toString() ?? "",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                rows: rows
                                    .map(
                                      (row) => DataRow(
                                        cells: columns
                                            .map(
                                              (column) => DataCell(
                                                Text(
                                                  "${row[column["key"]] ?? "-"}",
                                                  style: const TextStyle(
                                                      fontSize: 13),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: rows.isEmpty ? null : _download,
                  icon: const Icon(Icons.download),
                  label: const Text("Download Excel (.xlsx)"),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}