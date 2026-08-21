import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_scanner_overlay/qr_scanner_overlay.dart';


import '../services/meal_service.dart';

class QRScannerScreen extends StatefulWidget {
  final String token;
  final String mealType;

  const QRScannerScreen({
    super.key,
    required this.token,
    required this.mealType,
  });

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool scanned = false;
  bool loading = false;

  final MobileScannerController _scannerController =
      MobileScannerController();

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("✅ Success"),
        content: const Text("Meal redeemed successfully."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("❌ Redemption Failed"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              scanned = false;

              await _scannerController.start();

              if (!mounted) return;

              setState(() {});
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text("Scan ${widget.mealType} QR"),
      ),
      body: Stack(
        children: [

          MobileScanner(
            controller: _scannerController,
            onDetect: (capture) async {
              if (scanned || loading) return;

              final barcode = capture.barcodes.first;

              if (barcode.rawValue == null) return;

              scanned = true;
              loading = true;

              await _scannerController.stop();

              if (!mounted) return;

              setState(() {});

              final result = await MealService.redeemMeal(
                token: widget.token,
                mealName: widget.mealType.toUpperCase(),
                qrToken: barcode.rawValue!,
              );

              if (!mounted) return;

              setState(() {
                loading = false;
              });

              if (result["success"]) {
                _showSuccessDialog();
              } else {
                _showErrorDialog(result["message"]);
              }
            },
          ),

          QRScannerOverlay(
            overlayColor: Colors.black54,
            borderColor: Colors.white,
            borderStrokeWidth: 5,
            borderRadius: 22,
            scanAreaWidth: 270,
            scanAreaHeight: 270,
          ),

          Positioned(
            top: 70,
            left: 20,
            right: 20,
            child: Column(
              children: const [

                CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xCC222222),
                  child: Icon(
                    Icons.qr_code_2,
                    color: Colors.white,
                    size: 34,
                  ),
                ),

                SizedBox(height: 18),

                Text(
                  "Scan the QR code displayed by the mess administrator",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 45,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [

                  Icon(
                    Icons.center_focus_strong,
                    color: Colors.green,
                  ),

                  SizedBox(width: 14),

                  Expanded(
                    child: Text(
                      "Point your camera at the meal QR code",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (loading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}