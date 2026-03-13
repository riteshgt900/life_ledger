import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Vibe Audit: UI & Professionalism', () {
    final libDir = Directory('lib');

    test('Emoji-Free Cleanup Scan', () {
      finalFilesWithPattern(
        pattern: RegExp(r'[\u{1F300}-\u{1F9FF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}]', unicode: true),
        message: 'Emojis detected in professional codebase. Please use Material Symbols.',
      );
    });

    test('Semantic Haptics Enforcement', () {
      finalFilesWithPattern(
        pattern: RegExp(r'HapticFeedback\.'),
        message: 'Legacy HapticFeedback detected. Please use HapticSystem utility.',
        excludePaths: ['haptic_system.dart'], // Exclude the utility itself
      );
    });

    test('Explicit Animation Enforcement', () {
      finalFilesWithPattern(
        pattern: RegExp(r'\.animate\(\)'),
        message: 'Implicit .animate() detected. Please use explicit Animate() wrappers for update resiliency.',
      );
    });
  });
}

void finalFilesWithPattern({
  required RegExp pattern,
  required String message,
  List<String> excludePaths = const [],
}) {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) return;

  final matches = <String>[];
  final files = libDir.listSync(recursive: true).whereType<File>();

  for (final file in files) {
    if (!file.path.endsWith('.dart')) continue;
    if (excludePaths.any((p) => file.path.contains(p))) continue;

    final content = file.readAsStringSync();
    if (pattern.hasMatch(content)) {
      matches.add(file.path);
    }
  }

  if (matches.isNotEmpty) {
    fail('$message\nFound in:\n${matches.join('\n')}');
  }
}
