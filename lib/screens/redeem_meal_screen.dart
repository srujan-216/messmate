import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'qr_scanner_screen.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';

class RedeemMealScreen extends StatelessWidget {
  final String token;

  const RedeemMealScreen({
    super.key,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Redeem Meal"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select the meal you want to redeem",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 25),

            _mealCard(
              context,
              "Breakfast",
              "🍳",
            ),

            const SizedBox(height: 16),

            _mealCard(
              context,
              "Lunch",
              "🍛",
            ),

            const SizedBox(height: 16),

            _mealCard(
              context,
              "Snacks",
              "🥪",
            ),

            const SizedBox(height: 16),

            _mealCard(
              context,
              "Dinner",
              "🍽",
            ),
          ],
        ),
      ),
    );
  }

  Widget _mealCard(
    BuildContext context,
    String meal,
    String emoji,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QRScannerScreen(
                token: token,
                mealType: meal,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Text(
                emoji,
                style: const TextStyle(
                  fontSize: 32,
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Text(
                  meal,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
              ),
            ],
          ),
        ),
      ),
    );
  }
}