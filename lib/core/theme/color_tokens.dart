import 'package:flutter/material.dart';

class AnalysisColors {
  // Prevent instantiation
  const AnalysisColors._();

  // ===========================================================================
  // BACKGROUND LAYERS
  // ===========================================================================
  static const Color layer0  = Color(0xFF0A0C10); // Deep Background
  static const Color layer1  = Color(0xFF0D1117); // App Canvas
  static const Color layer2  = Color(0xFF13171F); // Base Surface (Cards)
  static const Color layer3  = Color(0xFF1A1F2C); // Elevated Surface (Modals)
  static const Color layer4  = Color(0xFF212738); // Highlight Surface
  static const Color layer5  = Color(0xFF252B3B); // Input Surface

  // ===========================================================================
  // ACCENT SYSTEM
  // ===========================================================================
  static const Color accentPrimary       = Color(0xFF4F8EF7); // Electric Indigo
  static const Color accentPrimaryBright = Color(0xFF6BA3FF);
  static const Color accentPrimaryDim    = Color(0xFF3A6BC4);
  static const Color accentPrimaryGlow   = Color(0x144F8EF7); // 8% opacity

  static const Color accentSecondary     = Color(0xFF26D9A8); // Emerald Teal
  static const Color accentSecondaryDim  = Color(0xFF1BA882);
  static const Color accentSecondaryGlow = Color(0x0F26D9A8); // 6% opacity

  static const Color accentTertiary      = Color(0xFFF5A623); // Warm Amber
  static const Color accentTertiaryDim   = Color(0xFFC4841C);
  static const Color accentTertiaryGlow  = Color(0x26F5A623); // 15% opacity

  static const Color accentPurple        = Color(0xFFB06EFF); // Violet

  // ===========================================================================
  // SEMANTIC COLORS
  // ===========================================================================
  static const Color income    = Color(0xFF26D9A8);
  static const Color expense   = Color(0xFFF2614A); // Coral Red
  static const Color expenseDim= Color(0xFFC44B39);
  static const Color neutral   = Color(0xFF8B96A8);
  static const Color savings   = Color(0xFF4F8EF7);
  static const Color debt      = Color(0xFFF5A623);
  static const Color refund    = Color(0xFFB06EFF); // Violet
  static const Color transfer  = Color(0xFF6CE3FF); // Cyan

  // ===========================================================================
  // TYPOGRAPHY COLORS
  // ===========================================================================
  static const Color textPrimary   = Color(0xFFF0F4FF); // Near-white
  static const Color textSecondary = Color(0xFF8B96A8); // Muted
  static const Color textTertiary  = Color(0xFF4E5A6E); // Very muted
  static const Color textDisabled  = Color(0xFF2E3748);
  static const Color textInverse   = Color(0xFF0D1117);

  // ===========================================================================
  // BORDERS & DIVIDERS
  // ===========================================================================
  static const Color borderDefault = Color(0xFF1E2535);
  static const Color borderFocus   = Color(0x4D4F8EF7); // 30% accent
  static const Color borderStrong  = Color(0xFF2D3548);
  static const Color divider       = Color(0xFF1A1F2C);

  // ===========================================================================
  // CATEGORY PILLS
  // ===========================================================================
  static const Color catFood          = Color(0xFFFF7A5A);
  static const Color catTransport     = Color(0xFF4F8EF7);
  static const Color catEntertainment = Color(0xFFB06EFF);
  static const Color catShopping      = Color(0xFFFF9F43);
  static const Color catHealth        = Color(0xFF26D9A8);
  static const Color catEducation     = Color(0xFF6CE3FF);
  static const Color catUtilities     = Color(0xFFFFC748);
  static const Color catTravel        = Color(0xFFFF6B9D);
  static const Color catPersonal      = Color(0xFFA8B5C8);
  static const Color catInvest        = Color(0xFF4F8EF7);
}
