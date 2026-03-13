# Troubleshooting Guide

This document lists common issues, build errors, and runtime glitches encountered in Life Ledger, along with their solutions.

## 1. Build & Compile Issues

### ❌ Error: `Cannot tree shake icons fonts`
- **Symptom**: Build fails when running `flutter build apk`.
- **Cause**: The project uses `IconData` in non-constant contexts (e.g., dynamic icons for custom categories).
- **Fix**: Run the build with the `--no-tree-shake-icons` flag:
  ```bash
  flutter build apk --release --split-per-abi --no-tree-shake-icons
  ```

### ❌ Error: `Duplicate class found` (Android)
- **Symptom**: Android build fails with a long list of duplicate classes.
- **Cause**: Conflict between `google_mlkit_text_recognition` and other Google Play Services dependencies.
- **Fix**: Run `flutter clean`, delete the `android/.gradle` folder, and rebuild. Ensure `multiDexEnabled true` is set in `app/build.gradle`.

### ❌ Error: `ListToCsvConverter` undefined
- **Symptom**: Analyzer error or build failure in `test_csv.dart`.
- **Cause**: Missing `csv` package or incorrect import.
- **Fix**: Ensure `csv: ^7.1.0` is in `pubspec.yaml` and imported correctly as `import 'package:csv/csv.dart';`.

---

## 2. Runtime & Logic Issues

### ⚠️ Symptom: App crashes on Fresh Install
- **Root Cause**: Database schema mismatch between `onCreate` and `version 18` migration.
- **Prevention**: Ensure that `onCreate` in `AppDatabase` includes all columns added in historical `onUpgrade` steps (e.g., `tags` and `is_flagged` in `life_events`).

### ⚠️ Symptom: AI Assistant "Limit Reached" incorrectly
- **Root Cause**: Literal string interpolation in `SecureStorageService` prevents the date-based counter from rolling over.
- **Fix**: Ensure keys are generated with `now.year.toString()` instead of literal `\${now.year}`.

### ⚠️ Symptom: Category Icons missing in some lists
- **Root Cause**: Custom categories might not be initialized on app boot.
- **Fix**: Verify `AppState.initialize()` calls `_loadCustomCategories()`.

---

## 3. Integration Issues

### ⚠️ Symptom: Google Drive Backup fails
- **Checks**:
  1. Verify the `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are present and match the current Firebase/Google Cloud project.
  2. Ensure the user is signed in with appropriate scopes (`https://www.googleapis.com/auth/drive.file`).
  3. Check the device's internet connection.

### ⚠️ Symptom: Biometric prompt doesn't appear
- **Checks**:
  1. Ensure biometrics are enrolled on the device.
  2. Verify `Security` is enabled in app **Settings**.
  3. Check if the app has `USE_BIOMETRIC` permission in AndroidManifest.

---

## 4. Debugging Toolkit

- **View Logs**: Use `flutter logs` or the VS Code Debug Console.
- **Inspect Database**: Pull the `.db` file using `adb pull` (Android) and open with `DB Browser for SQLite`.
- **Reset App**: Use `AppState.resetAllData()` from the **Settings > Advanced** menu (if available) or clear app data via OS settings.
