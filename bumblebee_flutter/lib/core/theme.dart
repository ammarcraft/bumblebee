// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// BumbleBee dark-mode neo-tech design tokens and typography.
class BumbleBeeTheme {
  BumbleBeeTheme._();

  static const Color obsidian = Color(0xFF07090F);
  static const Color deepSpace = Color(0xFF0B101B);
  static const Color glassSurface = Color(0xCC111827);
  static const Color glassElevated = Color(0xE6161F33);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberBright = Color(0xFFFBBF24);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color violet = Color(0xFFA78BFA);
  static const Color emerald = Color(0xFF34D399);
  static const Color rose = Color(0xFFFB7185);
  static const Color sky = Color(0xFF38BDF8);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color borderSubtle = Color(0x1FFFFFFF);

  static const Map<String, Color> categoryColors = {
    'Projects': cyan,
    'Research': violet,
    'Ideas': amber,
    'Conversations': emerald,
    'Reflections': rose,
    'Knowledge Base': sky,
  };

  static ThemeData dark() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: obsidian,
      colorScheme: const ColorScheme.dark(
        primary: amber,
        onPrimary: obsidian,
        secondary: cyan,
        onSecondary: obsidian,
        surface: deepSpace,
        onSurface: textPrimary,
        error: rose,
      ),
      textTheme: baseTextTheme.copyWith(
        displaySmall: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: textPrimary,
        ),
        headlineSmall: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: textPrimary,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: textSecondary,
        ),
        labelLarge: GoogleFonts.jetBrainsMono(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x99090D16),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: amber, width: 1.5),
        ),
        labelStyle: GoogleFonts.plusJakartaSans(
          color: textSecondary,
          fontSize: 13,
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: textSecondary.withValues(alpha: 0.6),
          fontSize: 13,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: amber,
          foregroundColor: obsidian,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
