import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'color_tokens.dart';
import 'text_tokens.dart';
import 'spacing.dart';

class AppTheme {
  // ===========================================================================
  // COMPATIBILITY LAYER (Aliasing old names to new tokens)
  // ===========================================================================
  static const Color primaryDark   = AnalysisColors.layer0; 
  static const Color surfaceDark   = AnalysisColors.layer1;
  static const Color cardDark      = AnalysisColors.layer2;
  
  static const Color accentBlue    = AnalysisColors.accentPrimary;
  static const Color accentPurple  = AnalysisColors.accentPrimary; // Mapping to primary brand
  static const Color accentGreen   = AnalysisColors.accentSecondary;
  static const Color accentRed     = AnalysisColors.expense;
  static const Color accentOrange  = AnalysisColors.accentTertiary;
  static const Color accentPink    = AnalysisColors.catTravel;
  
  static const Color textPrimary   = AnalysisColors.textPrimary;
  static const Color textSecondary = AnalysisColors.textSecondary;
  static const Color textMuted     = AnalysisColors.textTertiary;
  
  static const Color dividerColor  = AnalysisColors.divider;
  static const Color glassBorder   = AnalysisColors.borderDefault;

  // ===========================================================================
  // GRADIENTS (Updated to new palette)
  // ===========================================================================
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AnalysisColors.accentPrimary, AnalysisColors.accentPrimaryBright],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [AnalysisColors.layer1, AnalysisColors.layer0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [AnalysisColors.layer2, AnalysisColors.layer3],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [AnalysisColors.income, AnalysisColors.accentSecondaryDim],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [AnalysisColors.expense, AnalysisColors.expenseDim],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ===========================================================================
  // THEME DATA (The Core V3.0 Definition)
  // ===========================================================================
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AnalysisColors.layer0,
      
      // Color Scheme
      colorScheme: const ColorScheme.dark(
        primary: AnalysisColors.accentPrimary,
        secondary: AnalysisColors.accentSecondary,
        tertiary: AnalysisColors.accentTertiary,
        surface: AnalysisColors.layer1,
        surfaceContainer: AnalysisColors.layer2,
        error: AnalysisColors.expense,
        onPrimary: AnalysisColors.textInverse,
        onSecondary: AnalysisColors.textInverse,
        onSurface: AnalysisColors.textPrimary,
        background: AnalysisColors.layer0,
      ),

      // Typography
      textTheme: TextTokens.textTheme,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextTokens.textTheme.headlineMedium,
        iconTheme: const IconThemeData(color: AnalysisColors.textPrimary),
      ),

      // Card
      // Card
      cardTheme: CardThemeData(
        color: AnalysisColors.layer2,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r5),
          side: const BorderSide(color: AnalysisColors.borderDefault, width: 1),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AnalysisColors.accentPrimary,
        foregroundColor: AnalysisColors.textInverse,
        elevation: 0, // We will handle shadow manually
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(SpacingTokens.r6)),
        ),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AnalysisColors.layer5,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SpacingTokens.p4, 
          vertical: SpacingTokens.p4
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          borderSide: const BorderSide(color: AnalysisColors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          borderSide: const BorderSide(color: AnalysisColors.borderDefault),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          borderSide: const BorderSide(color: AnalysisColors.borderFocus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          borderSide: const BorderSide(color: AnalysisColors.expenseDim),
        ),
        hintStyle: TextTokens.textTheme.bodyMedium?.copyWith(
          color: AnalysisColors.textTertiary,
        ),
        labelStyle: TextTokens.textTheme.labelLarge?.copyWith(
          color: AnalysisColors.textSecondary,
        ),
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AnalysisColors.layer1,
        selectedItemColor: AnalysisColors.accentPrimary,
        unselectedItemColor: AnalysisColors.textDisabled,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: false,
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: AnalysisColors.divider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
