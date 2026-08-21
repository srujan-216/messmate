import 'package:flutter/material.dart';

import '../theme.dart';

// ====================================================================
// THE CHIT — signature element
//
// A paper mess token: a slip with a serial on it, torn off at the
// counter. The notches on either side and the perforated dashed line
// are the whole idea of the app rendered as a shape.
//
// Used for a redeemed token number, and nowhere else. If it appears in
// two places it stops being a signature.
// ====================================================================

class TokenChit extends StatelessWidget {
  final String mealName;
  final int tokenNumber;
  final String? studentName;
  final String? timestamp;

  const TokenChit({
    super.key,
    required this.mealName,
    required this.tokenNumber,
    this.studentName,
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ChitPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("MESSMATE", style: AppTheme.label),
            const SizedBox(height: 2),
            Text(
              "${mealName.toUpperCase()} TOKEN",
              style: AppTheme.label.copyWith(color: AppTheme.ink),
            ),

            const SizedBox(height: 14),

            // The perforation.
            const _Perforation(),

            const SizedBox(height: 16),

            Text(
              tokenNumber.toString().padLeft(3, "0"),
              style: AppTheme.serial.copyWith(fontSize: 52),
            ),

            if (studentName != null) ...[
              const SizedBox(height: 12),
              Text(
                studentName!,
                style: AppTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],

            if (timestamp != null) ...[
              const SizedBox(height: 4),
              Text(timestamp!, style: AppTheme.bodyMuted),
            ],
          ],
        ),
      ),
    );
  }
}

class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dash = 5.0;
        const gap = 4.0;
        final count = (constraints.maxWidth / (dash + gap)).floor();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: dash,
              height: 1.4,
              color: AppTheme.hairline,
            ),
          ),
        );
      },
    );
  }
}

/// Ticket outline: rounded rectangle with a notch bitten out of each
/// side, where a real chit would be torn.
class _ChitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const notchRadius = 11.0;
    final notchY = size.height * 0.34;

    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(AppTheme.radius),
        ),
      );

    final leftNotch = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(0, notchY), radius: notchRadius),
      );

    final rightNotch = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width, notchY),
          radius: notchRadius,
        ),
      );

    final shape = Path.combine(
      PathOperation.difference,
      Path.combine(PathOperation.difference, body, leftNotch),
      rightNotch,
    );

    canvas.drawPath(shape, Paint()..color = AppTheme.saffronSoft);

    canvas.drawPath(
      shape,
      Paint()
        ..color = AppTheme.saffron.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ====================================================================
// SECTION HEADER
//
// An eyebrow label above a title. The eyebrow carries the category, so
// the title itself can stay short.
// ====================================================================

class SectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.gap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow.toUpperCase(), style: AppTheme.label),
                const SizedBox(height: 3),
                Text(title, style: AppTheme.titleLarge),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ====================================================================
// STAT
//
// A figure with a caption. Monospace so columns line up down the page.
// ====================================================================

class StatFigure extends StatelessWidget {
  final String value;
  final String caption;
  final Color? color;

  const StatFigure({
    super.key,
    required this.value,
    required this.caption,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTheme.figure.copyWith(color: color ?? AppTheme.ink),
        ),
        const SizedBox(height: 3),
        Text(caption, style: AppTheme.label.copyWith(letterSpacing: 0.4)),
      ],
    );
  }
}

// ====================================================================
// STATE SCREENS
//
// An empty screen is an invitation to act, not an apology. An error
// says what happened and what to do next.
// ====================================================================

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? detail;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.detail,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.gapXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: AppTheme.steelSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.inkMuted, size: 26),
            ),
            const SizedBox(height: AppTheme.gap),
            Text(
              title,
              style: AppTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (detail != null) ...[
              const SizedBox(height: AppTheme.gapSm),
              Text(
                detail!,
                style: AppTheme.bodyMuted,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppTheme.gapLg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.gapXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, color: AppTheme.alert, size: 34),
            const SizedBox(height: AppTheme.gap),
            Text(
              message,
              style: AppTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.gap),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text("Try again"),
            ),
          ],
        ),
      ),
    );
  }
}

// ====================================================================
// STATUS PILL
//
// Meal status. Saffron means "collect this" and appears nowhere else.
// ====================================================================

class StatusPill extends StatelessWidget {
  final String status;

  const StatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;
    late final IconData icon;

    switch (status) {
      case "AVAILABLE":
        label = "Ready to collect";
        color = AppTheme.saffron;
        icon = Icons.local_activity_outlined;
        break;
      case "REDEEMED":
        label = "Collected";
        color = AppTheme.success;
        icon = Icons.check_circle_outline;
        break;
      case "UNUSED":
        label = "Missed";
        color = AppTheme.alert;
        icon = Icons.cancel_outlined;
        break;
      default:
        label = "Not booked";
        color = AppTheme.inkMuted;
        icon = Icons.remove_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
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
}

// ====================================================================
// ACTION CARD
//
// One row of the dashboard. Icon, name, one line on what it does.
// ====================================================================

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlight;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppTheme.cardRadius,
        side: BorderSide(
          color: highlight ? AppTheme.saffron : AppTheme.hairline,
          width: highlight ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: highlight
                      ? AppTheme.saffronSoft
                      : AppTheme.steelSoft,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Icon(
                  icon,
                  color: highlight ? AppTheme.saffron : AppTheme.steel,
                  size: 23,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTheme.bodyMuted),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.inkMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
