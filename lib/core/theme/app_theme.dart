import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_ledger/core/theme/app_fonts.dart';
import 'color_tokens.dart';
import 'text_tokens.dart';
import 'spacing.dart';

class AppTheme {
  AppTheme._();

  /// Static font key — updated by AppState.setFont() before notifyListeners()
  static String selectedFont = 'inter';

  // ===========================================================================
  // COMPATIBILITY LAYER (Aliasing old names to new tokens)
  // ===========================================================================
  static Color primaryDark   = AnalysisColors.layer0; 
  static Color surfaceDark   = AnalysisColors.layer1;
  static Color cardDark      = AnalysisColors.layer2;
  
  static Color accentBlue    = AnalysisColors.accentPrimary;
  static Color accentPurple  = AnalysisColors.accentPrimary; // Mapping to primary brand
  static Color accentGreen   = AnalysisColors.accentSecondary;
  static Color accentRed     = AnalysisColors.expense;
  static Color accentOrange  = AnalysisColors.accentTertiary;
  static Color accentPink    = AnalysisColors.catTravel;
  
  static Color textPrimary   = AnalysisColors.textPrimary;
  static Color textSecondary = AnalysisColors.textSecondary;
  static Color textMuted     = AnalysisColors.textTertiary;
  
  static Color dividerColor  = AnalysisColors.divider;
  static Color glassBorder   = AnalysisColors.borderDefault;

  // ===========================================================================
  // GRADIENTS (Updated to new palette)
  // ===========================================================================
  static LinearGradient get primaryGradient => LinearGradient(
    colors: [AnalysisColors.accentPrimary, AnalysisColors.accentPrimaryBright],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get surfaceGradient => LinearGradient(
    colors: [AnalysisColors.layer1, AnalysisColors.layer0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient get cardGradient => LinearGradient(
    colors: [AnalysisColors.layer2, AnalysisColors.layer3],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get incomeGradient => LinearGradient(
    colors: [AnalysisColors.income, AnalysisColors.accentSecondaryDim],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get expenseGradient => LinearGradient(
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
      colorScheme: ColorScheme.dark(
        primary: AnalysisColors.accentPrimary,
        secondary: AnalysisColors.accentSecondary,
        tertiary: AnalysisColors.accentTertiary,
        surface: AnalysisColors.layer1,
        surfaceContainer: AnalysisColors.layer2,
        error: AnalysisColors.expense,
        onPrimary: AnalysisColors.textOnAccent,
        onSecondary: AnalysisColors.textOnAccent,
        onSurface: AnalysisColors.textPrimary,
      ),

      // Typography
      textTheme: AppFonts.getTextTheme(selectedFont, TextTokens.textTheme),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextTokens.textTheme.headlineMedium,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
      ),

      // Card
      // Card
      cardTheme: CardThemeData(
        color: AnalysisColors.layer2,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r5),
          side: BorderSide(color: AnalysisColors.borderDefault, width: 1),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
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
          borderSide: BorderSide(color: AnalysisColors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          borderSide: BorderSide(color: AnalysisColors.borderDefault),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          borderSide: BorderSide(color: AnalysisColors.borderFocus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          borderSide: BorderSide(color: AnalysisColors.expenseDim),
        ),
        hintStyle: TextTokens.textTheme.bodyMedium?.copyWith(
          color: AnalysisColors.textTertiary,
        ),
        labelStyle: TextTokens.textTheme.labelLarge?.copyWith(
          color: AnalysisColors.textSecondary,
        ),
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AnalysisColors.layer1,
        selectedItemColor: AnalysisColors.accentPrimary,
        unselectedItemColor: AnalysisColors.textDisabled,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: false,
      ),
      
      // Divider
      dividerTheme: DividerThemeData(
        color: AnalysisColors.divider,
        thickness: 1,
        space: 1,
      ),

      // Page Transitions
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
