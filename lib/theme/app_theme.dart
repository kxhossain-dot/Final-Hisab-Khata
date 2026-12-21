import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color incomeGreen = Color(0xFF10B981);
  static const Color expenseRed = Color(0xFFF43F5E);
  static const Color payoutAmber = Color(0xFFF59E0B);
  static const Color billsCyan = Color(0xFF06B6D4);

  static const Map<String, Color> accents = {
    'emerald': Color(0xFF10B981),
    'blue': Color(0xFF3B82F6),
    'violet': Color(0xFF8B5CF6),
    'amber': Color(0xFFF59E0B),
  };

  static const Map<String, String> accentLabels = {
    'emerald': 'Emerald',
    'blue': 'Ocean Blue',
    'violet': 'Royal Violet',
    'amber': 'Amber Gold',
  };

  static ThemeData build({
    required String mode,
    required String accentKey,
    required Brightness brightness,
  }) {
    final seed = accents[accentKey] ?? accents['emerald']!;
    final isAmoled = mode == 'amoled' && brightness == Brightness.dark;
    final scaffoldBg = brightness == Brightness.light
        ? const Color(0xFFF1F5F9)
        : (isAmoled ? Colors.black : const Color(0xFF070B14));
    final cardBg = brightness == Brightness.light
        ? Colors.white
        : (isAmoled ? const Color(0xFF0E0E11) : const Color(0xFF111C33));

    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      surface: cardBg,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: brightness == Brightness.light
                ? Colors.black.withValues(alpha: 0.08)
                : Colors.white.withValues(alpha: 0.1),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: brightness == Brightness.light
            ? const Color(0xFFF8FAFC)
            : (isAmoled ? const Color(0xFF16161A) : const Color(0xFF0B1220)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: seed, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: brightness == Brightness.light
            ? Colors.white
            : (isAmoled ? Colors.black : const Color(0xFF0B1220)),
        indicatorColor: seed.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
