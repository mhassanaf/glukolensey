import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// AppTheme provides the exact Serene Pulse Design System
/// for GlukoLens Diabetes Health Tracker (GEMASTIK 2026).
class AppTheme {
  // --- Serene Pulse Color Tokens ---
  // Background & Surface Tokens
  static const Color background = Color(0xFFFEF9E7); // Warm Organic Cream
  static const Color surface = Color(0xFFFEF9E7);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF); // Pure White Cards
  static const Color surfaceContainerLow = Color(0xFFF9F4E2);
  static const Color surfaceContainer = Color(0xFFF3EEDC);
  static const Color surfaceContainerHigh = Color(0xFFEDE8D6);
  static const Color surfaceContainerHighest = Color(0xFFE7E3D1);

  // Primary & Secondary Botanical Earth Tokens
  static const Color primary = Color(0xFF2B2D07); // Deep Botanical Olive Header/Action
  static const Color primaryContainer = Color(0xFF41431B); // Dark Olive Container
  static const Color onPrimaryContainer = Color(0xFFAEB07D); // Sage Text / Accent
  
  static const Color secondary = Color(0xFF5A6237); // Muted Sage Green
  static const Color secondaryContainer = Color(0xFFDEE8B1); // Soft Sage Container
  static const Color onSecondaryContainer = Color(0xFF60683D);
  
  static const Color tertiary = Color(0xFF362809); // Deep Warm Amber/Earth
  static const Color tertiaryContainer = Color(0xFF4E3E1D);
  static const Color onTertiaryContainer = Color(0xFFC0A97F);

  // Borders & Outlines
  static const Color outline = Color(0xFF78786B);
  static const Color outlineVariant = Color(0xFFC9C7B8);

  // Text Tokens
  static const Color onSurface = Color(0xFF1D1C11); // Rich Botanical Dark Text
  static const Color onSurfaceVariant = Color(0xFF48473C); // Soft Charcoal Text

  // Backward compatibility alias constants
  static const Color primaryDark = Color(0xFF2B2D07);
  static const Color primaryLight = Color(0xFFDEE8B1);
  static const Color bgLight = Color(0xFFFEF9E7);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFC9C7B8);
  static const Color textDark = Color(0xFF1D1C11);
  static const Color textMedium = Color(0xFF48473C);
  static const Color textLight = Color(0xFF78786B);

  // Health Warning Color Codes (Serene Pulse Earth-toned)
  static const Color alertSafe = Color(0xFF5A6237);     // 🟢 Sage Safe
  static const Color alertSafeBg = Color(0xFFDEE8B1);
  
  static const Color alertCaution = Color(0xFF8A7650);  // 🟡 Sand/Amber Caution
  static const Color alertCautionBg = Color(0xFFF9DFB2);
  
  static const Color alertDanger = Color(0xFF4B2E2B);   // 🔴 Dark Walnut Danger
  static const Color alertDangerBg = Color(0xFFFFDAD6);

  // Smoker Specific Impact Alert
  static const Color smokerWarning = Color(0xFF4B2E2B);
  static const Color smokerWarningBg = Color(0xFFFFDAD6);

  // Card & Container Shadows
  static const BoxShadow cardShadow = BoxShadow(
    color: Color(0x0D41431B), // 5% opacity primary ambient shadow
    blurRadius: 20,
    offset: Offset(0, 4),
  );

  static const BoxShadow level2Shadow = BoxShadow(
    color: Color(0x1441431B), // 8% opacity level 2 shadow
    blurRadius: 30,
    offset: Offset(0, 10),
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: Colors.white,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: Colors.white,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: Colors.white,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: alertDanger,
        onError: Colors.white,
        errorContainer: alertDangerBg,
        onErrorContainer: Color(0xFF93000A),
        surface: surface,
        onSurface: onSurface,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
        outline: outline,
        outlineVariant: outlineVariant,
      ),
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.lexend(
          fontSize: 40,
          fontWeight: FontWeight.w600,
          color: primary,
          height: 1.2,
          letterSpacing: -0.8,
        ),
        headlineLarge: GoogleFonts.lexend(
          fontSize: 32,
          fontWeight: FontWeight.w500,
          color: primary,
          height: 1.25,
        ),
        headlineMedium: GoogleFonts.lexend(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: primary,
          height: 1.3,
        ),
        titleLarge: GoogleFonts.lexend(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: primary,
          height: 1.4,
        ),
        titleMedium: GoogleFonts.lexend(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: primary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          color: onSurface,
          height: 1.55,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: onSurfaceVariant,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: onSurface,
          letterSpacing: 0.1,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: onSurfaceVariant,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: outlineVariant, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        sizeConstraints: BoxConstraints.tightFor(width: 64, height: 64),
      ),
    );
  }
}
