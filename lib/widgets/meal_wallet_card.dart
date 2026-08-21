import 'package:flutter/material.dart';

/// Meal wallet + today at a glance.
///
/// The token count alone doesn't answer the question a student actually
/// has, which is "can I eat lunch today?" That depends on whether a token
/// has been ACTIVATED for today — a separate thing from how many are left
/// sitting in the wallet.
///
/// So each row shows both: the inactive count on the right, and today's
/// state as a coloured chip.
class MealWalletCard extends StatelessWidget {
  /// The full /api/wallet payload: { wallet, today, readyCount, tomorrow }
  final Map<String, dynamic>? wallet;

  const MealWalletCard({
    super.key,
    required this.wallet,
  });

  static const List<List<String>> _meals = [
    ["breakfast", "Breakfast", "🍳", "breakfastTokens"],
    ["lunch", "Lunch", "🍛", "lunchTokens"],
    ["snacks", "Snacks", "🥪", "snacksTokens"],
    ["dinner", "Dinner", "🍽", "dinnerTokens"],
  ];

  Widget _statusChip(String status) {
    late final String label;
    late final Color color;
    late final IconData icon;

    switch (status) {
      case "AVAILABLE":
        label = "Ready to collect";
        color = Colors.green;
        icon = Icons.check_circle_outline;
        break;
      case "REDEEMED":
        label = "Collected";
        color = Colors.blueGrey;
        icon = Icons.done_all;
        break;
      case "UNUSED":
        label = "Missed";
        color = Colors.red;
        icon = Icons.cancel_outlined;
        break;
      default:
        label = "Not booked";
        color = Colors.grey;
        icon = Icons.remove_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mealTile(String title, String emoji, int tokens, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                _statusChip(status),
              ],
            ),
          ),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: tokens > 0
                      ? Colors.green.shade100
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$tokens",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: tokens > 0
                        ? Colors.green.shade900
                        : Colors.grey.shade600,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "left",
                style: TextStyle(
                  fontSize: 10.5,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (wallet == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final tokens = Map<String, dynamic>.from(wallet!["wallet"] ?? {});
    final today = Map<String, dynamic>.from(wallet!["today"] ?? {});
    final tomorrow = Map<String, dynamic>.from(wallet!["tomorrow"] ?? {});

    final readyCount = (wallet!["readyCount"] ?? 0) as int;
    final tomorrowCount = (tomorrow["count"] ?? 0) as int;
    final bookingOpen = tomorrow["bookingOpen"] == true;

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: const Icon(
          Icons.account_balance_wallet,
          color: Colors.green,
        ),
        title: const Text(
          "Meal Wallet",
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          readyCount == 0
              ? "Nothing to collect today"
              : "$readyCount meal${readyCount == 1 ? "" : "s"} ready to collect today",
          style: TextStyle(
            fontSize: 13,
            color: readyCount > 0 ? Colors.green.shade800 : Colors.grey.shade600,
            fontWeight: readyCount > 0 ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        children: [
          ..._meals.map(
            (meal) => _mealTile(
              meal[1],
              meal[2],
              (tokens[meal[3]] ?? 0) as int,
              (today[meal[0]] ?? "NOT_AVAILABLE").toString(),
            ),
          ),
          const Divider(height: 20),
          Row(
            children: [
              Icon(
                bookingOpen ? Icons.event_available : Icons.lock_clock,
                size: 17,
                color: bookingOpen ? Colors.blue : Colors.grey,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  bookingOpen
                      ? "Tomorrow: $tomorrowCount meal${tomorrowCount == 1 ? "" : "s"} booked · closes ${tomorrow["cutoff"] ?? "10:30 PM"}"
                      : "Tomorrow: $tomorrowCount meal${tomorrowCount == 1 ? "" : "s"} booked · booking closed",
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}