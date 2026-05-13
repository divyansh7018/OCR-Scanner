import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Common Colors
  static const Color accent = Color(0xFF38BDF8);
  static const Color success = Color(0xFF4ADE80);
  static const Color error = Color(0xFFEF4444);

  // Dark Scheme
  static const Color dBackground = Color(0xFF0F172A);
  static const Color dCardBg = Color(0xFF1E293B);
  static const Color dTextMain = Color(0xFFF1F5F9);
  static const Color dTextDim = Color(0xFF94A3B8);
  static const Color dBorder = Color(0xFF334155);

  // Light Scheme
  static const Color lBackground = Color(0xFFF8FAFC);
  static const Color lCardBg = Color(0xFFFFFFFF);
  static const Color lTextMain = Color(0xFF1E293B);
  static const Color lTextDim = Color(0xFF64748B);
  static const Color lBorder = Color(0xFFE2E8F0);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: dBackground,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        surface: dCardBg,
        onSurface: dTextMain,
        outline: dBorder,
        secondary: accent,
        error: error,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.inter(color: dTextMain, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.inter(color: dTextMain, fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.inter(color: dTextMain),
        bodyMedium: GoogleFonts.inter(color: dTextDim),
        labelLarge: GoogleFonts.inter(color: dTextDim, letterSpacing: 1.0, fontWeight: FontWeight.bold),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: dBackground,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: dTextMain,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: dTextMain),
      ),
      cardTheme: CardThemeData(
        color: dCardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: dBorder),
        ),
      ),
      elevatedButtonTheme: _elevatedButtonTheme(dBackground),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lBackground,
      colorScheme: const ColorScheme.light(
        primary: accent,
        surface: lCardBg,
        onSurface: lTextMain,
        outline: lBorder,
        secondary: accent,
        error: error,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
        displayLarge: GoogleFonts.inter(color: lTextMain, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.inter(color: lTextMain, fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.inter(color: lTextMain),
        bodyMedium: GoogleFonts.inter(color: lTextDim),
        labelLarge: GoogleFonts.inter(color: lTextDim, letterSpacing: 1.0, fontWeight: FontWeight.bold),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: lBackground,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: lTextMain,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: lTextMain),
      ),
      cardTheme: CardThemeData(
        color: lCardBg,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: lBorder),
        ),
      ),
      elevatedButtonTheme: _elevatedButtonTheme(Colors.white),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme(Color foreground) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: foreground,
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
    );
  }

  // Helper colors for manual usage
  static Color getBackground(BuildContext context) => Theme.of(context).scaffoldBackgroundColor;
  static Color getCardBg(BuildContext context) => Theme.of(context).cardTheme.color!;
  static Color getTextDim(BuildContext context) => 
      Theme.of(context).brightness == Brightness.dark ? dTextDim : lTextDim;
}
