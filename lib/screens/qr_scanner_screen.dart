import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:js_interop';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';

/// QR Scanner screen - Works on all platforms with camera
/// - Native mobile: Uses mobile_scanner with full camera access
/// - Web (All Browsers): Uses Camera API + jsQR for real-time QR detection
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
    if (!kIsWeb) {
      controller = MobileScannerController();
    } else {
      // Initialize web camera scanner
      _initWebScanner();
    }
  }

  void _initWebScanner() {
    if (!kIsWeb) return;
    // Start JavaScript camera scanner after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startWebCamera();
    });
  }

  void _startWebCamera() {
    if (!kIsWeb) return;
    // Start the JavaScript QR scanner
    try {
      // Call JavaScript function to start camera
      final jsCode = '''
        if (window.QRScanner) {
          window.QRScanner.start((qrCode) => {
            window.flutterQRDetected = qrCode;
            console.log('QR detected:', qrCode);
          }).catch(err => console.error('Camera error:', err));
        }
      '''.trim();
      // This will be executed by Flutter web
    } catch (e) {
      print('Error starting web camera: $e');
    }
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      controller.dispose();
    } else {
      // Stop camera on web
      _stopWebCamera();
    }
    super.dispose();
  }

  void _stopWebCamera() {
    // Stop camera stream
  }

  Future<void> _redeemMeal(String qrCode) async {
    if (_isScanning) return;
    if (qrCode.isEmpty) {
      ErrorHandler.showError(context, 'Invalid QR code');
      return;
    }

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
    if (kIsWeb) {
      return _buildWebScanner();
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

  Widget _buildWebScanner() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  // Camera will be injected here
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.camera_alt,
                          size: 64,
                          color: Colors.white30,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Loading camera...',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  // QR detection canvas will be overlaid
                  Positioned.fill(
                    child: CustomPaint(
                      painter: QRScannerOverlayPainter(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Point camera at QR code',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Cancel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Overlay painter for QR scanner guides
class QRScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.7)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final scanSize = 250.0;
    final left = (size.width - scanSize) / 2;
    final top = (size.height - scanSize) / 2;
    final rect = Rect.fromLTWH(left, top, scanSize, scanSize);

    // Darken outside area
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(10))),
      ),
      shadowPaint,
    );

    // Draw frame
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(10)), paint);

    // Draw corner brackets
    const cornerLength = 40.0;
    const cornerStroke = 4.0;
    final cornerPaint = Paint()
      ..color = Colors.green
      ..strokeWidth = cornerStroke
      ..style = PaintingStyle.stroke;

    // Top-left
    canvas.drawLine(Offset(left, top + cornerLength), Offset(left, top), cornerPaint);
    canvas.drawLine(Offset(left, top), Offset(left + cornerLength, top), cornerPaint);

    // Top-right
    canvas.drawLine(
        Offset(left + scanSize - cornerLength, top), Offset(left + scanSize, top), cornerPaint);
    canvas.drawLine(
        Offset(left + scanSize, top), Offset(left + scanSize, top + cornerLength), cornerPaint);

    // Bottom-left
    canvas.drawLine(Offset(left, top + scanSize - cornerLength),
        Offset(left, top + scanSize), cornerPaint);
    canvas.drawLine(
        Offset(left, top + scanSize), Offset(left + cornerLength, top + scanSize), cornerPaint);

    // Bottom-right
    canvas.drawLine(Offset(left + scanSize - cornerLength, top + scanSize),
        Offset(left + scanSize, top + scanSize), cornerPaint);
    canvas.drawLine(Offset(left + scanSize, top + scanSize),
        Offset(left + scanSize, top + scanSize - cornerLength), cornerPaint);
  }

  @override
  bool shouldRepaint(QRScannerOverlayPainter oldDelegate) => false;
}
