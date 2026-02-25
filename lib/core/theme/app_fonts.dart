import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// All available font presets for the Life Ledger app.
class AppFont {
  final String key;
  final String displayName;
  final String sample;
  const AppFont({required this.key, required this.displayName, required this.sample});
}

class AppFonts {
  AppFonts._();

  static const List<AppFont> all = [
    AppFont(key: 'inter',   displayName: 'Inter',   sample: 'Clean & modern'),
    AppFont(key: 'poppins', displayName: 'Poppins', sample: 'Friendly & round'),
    AppFont(key: 'nunito',  displayName: 'Nunito',  sample: 'Soft & readable'),
    AppFont(key: 'roboto',  displayName: 'Roboto',  sample: 'Material default'),
    AppFont(key: 'outfit',  displayName: 'Outfit',  sample: 'Sharp & premium'),
    AppFont(key: 'lato',    displayName: 'Lato',    sample: 'Elegant & light'),
  ];

  static AppFont get defaultFont => all.first;

  static AppFont fromKey(String key) =>
      all.firstWhere((f) => f.key == key, orElse: () => defaultFont);

  /// Returns a full TextTheme using the chosen Google Font.
  static TextTheme getTextTheme(String fontKey, TextTheme baseTheme) {
    switch (fontKey) {
      case 'poppins': return GoogleFonts.poppinsTextTheme(baseTheme);
      case 'nunito':  return GoogleFonts.nunitoTextTheme(baseTheme);
      case 'roboto':  return GoogleFonts.robotoTextTheme(baseTheme);
      case 'outfit':  return GoogleFonts.outfitTextTheme(baseTheme);
      case 'lato':    return GoogleFonts.latoTextTheme(baseTheme);
      case 'inter':
      default:        return GoogleFonts.interTextTheme(baseTheme);
    }
  }

  /// Get the font family string for a given key (for direct TextStyle use).
  static String getFontFamily(String key) {
    switch (key) {
      case 'poppins': return GoogleFonts.poppins().fontFamily!;
      case 'nunito':  return GoogleFonts.nunito().fontFamily!;
      case 'roboto':  return GoogleFonts.roboto().fontFamily!;
      case 'outfit':  return GoogleFonts.outfit().fontFamily!;
      case 'lato':    return GoogleFonts.lato().fontFamily!;
      case 'inter':
      default:        return GoogleFonts.inter().fontFamily!;
    }
  }
}
