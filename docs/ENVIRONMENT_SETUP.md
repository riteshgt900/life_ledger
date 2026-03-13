# Environment Setup & Configuration

This document provides step-by-step instructions for setting up the Life Ledger development environment.

## 1. Prerequisites

- **Flutter SDK**: v3.11.0 or higher.
- **Java JDK**: v17 (required for Android builds).
- **Node.js**: (Optional) for running local tools or scripts.
- **IDE**: VS Code (recommended) or Android Studio.

## 2. Local Installation

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd life_ledger
   ```

2. **Get dependencies**:
   ```bash
   flutter pub get
   ```

3. **Check environment**:
   ```bash
   flutter doctor
   ```

## 3. Configuration & API Keys

The app requires several external keys to function fully.

### 3.1 Google Gemini (AI)
- **Purpose**: Powering the Assistant and smart categorization.
- **Key**: Create at [Google AI Studio](https://aistudio.google.com/).
- **Setup**: In the app, go to **Settings > AI Settings** and paste your API key.

### 3.2 Firebase / Google Cloud (Backup & OCR)
- **Purpose**: Google Drive backup and Google ML Kit.
- **Files**: 
    - Android: `android/app/google-services.json`.
    - iOS: `ios/Runner/GoogleService-Info.plist`.
- **Note**: Ensure the web client ID is correctly configured for `google_sign_in`.

## 4. Environment Variables

| Variable | Description | Example | Required? |
|----------|-------------|---------|-----------|
| `AI_API_KEY` | Gemini API Key | `AIzaSy...` | No (can set in app) |
| `DAILY_AI_LIMIT` | Default fallback limit | `50` | No |

## 5. IDE Setup Recommendations

### VS Code Extensions:
- `Dart`
- `Flutter`
- `Awesome Flutter Snippets`
- `Better Comments`
- `Error Lens`

### Settings:
Enable `formatOnSave` in your VS Code `settings.json` for consistent code formatting.

## 6. Running the App

### Debug Mode:
```bash
flutter run
```

### Release Mode (Build):
```bash
flutter build apk --release --split-per-abi --no-tree-shake-icons
```

## 7. Troubleshooting Setup

- If dependencies fail to fetch, try `flutter pub cache repair`.
- If the build hangs on Android, ensure your Gradle version in `android/build.gradle` is compatible with your JDK.
