import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Central service for requesting runtime permissions at the point of use.
/// Each method checks current status, requests if not granted, and opens
/// Settings if permanently denied.
class PermissionService {
  PermissionService._();

  // ── Camera ─────────────────────────────────────────────────────────────────

  /// Request camera permission before scanning receipts or QR codes.
  /// Returns true if permission was granted.
  static Future<bool> requestCamera(BuildContext? context) async {
    return _request(context, Permission.camera, 'Camera',
        'needed to scan receipts and QR codes');
  }

  // ── Gallery / Photos ───────────────────────────────────────────────────────

  /// Request photo library access before the image picker opens.
  static Future<bool> requestGallery(BuildContext? context) async {
    // Android 13+ uses READ_MEDIA_IMAGES; older versions use storage
    final permission = Permission.photos;
    return _request(context, permission, 'Photo Library',
        'needed to select receipt images');
  }

  // ── Microphone ─────────────────────────────────────────────────────────────

  /// Request microphone access before speech-to-text starts.
  static Future<bool> requestMicrophone(BuildContext? context) async {
    return _request(context, Permission.microphone, 'Microphone',
        'needed for voice input in the AI assistant');
  }

  // ── Notifications ──────────────────────────────────────────────────────────

  /// Request notification permission (Android 13+ only; no-op on older).
  static Future<bool> requestNotifications(BuildContext? context) async {
    return _request(context, Permission.notification, 'Notifications',
        'needed to remind you about upcoming bills and habits');
  }

  // ── Internal helper ────────────────────────────────────────────────────────

  static Future<bool> _request(
    BuildContext? context,
    Permission permission,
    String featureName,
    String reason,
  ) async {
    final status = await permission.status;

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      if (context != null && context.mounted) {
        await _showSettingsDialog(context, featureName, reason);
      }
      return false;
    }

    final result = await permission.request();
    if (result.isGranted) return true;

    if (result.isPermanentlyDenied && context != null && context.mounted) {
      await _showSettingsDialog(context, featureName, reason);
    }
    return false;
  }

  static Future<void> _showSettingsDialog(
    BuildContext context,
    String featureName,
    String reason,
  ) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$featureName Permission Required'),
        content: Text(
          '$featureName access is $reason.\n\n'
          'Please enable it in your device Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
