import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/app_provider.dart';
import '../services/error_handler.dart';
import '../services/permission_service.dart';

/// QR Scanner screen
/// - Mobile: Uses native camera with mobile_scanner
/// - Web: Shows manual QR code input (camera not reliably available)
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
  bool _isMobile = false;
  final TextEditingController _qrInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isMobile = !kIsWeb;

    if (_isMobile) {
      // Log permission info for debugging
      PermissionService.logPermissionDebugInfo();
      print("📱 Initializing mobile camera controller...");
      print("📱 Permission Status: ${PermissionService.getPermissionStatusDescription()}");

      try {
        controller = MobileScannerController(
          autoStart: true,
          returnImage: false,
        );
        print("✅ Mobile camera controller initialized successfully");
        print("📱 Camera will request permission when user opens scanner");
      } catch (e) {
        print("❌ Error initializing camera controller: $e");
        print("❌ Stack trace: ${StackTrace.current}");
        _isMobile = false;
      }
    } else {
      print("🌐 Web platform detected - using manual QR input form");
    }
  }

  @override
  void dispose() {
    if (_isMobile) {
      try {
        controller.dispose();
      } catch (e) {
        print("Error disposing camera: $e");
      }
    }
    _qrInputController.dispose();
    super.dispose();
  }

  Future<void> _redeemMeal(String qrCode) async {
    if (_isScanning) return;
    if (qrCode.isEmpty) {
      ErrorHandler.showError(context, 'Invalid QR code');
      return;
    }

    print("🔵 Attempting to redeem meal with QR: $qrCode");
    setState(() => _isScanning = true);

    try {
      final appProvider = context.read<AppProvider>();
      print("🔵 Calling redeemMeal API...");
      final result = await appProvider.apiService.redeemMeal(qrCode);

      print("🟢 Meal redeemed successfully! Remaining tokens: ${result.remainingTokens}");
      if (mounted) {
        ErrorHandler.showSuccess(
          context,
          'Meal redeemed successfully!\nRemaining tokens: ${result.remainingTokens}',
        );
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.pop(context, true);
          }
        });
      }
    } catch (e) {
      print("🔴 Redemption error: ${e.toString()}");
      if (mounted) {
        ErrorHandler.showError(context, 'Redemption failed: ${e.toString()}');
        setState(() => _isScanning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isMobile) {
      return _buildWebInputForm();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: () async {
              try {
                await controller.toggleTorch();
              } catch (e) {
                print("Error toggling torch: $e");
              }
            },
          ),
        ],
      ),
      body: MobileScanner(
        controller: controller,
        onDetect: (capture) async {
          if (_isScanning) return;

          final List<Barcode> barcodes = capture.barcodes;
          print("📱 Detected ${barcodes.length} barcode(s)");
          for (final barcode in barcodes) {
            final String? code = barcode.rawValue;
            print("📱 Barcode value: $code");
            if (code != null && code.isNotEmpty) {
              await _redeemMeal(code);
              break; // Process only first valid barcode
            }
          }
        },
        errorBuilder: (context, error, child) {
          print("❌ Scanner error: $error");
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
                    'Camera Error',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Error: ${error.toString()}\n\nPlease grant camera permission.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isMobile = false;
                      });
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Manual Input'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWebInputForm() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Icon(
                Icons.qr_code_2,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Scan QR Code',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Enter the QR code value from the meal session',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _qrInputController,
                decoration: InputDecoration(
                  labelText: 'QR Code Value',
                  hintText: 'Paste QR code here',
                  prefixIcon: const Icon(Icons.qr_code),
                  suffixIcon: _qrInputController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _qrInputController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    _redeemMeal(value);
                  }
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _qrInputController.text.isEmpty
                    ? null
                    : () => _redeemMeal(_qrInputController.text),
                icon: const Icon(Icons.check_circle),
                label: const Text('Redeem Meal'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Cancel'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: const Text(
                  '💡 Tip: Ask the counter staff for the QR code from the meal session. Enter it above to redeem your meal.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
        ),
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
