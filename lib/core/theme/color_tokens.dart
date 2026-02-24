import 'package:flutter/material.dart';

class AnalysisColors {
  // Prevent instantiation
  AnalysisColors._();

  static void applyPreset(String presetName) {
    switch (presetName) {
      case 'cyberpunk':
        _applyCyberpunk();
        break;
      case 'forest':
        _applyForest();
        break;
      case 'sunrise':
        _applySunrise();
        break;
      case 'midnight':
      default:
        _applyMidnight();
        break;
    }
  }

  static void _applyMidnight() {
    layer0  = const Color(0xFF0A0C10);
    layer1  = const Color(0xFF0D1117);
    layer2  = const Color(0xFF13171F);
    layer3  = const Color(0xFF1A1F2C);
    layer4  = const Color(0xFF212738);
    layer5  = const Color(0xFF252B3B);
    accentPrimary       = const Color(0xFF4F8EF7);
    accentPrimaryBright = const Color(0xFF6BA3FF);
    accentPrimaryDim    = const Color(0xFF3A6BC4);
    accentPrimaryGlow   = const Color(0x144F8EF7);
    accentSecondary     = const Color(0xFF26D9A8);
    accentSecondaryDim  = const Color(0xFF1BA882);
    accentSecondaryGlow = const Color(0x0F26D9A8);
    accentTertiary      = const Color(0xFFF5A623);
    accentTertiaryDim   = const Color(0xFFC4841C);
    accentTertiaryGlow  = const Color(0x26F5A623);
    accentPurple        = const Color(0xFFB06EFF);
    income              = const Color(0xFF26D9A8);
    expense             = const Color(0xFFF2614A);
    expenseDim          = const Color(0xFFC44B39);
    borderDefault       = const Color(0xFF1E2535);
    borderFocus         = const Color(0x4D4F8EF7);
    borderStrong        = const Color(0xFF2D3548);
    divider             = const Color(0xFF1A1F2C);
  }

  static void _applyCyberpunk() {
    layer0  = const Color(0xFF0F001A);
    layer1  = const Color(0xFF130026);
    layer2  = const Color(0xFF1F0042);
    layer3  = const Color(0xFF2A0059);
    layer4  = const Color(0xFF39007A);
    layer5  = const Color(0xFF4D0099);
    accentPrimary       = const Color(0xFFFF007F); // Neon Pink
    accentPrimaryBright = const Color(0xFFFF4DA6);
    accentPrimaryDim    = const Color(0xFFCC0066);
    accentPrimaryGlow   = const Color(0x33FF007F);
    accentSecondary     = const Color(0xFF00FFCC); // Neon Cyan
    accentSecondaryDim  = const Color(0xFF00CCA3);
    accentSecondaryGlow = const Color(0x3300FFCC);
    accentTertiary      = const Color(0xFFE6E600); // Neon Yellow
    accentTertiaryDim   = const Color(0xFFB3B300);
    accentTertiaryGlow  = const Color(0x33E6E600);
    accentPurple        = const Color(0xFFB06EFF);
    income              = const Color(0xFF00FFCC);
    expense             = const Color(0xFFFF0033);
    expenseDim          = const Color(0xFFCC0029);
    borderDefault       = const Color(0xFF3E0066);
    borderFocus         = const Color(0x4DFF007F);
    borderStrong        = const Color(0xFF59008C);
    divider             = const Color(0xFF33004D);
  }

  static void _applyForest() {
    layer0  = const Color(0xFF0A120E);
    layer1  = const Color(0xFF0E1A14);
    layer2  = const Color(0xFF14241B);
    layer3  = const Color(0xFF1A3324);
    layer4  = const Color(0xFF23422E);
    layer5  = const Color(0xFF2D523A);
    accentPrimary       = const Color(0xFF4CAF50); // Leaf Green
    accentPrimaryBright = const Color(0xFF66BB6A);
    accentPrimaryDim    = const Color(0xFF388E3C);
    accentPrimaryGlow   = const Color(0x1A4CAF50);
    accentSecondary     = const Color(0xFF81C784); // Light Green
    accentSecondaryDim  = const Color(0xFF4CAF50);
    accentSecondaryGlow = const Color(0x1A81C784);
    accentTertiary      = const Color(0xFFFFCA28); // Earthy Amber
    accentTertiaryDim   = const Color(0xFFFFB300);
    accentTertiaryGlow  = const Color(0x26FFCA28);
    accentPurple        = const Color(0xFF8D6E63); // Brown substitution
    income              = const Color(0xFF66BB6A);
    expense             = const Color(0xFFE57373);
    expenseDim          = const Color(0xFFD32F2F);
    borderDefault       = const Color(0xFF1E3525);
    borderFocus         = const Color(0x4D4CAF50);
    borderStrong        = const Color(0xFF2D4E35);
    divider             = const Color(0xFF17291F);
  }

  static void _applySunrise() {
    layer0  = const Color(0xFF1A0B0E);
    layer1  = const Color(0xFF241014);
    layer2  = const Color(0xFF30151C);
    layer3  = const Color(0xFF451E28);
    layer4  = const Color(0xFF5A2735);
    layer5  = const Color(0xFF703243);
    accentPrimary       = const Color(0xFFFF6D00); // Deep Orange
    accentPrimaryBright = const Color(0xFFFF8E33);
    accentPrimaryDim    = const Color(0xFFE65100);
    accentPrimaryGlow   = const Color(0x1AFF6D00);
    accentSecondary     = const Color(0xFFFFD600); // Golden Yellow
    accentSecondaryDim  = const Color(0xFFFFAB00);
    accentSecondaryGlow = const Color(0x1AFFD600);
    accentTertiary      = const Color(0xFFEA80FC); // Bright Pink 
    accentTertiaryDim   = const Color(0xFFE040FB);
    accentTertiaryGlow  = const Color(0x26EA80FC);
    accentPurple        = const Color(0xFFB388FF);
    income              = const Color(0xFFFFD600);
    expense             = const Color(0xFFF0F4FF); // White-ish for contrast on Sunrise
    expenseDim          = const Color(0xFFB0BEC5);
    borderDefault       = const Color(0xFF451E28);
    borderFocus         = const Color(0x4DFF6D00);
    borderStrong        = const Color(0xFF5A2735);
    divider             = const Color(0xFF30151C);
  }

  // ===========================================================================
  // BACKGROUND LAYERS
  // ===========================================================================
  static Color layer0  = Color(0xFF0A0C10); // Deep Background
  static Color layer1  = Color(0xFF0D1117); // App Canvas
  static Color layer2  = Color(0xFF13171F); // Base Surface (Cards)
  static Color layer3  = Color(0xFF1A1F2C); // Elevated Surface (Modals)
  static Color layer4  = Color(0xFF212738); // Highlight Surface
  static Color layer5  = Color(0xFF252B3B); // Input Surface

  // ===========================================================================
  // ACCENT SYSTEM
  // ===========================================================================
  static Color accentPrimary       = Color(0xFF4F8EF7); // Electric Indigo
  static Color accentPrimaryBright = Color(0xFF6BA3FF);
  static Color accentPrimaryDim    = Color(0xFF3A6BC4);
  static Color accentPrimaryGlow   = Color(0x144F8EF7); // 8% opacity

  static Color accentSecondary     = Color(0xFF26D9A8); // Emerald Teal
  static Color accentSecondaryDim  = Color(0xFF1BA882);
  static Color accentSecondaryGlow = Color(0x0F26D9A8); // 6% opacity

  static Color accentTertiary      = Color(0xFFF5A623); // Warm Amber
  static Color accentTertiaryDim   = Color(0xFFC4841C);
  static Color accentTertiaryGlow  = Color(0x26F5A623); // 15% opacity

  static Color accentPurple        = Color(0xFFB06EFF); // Violet

  // ===========================================================================
  // SEMANTIC COLORS
  // ===========================================================================
  static Color income    = Color(0xFF26D9A8);
  static Color expense   = Color(0xFFF2614A); // Coral Red
  static Color expenseDim= Color(0xFFC44B39);
  static Color neutral   = Color(0xFF8B96A8);
  static Color savings   = Color(0xFF4F8EF7);
  static Color debt      = Color(0xFFF5A623);
  static Color refund    = Color(0xFFB06EFF); // Violet
  static Color transfer  = Color(0xFF6CE3FF); // Cyan

  // ===========================================================================
  // TYPOGRAPHY COLORS
  // ===========================================================================
  static Color textPrimary   = Color(0xFFF0F4FF); // Near-white
  static Color textSecondary = Color(0xFF8B96A8); // Muted
  static Color textTertiary  = Color(0xFF4E5A6E); // Very muted
  static Color textDisabled  = Color(0xFF2E3748);
  static Color textInverse   = Color(0xFF0D1117);

  // ===========================================================================
  // BORDERS & DIVIDERS
  // ===========================================================================
  static Color borderDefault = Color(0xFF1E2535);
  static Color borderFocus   = Color(0x4D4F8EF7); // 30% accent
  static Color borderStrong  = Color(0xFF2D3548);
  static Color divider       = Color(0xFF1A1F2C);

  // ===========================================================================
  // CATEGORY PILLS
  // ===========================================================================
  static Color catFood          = Color(0xFFFF7A5A);
  static Color catTransport     = Color(0xFF4F8EF7);
  static Color catEntertainment = Color(0xFFB06EFF);
  static Color catShopping      = Color(0xFFFF9F43);
  static Color catHealth        = Color(0xFF26D9A8);
  static Color catEducation     = Color(0xFF6CE3FF);
  static Color catUtilities     = Color(0xFFFFC748);
  static Color catTravel        = Color(0xFFFF6B9D);
  static Color catPersonal      = Color(0xFFA8B5C8);
  static Color catInvest        = Color(0xFF4F8EF7);
}
