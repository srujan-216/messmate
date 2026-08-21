import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/booking_service.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';

/// Book tomorrow's meals.
///
/// Ticking a box spends one inactive token from the wallet (7 -> 6).
/// Un-ticking it before 22:30 IST puts the token back. After the cut-off
/// the screen goes read-only and the student has to see the admin.
class BookMealsScreen extends StatefulWidget {
  final String token;

  const BookMealsScreen({
    super.key,
    required this.token,
  });

  @override
  State<BookMealsScreen> createState() => _BookMealsScreenState();
}

class _MealSpec {
  final String key; // breakfast | lunch | snacks | dinner
  final String label;
  final String emoji;
  final String walletKey;

  const _MealSpec(this.key, this.label, this.emoji, this.walletKey);
}

const List<_MealSpec> _meals = [
  _MealSpec("breakfast", "Breakfast", "🍳", "breakfastTokens"),
  _MealSpec("lunch", "Lunch", "🍛", "lunchTokens"),
  _MealSpec("snacks", "Snacks", "🥪", "snacksTokens"),
  _MealSpec("dinner", "Dinner", "🍽", "dinnerTokens"),
];

class _BookMealsScreenState extends State<BookMealsScreen> {
  bool isLoading = true;
  bool isSaving = false;

  bool bookingOpen = false;
  String bookingDate = "";
  String cutoff = "10:30 PM";

  /// What the server currently has saved.
  Map<String, bool> saved = {};

  /// What the student has ticked on screen.
  Map<String, bool> selected = {};

  Map<String, dynamic> wallet = {};

  /// Meals the server said were short, so we can highlight them.
  Set<String> shortMeals = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);

    try {
      final data = await BookingService.getTomorrow(widget.token);

      if (!mounted) return;

      final booking = data["booking"];

      final next = <String, bool>{};
      for (final meal in _meals) {
        next[meal.key] =
            booking == null ? false : (booking[meal.key] ?? false) == true;
      }

      setState(() {
        bookingDate = data["bookingDate"] ?? "";
        bookingOpen = data["bookingOpen"] == true;
        cutoff = data["cutoff"] ?? "22:30 IST";
        wallet = Map<String, dynamic>.from(data["wallet"] ?? {});
        saved = next;
        selected = Map<String, bool>.from(next);
        shortMeals = {};
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ErrorHandler.showError(context, e);
    }
  }

  /// Inactive tokens available for a meal.
  int _tokensFor(String walletKey) => (wallet[walletKey] ?? 0) as int;

  /// Meals being newly booked -- each costs one token.
  List<String> get _activating => _meals
      .where((m) => selected[m.key] == true && saved[m.key] != true)
      .map((m) => m.key)
      .toList();

  /// Meals being cancelled -- each returns one token.
  List<String> get _releasing => _meals
      .where((m) => selected[m.key] != true && saved[m.key] == true)
      .map((m) => m.key)
      .toList();

  bool get _hasChanges => _activating.isNotEmpty || _releasing.isNotEmpty;

  /// A box can be ticked only if it is already booked (so un-ticking is
  /// always allowed) or there is at least one inactive token left.
  bool _canSelect(_MealSpec meal) {
    if (saved[meal.key] == true) return true;
    return _tokensFor(meal.walletKey) > 0;
  }

  Future<void> _save() async {
    setState(() {
      isSaving = true;
      shortMeals = {};
    });

    try {
      final data = await BookingService.save(
        token: widget.token,
        breakfast: selected["breakfast"] ?? false,
        lunch: selected["lunch"] ?? false,
        snacks: selected["snacks"] ?? false,
        dinner: selected["dinner"] ?? false,
      );

      if (!mounted) return;

      setState(() {
        wallet = Map<String, dynamic>.from(data["wallet"] ?? wallet);
        saved = Map<String, bool>.from(selected);
        isSaving = false;
      });

      ErrorHandler.showSuccess(context, "Booking saved");
    } on InsufficientTokensException catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
        shortMeals = e.short.toSet();
      });

      ErrorHandler.showError(context, e.message);
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ErrorHandler.showError(context, e);
    }
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------

  Widget _header() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: (bookingOpen ? Colors.green : Colors.red)
                  .withValues(alpha: 0.15),
              child: Icon(
                bookingOpen ? Icons.event_available : Icons.lock_clock,
                color: bookingOpen ? Colors.green : Colors.red,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Booking for",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bookingDate,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _closedBanner() {
    return Card(
      elevation: 0,
      color: Colors.red.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.red.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.red.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Booking closed at $cutoff. To eat tomorrow, contact the mess admin and ask them to approve your meal.",
                style: TextStyle(
                  color: Colors.red.shade900,
                  fontSize: 14.5,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _openBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Icon(Icons.schedule, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Booking closes at $cutoff. Ticking a meal uses one token.",
              style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mealTile(_MealSpec meal) {
    final isSelected = selected[meal.key] == true;
    final wasSaved = saved[meal.key] == true;
    final tokens = _tokensFor(meal.walletKey);
    final enabled = bookingOpen && !isSaving && _canSelect(meal);
    final isShort = shortMeals.contains(meal.key);

    final noTokens = !wasSaved && tokens == 0;

    return Card(
      elevation: isSelected ? 3 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isShort
              ? Colors.red
              : isSelected
                  ? Colors.green
                  : Colors.transparent,
          width: isShort || isSelected ? 1.6 : 0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: enabled
            ? () => setState(() {
                  selected[meal.key] = !isSelected;
                  shortMeals.remove(meal.key);
                })
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Opacity(
                opacity: enabled ? 1 : 0.4,
                child: Text(meal.emoji, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.label,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: enabled ? null : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      noTokens
                          ? "No tokens left"
                          : "$tokens token${tokens == 1 ? "" : "s"} available",
                      style: TextStyle(
                        fontSize: 13,
                        color: noTokens
                            ? Colors.red.shade700
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: isSelected,
                onChanged: enabled
                    ? (value) => setState(() {
                          selected[meal.key] = value ?? false;
                          shortMeals.remove(meal.key);
                        })
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _changeSummary() {
    if (!_hasChanges) return const SizedBox.shrink();

    final parts = <String>[];

    if (_activating.isNotEmpty) {
      parts.add("−${_activating.length} token${_activating.length == 1 ? "" : "s"}");
    }
    if (_releasing.isNotEmpty) {
      parts.add("+${_releasing.length} back");
    }

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.swap_horiz, color: Colors.blue.shade700, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Unsaved changes: ${parts.join(", ")}",
              style: TextStyle(
                color: Colors.blue.shade900,
                fontWeight: FontWeight.w600,
                fontSize: 14.5,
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
        title: const Text("Book Meals"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _header(),
                  const SizedBox(height: 14),
                  if (bookingOpen) _openBanner() else _closedBanner(),
                  const SizedBox(height: 14),
                  ..._meals.map(
                    (meal) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _mealTile(meal),
                    ),
                  ),
                  _changeSummary(),
                  const SizedBox(height: 90),
                ],
              ),
            ),
      bottomNavigationBar: (isLoading || !bookingOpen)
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: (_hasChanges && !isSaving) ? _save : null,
                    icon: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      isSaving ? "Saving..." : "Save Booking",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
