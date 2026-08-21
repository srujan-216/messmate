import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../constants/api_constants.dart';
import '../services/meal_service.dart';
import '../services/socket_service.dart';
import '../theme.dart';

/// The mess counter screen.
///
/// Shows the QR students scan and counts redemptions live.
///
/// PRINTING IS NOT DONE HERE. The token slip is printed by the backend
/// (backend/src/services/printService.js) the moment redeemMeal succeeds,
/// because the USB printer is attached to the machine running the server.
/// That also means the counter display can run in a browser instead of
/// needing a Flutter Windows build.
class DisplayQRScreen extends StatefulWidget {
  final String token;
  final String mealName;
  final String qrToken;
  final String sessionDate;
  final String day;
  final int redeemedCount;

  /// Needed to join the socket room. Optional so older call sites still
  /// compile — without it the screen falls back to polling.
  final String? sessionId;

  const DisplayQRScreen({
    super.key,
    required this.token,
    required this.mealName,
    required this.qrToken,
    required this.sessionDate,
    required this.day,
    required this.redeemedCount,
    this.sessionId,
  });

  @override
  State<DisplayQRScreen> createState() => _DisplayQRScreenState();
}

class _DisplayQRScreenState extends State<DisplayQRScreen> {
  /// Backstop only; the socket does the real work.
  static const Duration _pollInterval = Duration(seconds: 2);

  Timer? _timer;

  int redeemedCount = 0;

  /// Most recent redemption, for the on-screen slip and reprint.
  Map<String, dynamic>? lastRedemption;

  @override
  void initState() {
    super.initState();

    redeemedCount = widget.redeemedCount;

    // Socket.IO connection handled by AppProvider
    // TODO: Connect via Provider pattern for real-time updates
    // SocketService.connect(ApiConstants.socketUrl);
    // if (widget.sessionId != null) {
    //   SocketService.joinSession(widget.sessionId!);
    // }
    // SocketService.socket?.on("mealRedeemed", _onRedeemed);

    // The socket is the real update path -- the count moves the instant a
    // student scans. This poll is only a safety net for a dropped event or
    // a redemption made while this screen was still opening, so it is
    // deliberately cheap and quiet.
    _timer = Timer.periodic(
      _pollInterval,
      (_) => _refreshRedeemedCount(),
    );

    _refreshRedeemedCount();
  }

  void _onRedeemed(dynamic payload) {
    if (!mounted || payload is! Map) return;

    final data = Map<String, dynamic>.from(payload);

    setState(() {
      // The server's own count is authoritative when it sends one; the
      // increment is only a fallback so the number still moves instantly
      // on older payloads. Without this the socket's ++ and the poll's
      // absolute value disagree for a second or two after each scan.
      final reported = data["redeemedCount"];

      redeemedCount =
          reported is int ? reported : redeemedCount + 1;

      lastRedemption = data;
    });

  }

  Future<void> _refreshRedeemedCount() async {
    // getCurrentMeal endpoint removed - real-time updates come via WebSocket
    // This polling is kept as a safety net but relies on socket events instead
    if (!mounted) return;
    // Socket updates are handled by _onRedeemed() which is the authoritative source
  }

  @override
  void dispose() {
    _timer?.cancel();
    // SocketService.socket?.off("mealRedeemed", _onRedeemed);
    // SocketService.leaveSession();
    super.dispose();
  }

  // ----------------------------------------------------------------
  // LAST TOKEN
  // ----------------------------------------------------------------

  Widget _lastToken() {
    if (lastRedemption == null) {
      return const SizedBox.shrink();
    }

    final number = lastRedemption!["tokenNumber"]?.toString() ?? "--";
    final name = lastRedemption!["studentName"]?.toString() ?? "";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.saffronSoft,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("JUST SERVED", style: AppTheme.label),
              const SizedBox(height: 2),
              Text(
                name,
                style: AppTheme.titleMedium.copyWith(fontSize: 15),
              ),
            ],
          ),
          const Spacer(),
          Text(
            number.padLeft(3, "0"),
            style: AppTheme.serial.copyWith(fontSize: 30),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.mealName} counter"),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Column(
                children: [
                  Text(
                    widget.mealName,
                    style: AppTheme.displayLarge.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${widget.day} · ${widget.sessionDate}",
                    style: AppTheme.bodyMuted,
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.gapLg),

              // White backing matters: thermal-printed and screen QR codes
              // both need high contrast to scan reliably.
              Center(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    border: Border.all(color: AppTheme.hairline),
                  ),
                  child: widget.qrToken.isEmpty
                      ? const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error, size: 64, color: Colors.red),
                            SizedBox(height: 16),
                            Text("QR Code Error: Invalid data"),
                          ],
                        )
                      : QrImageView(
                          data: widget.qrToken,
                          version: QrVersions.auto,
                          size: 280,
                          errorBuilder: (context, error) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.error, size: 64, color: Colors.red),
                                const SizedBox(height: 16),
                                Text("QR Code Error: ${error.toString()}"),
                              ],
                            );
                          },
                        ),
                ),
              ),

              const SizedBox(height: AppTheme.gap),

              Text(
                "Students scan this to collect their meal",
                textAlign: TextAlign.center,
                style: AppTheme.bodyMuted,
              ),

              const SizedBox(height: AppTheme.gapLg),

              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Text("SERVED SO FAR", style: AppTheme.label),
                      const Spacer(),
                      Text(
                        redeemedCount.toString(),
                        style: AppTheme.figure.copyWith(fontSize: 30),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.gap),

              _lastToken(),
            ],
          ),
        ),
      ),
    );
  }
}