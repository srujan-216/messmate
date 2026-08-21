import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// MessMate design system.
///
/// DIRECTION — steel & saffron
/// The ground is cool slate: the colour of a steel thali and a mess
/// counter. Calm at 7am, legible under bad hostel tube light.
///
/// Saffron has exactly ONE job: it marks a token, or a meal waiting to be
/// collected. Nothing else is allowed to be warm. So when a student opens
/// the app and sees orange, it always means "this is yours, go and get
/// it." Spending the accent on decoration would break that rule.
///
/// The signature is the paper chit the app replaces — a small slip with a
/// serial torn off at the counter. Token numbers are set in a monospace
/// face on a notched ticket card so they read as serials, not as text.
class AppTheme {
  // ----------------------------------------------------------------
  // PALETTE
  // ----------------------------------------------------------------

  /// Page ground. Cool, very slightly blue — not white, not cream.
  static const Color canvas = Color(0xFFF2F4F7);

  /// Cards and sheets.
  static const Color surface = Color(0xFFFFFFFF);

  /// Primary. Deep steel blue — the app's structural colour.
  static const Color steel = Color(0xFF2C3E50);

  /// Steel at low opacity, for fills behind icons.
  static const Color steelSoft = Color(0xFFE3E8EF);

  /// The accent. Reserved for tokens and collectable meals.
  static const Color saffron = Color(0xFFE8871E);

  /// Saffron wash, for chips and ticket backgrounds.
  static const Color saffronSoft = Color(0xFFFDF0DF);

  /// Confirmation — collected, saved, done.
  static const Color success = Color(0xFF2E7D5B);

  /// Missed meals, wasted tokens, destructive actions.
  static const Color alert = Color(0xFFC0392B);

  static const Color ink = Color(0xFF1A2027);
  static const Color inkMuted = Color(0xFF667085);
  static const Color hairline = Color(0xFFDCE1E8);

  // ----------------------------------------------------------------
  // TYPE
  // ----------------------------------------------------------------
  //
  // Two roles, not three. The display face is the platform sans, set
  // tight and heavy for headings. The utility face is monospace, used
  // ONLY for token numbers and counts — anywhere a figure needs to read
  // as a serial rather than as prose.

  static const String mono = "monospace";

  static const TextStyle displayLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    height: 1.15,
    color: ink,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: ink,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: ink,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    height: 1.45,
    color: ink,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: 14,
    height: 1.45,
    color: inkMuted,
  );

  /// Small uppercase label. Used for section eyebrows and stat captions.
  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    color: inkMuted,
  );

  /// A token number. Monospace, tight, saffron.
  static const TextStyle serial = TextStyle(
    fontFamily: mono,
    fontSize: 34,
    fontWeight: FontWeight.bold,
    letterSpacing: -1,
    color: saffron,
    height: 1.1,
  );

  /// A count in a stat row. Monospace so columns align.
  static const TextStyle figure = TextStyle(
    fontFamily: mono,
    fontSize: 19,
    fontWeight: FontWeight.bold,
    color: ink,
    height: 1.1,
  );

  // ----------------------------------------------------------------
  // SPACING + SHAPE
  // ----------------------------------------------------------------

  static const double gapXs = 4;
  static const double gapSm = 8;
  static const double gap = 16;
  static const double gapLg = 24;
  static const double gapXl = 32;

  static const double radius = 14;
  static const double radiusSm = 10;

  static BorderRadius get cardRadius => BorderRadius.circular(radius);

  // ----------------------------------------------------------------
  // THEME
  // ----------------------------------------------------------------

  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: steel,
      primary: steel,
      secondary: saffron,
      surface: surface,
      error: alert,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,

      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: titleLarge,
        iconTheme: IconThemeData(color: ink),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: hairline),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: hairline,
        thickness: 1,
        space: 1,
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: steel,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: steel,
          side: const BorderSide(color: hairline),
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: steel),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: steel, width: 1.6),
        ),
        labelStyle: const TextStyle(color: inkMuted),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? saffron
              : Colors.transparent,
        ),
        side: const BorderSide(color: inkMuted, width: 1.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: steelSoft,
        elevation: 0,
        height: 66,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),

      tabBarTheme: const TabBarThemeData(
        labelColor: ink,
        unselectedLabelColor: inkMuted,
        indicatorColor: saffron,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
        ),
      ),

      listTileTheme: const ListTileThemeData(
        iconColor: inkMuted,
        titleTextStyle: titleMedium,
        subtitleTextStyle: bodyMuted,
      ),
    );
  }
}
