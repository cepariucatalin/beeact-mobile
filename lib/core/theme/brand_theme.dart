import 'package:flutter/material.dart';

class BrandTheme {
  static const Color night = Color(0xFF07111A);
  static const Color panel = Color(0xFF101D29);
  static const Color panelSoft = Color(0xFF162737);
  static const Color lime = Color(0xFFD6FF43);
  static const Color mint = Color(0xFF68F7B1);
  static const Color cyan = Color(0xFF35D6FF);
  static const Color text = Color(0xFFF3FFF8);
  static const Color muted = Color(0xFFA9C3C7);
  static const Color warning = Color(0xFFFFC857);

  static ThemeData theme() {
    const colorScheme = ColorScheme.dark(
      primary: mint,
      secondary: cyan,
      surface: panel,
      error: Color(0xFFFF6B6B),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: night,
      cardTheme: CardThemeData(
        color: panel.withValues(alpha: 0.88),
        elevation: 14,
        shadowColor: cyan.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: text,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(color: muted),
        floatingLabelStyle: const TextStyle(color: mint),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: cyan.withValues(alpha: 0.35)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: mint, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: mint,
          foregroundColor: night,
          minimumSize: const Size.fromHeight(58),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cyan,
          side: BorderSide(color: cyan.withValues(alpha: 0.6)),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cyan.withValues(alpha: 0.12),
        labelStyle: const TextStyle(color: text),
        side: BorderSide(color: cyan.withValues(alpha: 0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: text,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: text,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: text,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: text,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: muted,
          fontSize: 15,
          height: 1.4,
        ),
      ),
      iconTheme: const IconThemeData(color: cyan),
    );
  }
}
