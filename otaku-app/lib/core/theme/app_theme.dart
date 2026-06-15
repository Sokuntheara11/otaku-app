import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized ThemeData for light + dark mode.
/// Purple-accented, glassmorphism-friendly palette inspired by Crunchyroll.
class AppTheme {
  static const Color primary = Color(0xFF8B5CF6);     // violet-500
  static const Color primaryGlow = Color(0xFFA78BFA); // violet-400
  static const Color accent = Color(0xFFEC4899);      // pink-500

  static ThemeData get light {
    const bg = Color(0xFFFAFAFE);
    const surface = Colors.white;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: accent,
        surface: surface,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
    );
  }

  static ThemeData get dark {
    const bg = Color(0xFF0B0816);
    const surface = Color(0xFF15101F);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    );
  }
}
