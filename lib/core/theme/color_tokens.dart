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
      case 'ocean':
        _applyOcean();
        break;
      case 'royal':
        _applyRoyal();
        break;
      case 'midnight':
      default:
        _applyMidnight();
        break;
    }
  }

  static void applyCustomTheme(Map<String, int> customColors) {
    if (customColors.isEmpty) {
      _applyMidnight();
      return;
    }

    final background = Color(customColors['layer0'] ?? 0xFF0A0C10);
    final cardBg = Color(customColors['layer2'] ?? 0xFF13171F);
    final primary = Color(customColors['accentPrimary'] ?? 0xFF4F8EF7);
    final secondary = Color(customColors['accentSecondary'] ?? 0xFF26D9A8);

    layer0 = background;
    layer1 = Color.lerp(background, Colors.white, 0.03)!;
    layer2 = cardBg;
    layer3 = Color.lerp(cardBg, Colors.white, 0.04)!;
    layer4 = Color.lerp(cardBg, Colors.white, 0.08)!;
    layer5 = Color.lerp(cardBg, Colors.white, 0.12)!;

    accentPrimary = primary;
    accentPrimaryBright = Color.lerp(primary, Colors.white, 0.2)!;
    accentPrimaryDim = Color.lerp(primary, Colors.black, 0.2)!;
    accentPrimaryGlow = primary.withValues(alpha: 0.15);

    accentSecondary = secondary;
    accentSecondaryDim = Color.lerp(secondary, Colors.black, 0.2)!;
    accentSecondaryGlow = secondary.withValues(alpha: 0.15);

    accentTertiary = Color.lerp(primary, secondary, 0.5)!;
    accentTertiaryDim = Color.lerp(accentTertiary, Colors.black, 0.2)!;
    accentTertiaryGlow = accentTertiary.withValues(alpha: 0.15);

    accentPurple = Colors.deepPurpleAccent;
    income = secondary;
    expense = const Color(0xFFF2614A);
    expenseDim = Color.lerp(expense, Colors.black, 0.2)!;

    borderDefault = Color.lerp(cardBg, Colors.white, 0.05)!;
    borderFocus = primary.withValues(alpha: 0.3);
    borderStrong = Color.lerp(cardBg, Colors.white, 0.1)!;
    divider = Color.lerp(cardBg, Colors.white, 0.05)!;

    catFinance = primary;
    catFood = expense;
    catTransport = secondary;
    catVehicle = Color.lerp(secondary, Colors.white, 0.3)!;
    catShopping = accentTertiary;
    catHousehold = Color.lerp(primary, Colors.white, 0.3)!;
    catEntertainment = Colors.pinkAccent;
    catHealth = secondary;
    catEducation = Colors.amber;
    catUtilities = Colors.lightBlueAccent;
    catTravel = Colors.tealAccent;
    catPersonal = Colors.cyanAccent;
    catMiscellaneous = Colors.grey;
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
    
    catFinance       = const Color(0xFF6C5CE7);
    catFood          = const Color(0xFFFF7675);
    catTransport     = const Color(0xFFFDAA5E);
    catVehicle       = const Color(0xFF00CEC9);
    catShopping      = const Color(0xFFA29BFE);
    catHousehold     = const Color(0xFF74B9FF);
    catEntertainment = const Color(0xFFE84393);
    catHealth        = const Color(0xFF00B894);
    catEducation     = const Color(0xFFFDCB6E);
    catUtilities     = const Color(0xFF0984E3);
    catTravel        = const Color(0xFF55EFC4);
    catPersonal      = const Color(0xFF81ECEC);
    catMiscellaneous = const Color(0xFFB2BEC3);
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

    catFinance       = const Color(0xFFB06EFF);
    catFood          = const Color(0xFFFF007F);
    catTransport     = const Color(0xFFFF9F43);
    catVehicle       = const Color(0xFF00FFCC);
    catShopping      = const Color(0xFFE6E600);
    catHousehold     = const Color(0xFF4F8EF7);
    catEntertainment = const Color(0xFFFF4DA6);
    catHealth        = const Color(0xFF00CCA3);
    catEducation     = const Color(0xFFB3B300);
    catUtilities     = const Color(0xFF3A6BC4);
    catTravel        = const Color(0xFF26D9A8);
    catPersonal      = const Color(0xFF6BA3FF);
    catMiscellaneous = const Color(0xFF8B96A8);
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

    catFinance       = const Color(0xFF8D6E63);
    catFood          = const Color(0xFFE57373);
    catTransport     = const Color(0xFFFFCA28);
    catVehicle       = const Color(0xFF81C784);
    catShopping      = const Color(0xFFFFB300);
    catHousehold     = const Color(0xFF66BB6A);
    catEntertainment = const Color(0xFFF48FB1);
    catHealth        = const Color(0xFF4CAF50);
    catEducation     = const Color(0xFFFFD54F);
    catUtilities     = const Color(0xFF81C784);
    catTravel        = const Color(0xFFAED581);
    catPersonal      = const Color(0xFFDCE775);
    catMiscellaneous = const Color(0xFFA1887F);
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
    
    catFinance       = const Color(0xFFB388FF);
    catFood          = const Color(0xFFFF6D00);
    catTransport     = const Color(0xFFFFD600);
    catVehicle       = const Color(0xFFE65100);
    catShopping      = const Color(0xFFFFAB00);
    catHousehold     = const Color(0xFFEA80FC);
    catEntertainment = const Color(0xFFFF4081);
    catHealth        = const Color(0xFF00B0FF);
    catEducation     = const Color(0xFFFFEA00);
    catUtilities     = const Color(0xFFE040FB);
    catTravel        = const Color(0xFFFF8E33);
    catPersonal      = const Color(0xFF1DE9B6);
    catMiscellaneous = const Color(0xFFB0BEC5);
  }

  static void _applyOcean() {
    layer0  = const Color(0xFF05121F);
    layer1  = const Color(0xFF0A1929);
    layer2  = const Color(0xFF112236);
    layer3  = const Color(0xFF193047);
    layer4  = const Color(0xFF23405E);
    layer5  = const Color(0xFF2E5175);
    accentPrimary       = const Color(0xFF00E5FF);
    accentPrimaryBright = const Color(0xFF69FFFF);
    accentPrimaryDim    = const Color(0xFF00B2CC);
    accentPrimaryGlow   = const Color(0x3300E5FF);
    accentSecondary     = const Color(0xFF76FF03);
    accentSecondaryDim  = const Color(0xFF64DD17);
    accentSecondaryGlow = const Color(0x3376FF03);
    accentTertiary      = const Color(0xFFFFC400);
    accentTertiaryDim   = const Color(0xFFFFAB00);
    accentTertiaryGlow  = const Color(0x33FFC400);
    accentPurple        = const Color(0xFFD500F9);
    income              = const Color(0xFF76FF03);
    expense             = const Color(0xFFFF1744);
    expenseDim          = const Color(0xFFD50000);
    borderDefault       = const Color(0xFF1A3047);
    borderFocus         = const Color(0x4D00E5FF);
    borderStrong        = const Color(0xFF28486B);
    divider             = const Color(0xFF152A40);

    catFinance       = const Color(0xFF448AFF);
    catFood          = const Color(0xFFFF5252);
    catTransport     = const Color(0xFFFFAB40);
    catVehicle       = const Color(0xFF18FFFF);
    catShopping      = const Color(0xFFE040FB);
    catHousehold     = const Color(0xFF69F0AE);
    catEntertainment = const Color(0xFFFF4081);
    catHealth        = const Color(0xFF64FFDA);
    catEducation     = const Color(0xFFFFE57F);
    catUtilities     = const Color(0xFF40C4FF);
    catTravel        = const Color(0xFFB2FF59);
    catPersonal      = const Color(0xFF8C9EFF);
    catMiscellaneous = const Color(0xFFB0BEC5);
  }

  static void _applyRoyal() {
    layer0  = const Color(0xFF100518);
    layer1  = const Color(0xFF1A0A26);
    layer2  = const Color(0xFF261036);
    layer3  = const Color(0xFF341747);
    layer4  = const Color(0xFF46215E);
    layer5  = const Color(0xFF592D75);
    accentPrimary       = const Color(0xFFFFD700); // Royal Gold
    accentPrimaryBright = const Color(0xFFFFE066);
    accentPrimaryDim    = const Color(0xFFCCAC00);
    accentPrimaryGlow   = const Color(0x33FFD700);
    accentSecondary     = const Color(0xFF00E5FF);
    accentSecondaryDim  = const Color(0xFF00B2CC);
    accentSecondaryGlow = const Color(0x3300E5FF);
    accentTertiary      = const Color(0xFFFF3D00);
    accentTertiaryDim   = const Color(0xFFDD2C00);
    accentTertiaryGlow  = const Color(0x33FF3D00);
    accentPurple        = const Color(0xFFE040FB);
    income              = const Color(0xFFFFD700);
    expense             = const Color(0xFFFF3D00);
    expenseDim          = const Color(0xFFDD2C00);
    borderDefault       = const Color(0xFF341747);
    borderFocus         = const Color(0x4DFFD700);
    borderStrong        = const Color(0xFF46215E);
    divider             = const Color(0xFF261036);

    catFinance       = const Color(0xFFFFD700);
    catFood          = const Color(0xFFFF3D00);
    catTransport     = const Color(0xFF00E5FF);
    catVehicle       = const Color(0xFFE040FB);
    catShopping      = const Color(0xFFFF8A65);
    catHousehold     = const Color(0xFF81D4FA);
    catEntertainment = const Color(0xFFF48FB1);
    catHealth        = const Color(0xFFB2DFDB);
    catEducation     = const Color(0xFFFFF59D);
    catUtilities     = const Color(0xFFCE93D8);
    catTravel        = const Color(0xFFFFCC80);
    catPersonal      = const Color(0xFFA5D6A7);
    catMiscellaneous = const Color(0xFFBCAAA4);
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
  static Color catFinance       = Color(0xFF6C5CE7);
  static Color catFood          = Color(0xFFFF7675);
  static Color catTransport     = Color(0xFFFDAA5E);
  static Color catVehicle       = Color(0xFF00CEC9);
  static Color catShopping      = Color(0xFFA29BFE);
  static Color catHousehold     = Color(0xFF74B9FF);
  static Color catEntertainment = Color(0xFFE84393);
  static Color catHealth        = Color(0xFF00B894);
  static Color catEducation     = Color(0xFFFDCB6E);
  static Color catUtilities     = Color(0xFF0984E3);
  static Color catTravel        = Color(0xFF55EFC4);
  static Color catPersonal      = Color(0xFF81ECEC);
  static Color catMiscellaneous = Color(0xFFB2BEC3);
}
