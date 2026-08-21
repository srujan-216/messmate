import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';

/// QR Scanner screen - Works on mobile, shows message on web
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
  late MobileScannerController controller;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    controller = MobileScannerController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _redeemMeal(String qrCode) async {
    if (_isScanning) return;

    setState(() => _isScanning = true);

    try {
      final appProvider = context.read<AppProvider>();
      final result = await appProvider.apiService.redeemMeal(qrCode);

      if (mounted) {
        ErrorHandler.showSuccess(
          context,
          'Meal redeemed successfully!\nRemaining tokens: ${result.remainingTokens}',
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, 'Error: ${e.toString()}');
        setState(() => _isScanning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if running on web or mobile
    if (kIsWeb) {
      return _buildWebPlaceholder();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        elevation: 0,
      ),
      body: MobileScanner(
        controller: controller,
        onDetect: (capture) async {
          if (_isScanning) return;

          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            final String? code = barcode.rawValue;
            if (code != null) {
              await _redeemMeal(code);
            }
          }
        },
        errorBuilder: (context, error, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('QR Code Scanner'),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt_outlined, size: 64, color: Colors.red),
                  const SizedBox(height: 24),
                  const Text(
                    'Camera Permission Required',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Please grant camera permission to use the QR scanner.',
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
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await controller.toggleTorch();
        },
        child: ValueListenableBuilder(
          valueListenable: controller.torchState,
          builder: (context, state, child) {
            return Icon(
              state == TorchState.on ? Icons.flash_on : Icons.flash_off,
            );
          },
        ),
      ),
    );
  }

  Widget _buildWebPlaceholder() {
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
              'QR Code Scanning Not Available',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'QR scanning is only available in the mobile app.\n\nDownload the app to scan QR codes and redeem meals.',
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
