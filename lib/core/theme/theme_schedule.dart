import 'dart:async';
import 'package:flutter/foundation.dart';

/// A single time-range rule that auto-applies a theme preset.
class ThemeScheduleRule {
  final int startHour; // 0–23
  final int endHour;   // 0–23 (exclusive — use 24 for midnight)
  final String presetKey;

  const ThemeScheduleRule({
    required this.startHour,
    required this.endHour,
    required this.presetKey,
  });

  Map<String, dynamic> toJson() => {
    'startHour': startHour,
    'endHour': endHour,
    'presetKey': presetKey,
  };

  static ThemeScheduleRule fromJson(Map<String, dynamic> j) => ThemeScheduleRule(
    startHour: j['startHour'] as int,
    endHour:   j['endHour']   as int,
    presetKey: j['presetKey'] as String,
  );

  bool isActiveNow() {
    final hour = DateTime.now().hour;
    if (startHour <= endHour) {
      return hour >= startHour && hour < endHour;
    } else {
      // Wraps midnight, e.g. 22–6
      return hour >= startHour || hour < endHour;
    }
  }

  String get timeLabel {
    String fmt(int h) {
      if (h == 0 || h == 24) return '12 AM';
      if (h < 12) return '$h AM';
      if (h == 12) return '12 PM';
      return '${h - 12} PM';
    }
    return '${fmt(startHour)} – ${fmt(endHour)}';
  }
}

/// Service that checks schedule rules every 60 seconds and applies the matching theme.
class ThemeSchedulerService {
  Timer? _timer;
  List<ThemeScheduleRule> _rules = [];
  bool _enabled = false;

  /// Callback to apply a preset — wire this to AppState.setThemePreset
  final Future<void> Function(String presetKey) onApplyPreset;

  ThemeSchedulerService({required this.onApplyPreset});

  void update({required bool enabled, required List<ThemeScheduleRule> rules}) {
    _enabled = enabled;
    _rules = rules;
    if (enabled) {
      _checkAndApply(); // Immediate check
      _timer ??= Timer.periodic(const Duration(minutes: 1), (_) => _checkAndApply());
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _checkAndApply() {
    if (!_enabled || _rules.isEmpty) return;
    for (final rule in _rules) {
      if (rule.isActiveNow()) {
        onApplyPreset(rule.presetKey);
        return;
      }
    }
  }

  /// Force-trigger a check (for "Test Now" button)
  void triggerNow() => _checkAndApply();

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
