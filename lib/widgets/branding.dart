import 'package:flutter/material.dart';

import '../theme.dart';

/// College branding.
///
/// The logo is an asset, not a network image — the mess counter and the
/// hostel wifi are both unreliable, and a broken image box on the
/// dashboard looks worse than no logo at all.
///
/// SETUP
///   1. Save the college crest to  assets/images/college_logo.png
///   2. In pubspec.yaml, under `flutter:`
///        assets:
///          - assets/images/
///   3. flutter pub get
///
/// Use the OFFICIAL crest (the white-background one). The four-shape
/// alternative is the Joomla trademark with different wording underneath
/// — not usable on college work.
class CollegeHeader extends StatelessWidget {
  final String? subtitle;
  final double size;

  const CollegeHeader({
    super.key,
    this.subtitle,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // errorBuilder keeps the layout intact before the asset is added,
        // so nothing breaks between now and dropping the file in.
        Image.asset(
          "assets/images/college_logo.png",
          height: size,
          width: size,
          errorBuilder: (context, error, stack) => Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              color: AppTheme.steelSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.school_outlined,
              size: 22,
              color: AppTheme.steel,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "MVSR Engineering College",
                style: AppTheme.titleMedium.copyWith(fontSize: 14.5),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 1),
                Text(
                  subtitle!,
                  style: AppTheme.bodyMuted.copyWith(fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Credit line for the bottom of a screen.
///
/// Quiet on purpose — it should read as a signature on the work, not as
/// an advert competing with the content above it.
class AppCredit extends StatelessWidget {
  final bool showVersion;

  const AppCredit({
    super.key,
    this.showVersion = false,
  });

  /// Change this in one place and every screen follows.
  static const String developer = "Siddhartha Chiluveru";
  static const String version = "1.0.0";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 1,
            color: AppTheme.hairline,
          ),
          const SizedBox(height: 12),
          Text(
            "MESSMATE",
            style: AppTheme.label.copyWith(letterSpacing: 1.6),
          ),
          const SizedBox(height: 3),
          Text(
            "Built by $developer",
            style: AppTheme.bodyMuted.copyWith(fontSize: 12.5),
          ),
          if (showVersion) ...[
            const SizedBox(height: 2),
            Text(
              "v$version",
              style: AppTheme.label.copyWith(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}