import 'package:flutter/material.dart';

/// QR Scanner screen - Mobile/App only feature
/// On web, this feature is not available (no camera access in same way)
class QRScannerScreen extends StatefulWidget {
  final String token;
  final String mealType;

  const QRScannerScreen({
    super.key,
    required this.token,
    required this.mealType,
  });

  @override
  State<QRScannerScreenState> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Scanner'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code_2, size: 64, color: Colors.grey),
            const SizedBox(height: 24),
            const Text(
              'QR Code Scanning',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'This feature is only available in the mobile app.\n\nPlease use the mobile application to scan QR codes and redeem meals.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}
