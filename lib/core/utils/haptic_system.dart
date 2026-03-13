import 'package:flutter/services.dart';
import 'dart:io';

/// Centralized haptic feedback system for a premium, tactile experience.
/// Uses semantic names to ensure consistent feel across the app.
class HapticSystem {
  HapticSystem._();

  /// Lightest tap for standard buttons, navigation items, and toggles.
  static Future<void> lightTap() async {
    await HapticFeedback.lightImpact();
  }

  /// Medium impact for primary actions like "Add", "Save", or "Confirm".
  static Future<void> mediumConfirm() async {
    await HapticFeedback.mediumImpact();
  }

  /// Heavy impact for destructive actions (Delete) or long-press triggers.
  static Future<void> heavyDelete() async {
    await HapticFeedback.heavyImpact();
  }

  /// Success pattern for completed transactions or achieved goals.
  static Future<void> success() async {
    // On iOS we can use more advanced patterns if available, 
    // but for now, we'll use a sequence or the standard success pattern.
    await HapticFeedback.vibrate(); 
  }

  /// Error pattern for failed validations or system errors.
  static Future<void> error() async {
    // Double light tap or similar pattern
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 50));
    await HapticFeedback.lightImpact();
  }
}
