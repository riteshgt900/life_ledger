import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_tokens.dart';

class TextTokens {
  const TextTokens._();

  // ===========================================================================
  // FONT FAMILIES
  // ===========================================================================
  // Fallbacks:
  // Clash Display -> serif
  // Geist -> sans-serif (Inter/Roboto)
  // Geist Mono -> monospace

  // Note: Since we are adding google_fonts, we will use standard Google Fonts 
  // that are closest to the design spec if the specific ones aren't available 
  // directly in the package yet (Geist is very new).
  // 
  // Mapping:
  // Clash Display -> 'Outfit' or 'Space Grotesk' for similar confident geometric feel
  // Geist -> 'Inter' (the standard for clean UI)
  // Geist Mono -> 'JetBrains Mono'

  static TextStyle get displayFamily => GoogleFonts.outfit(); 
  static TextStyle get bodyFamily => GoogleFonts.inter();
  static TextStyle get monoFamily => GoogleFonts.jetBrainsMono();

  // ===========================================================================
  // TEXT THEME GENERATOR
  // ===========================================================================
  static TextTheme get textTheme {
    return TextTheme(
      // DISPLAY SCALE
      displayLarge: displayFamily.copyWith(
        fontSize: 56,
        fontWeight: FontWeight.w700,
        letterSpacing: -2.0,
        height: 1.0,
        color: AnalysisColors.textPrimary,
      ),
      displayMedium: displayFamily.copyWith(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        height: 1.05,
        color: AnalysisColors.textPrimary,
      ),
      displaySmall: displayFamily.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -1.0,
        height: 1.1,
        color: AnalysisColors.textPrimary,
      ),
      
      // HEADINGS
      headlineLarge: bodyFamily.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.2,
        color: AnalysisColors.textPrimary,
      ),
      headlineMedium: bodyFamily.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.25,
        color: AnalysisColors.textPrimary,
      ),
      titleLarge: bodyFamily.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.3,
        color: AnalysisColors.textPrimary,
      ),

      // BODY
      bodyLarge: bodyFamily.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: AnalysisColors.textPrimary,
      ),
      bodyMedium: bodyFamily.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AnalysisColors.textPrimary,
      ),
      bodySmall: bodyFamily.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AnalysisColors.textSecondary,
      ),

      // LABELS
      labelLarge: bodyFamily.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: AnalysisColors.textPrimary,
      ),
      labelMedium: bodyFamily.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: AnalysisColors.textSecondary,
      ),
      labelSmall: bodyFamily.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AnalysisColors.textTertiary,
      ),
    );
  }

  // ===========================================================================
  // MONOSPACE HELPERS
  // ===========================================================================
  static TextStyle get amountXL => monoFamily.copyWith(
    fontSize: 40,
    fontWeight: FontWeight.w600,
    letterSpacing: -1.0,
    color: AnalysisColors.textPrimary,
  );
  
  static TextStyle get amountL => monoFamily.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    color: AnalysisColors.textPrimary,
  );

  static TextStyle get amountM => monoFamily.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.3,
    color: AnalysisColors.textPrimary,
  );

  static TextStyle get amountS => monoFamily.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.2,
    color: AnalysisColors.textPrimary,
  );
}
