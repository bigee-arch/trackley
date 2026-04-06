import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- Crystal Clarity Design Tokens (from Stitch) ---
  
  // Core Colors
  static const Color primary = Color(0xFF007AFF);      // Crystal Blue (SF Pro Style)
  static const Color secondary = Color(0xFF10B981);    // Emerald Growth
  static const Color tertiary = Color(0xFF6366F1);      // Indigo Accent
  
  // Surface Colors (Tonal Carving)
  static const Color background = Color(0xFFF8FAFC);   // Soft Slate Base
  static const Color surface = Color(0xFFF8FAFC);
  static const Color surfaceLow = Color(0xFFF1F5F9);
  static const Color surfaceLowest = Color(0xFFFFFFFF); // Pure White Card
  
  // Content Colors
  static const Color onSurface = Color(0xFF0F172A);    // Slate 900
  static const Color onSurfaceVariant = Color(0xFF64748B); // Slate 500
  static const Color outlineVariant = Color(0xFFCBD5E1); // Slate 300

  static TextTheme _buildTextTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        color: onSurface,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
        color: onSurface,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: onSurface,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: onSurfaceVariant,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: onSurface,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
        color: onSurfaceVariant,
      ),
    );
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      tertiary: tertiary,
      surface: surface,
      surfaceContainerLowest: surfaceLowest,
      surfaceContainerLow: surfaceLow,
      onSurface: onSurface,
      outlineVariant: outlineVariant.withValues(alpha: 0.1), // Ghost Border
    ),
    scaffoldBackgroundColor: background,
    textTheme: _buildTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.spaceGrotesk(
        color: onSurface,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: const IconThemeData(color: onSurface),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: surfaceLowest,
      margin: const EdgeInsets.symmetric(vertical: 8),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      backgroundColor: primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      primary: const Color(0xFFADC6FF),
      surface: const Color(0xFF191C1E),
      surfaceContainerLowest: const Color(0xFF202326),
      surfaceContainerLow: const Color(0xFF282C30),
      onSurface: Colors.white,
    ),
    scaffoldBackgroundColor: const Color(0xFF191C1E),
    textTheme: _buildTextTheme().apply(bodyColor: Colors.white, displayColor: Colors.white),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: const Color(0xFF202326),
      margin: const EdgeInsets.symmetric(vertical: 8),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      backgroundColor: primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: [Color(0xFF007AFF), Color(0xFF60A5FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient dynamicSash = LinearGradient(
    colors: [Color(0xFF007AFF), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient success = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient glass = LinearGradient(
    colors: [Colors.white70, Colors.white12],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

