# Life Ledger

**Life Ledger — A lifetime digital autobiography system.**

Life Ledger is a high-fidelity, private-first mobile application built with Flutter that serves as a single source of truth for your personal finance and life experiences.

## 🎯 Key Missions
- **Financial Mastery**: Granular tracking of every rupee with AI-assisted categorization.
- **Life OS**: Documenting your health, mind, habits, and travels in one unified timeline.
- **Privacy First**: Local-first persistence with optional encrypted cloud backup.
- **Premium UX**: Semantic haptics, staggered fluid animations, and high-fidelity glass surfaces.
- **Atomic Reliability**: Self-healing database architecture for resilient app updates.

## 🚀 Technical Features
- **Frontend**: Flutter (Provider + Custom Design System).
- **Persistence**: SQLite (v18) with joined entity mapping.
- **AI/ML**: Google Gemini (Assistant/Parsing) + ML Kit (OCR).
- **Security**: Local Biometric (FaceID/Fingerprint) + Secure Storage.
- **Ecosystem**: PDF/CSV exporting, Google Drive Sync, Theme Scheduling.

## 📂 Project Structure
```text
lib/
├── core/           # Design system, shared services, and util classes
├── domain/         # Pure entities, value objects, and enums
├── infrastructure/ # Database, API wrappers, and hardware services
├── presentation/   # Feature-mapped screens and UI widgets
└── main.dart       # Entry point and shell orchestration
```

## 📖 Documentation Suite
For detailed technical information, please refer to the **[Documentation Index (docs/DOCS_INDEX.md)](./docs/DOCS_INDEX.md)**.

- [Getting Started](./docs/ENVIRONMENT_SETUP.md)
- [Architecture Deep-Dive](./docs/ARCHITECTURE.md)
- [Component Registry](./docs/COMPONENTS.md)
- [Development Standards](./docs/DEVELOPMENT_GUIDE.md)

## 🛠 Installation & Setup
1. Ensure Flutter is installed (`flutter doctor`).
2. Run `flutter pub get`.
3. Configure your Gemini API key in **Settings > AI Settings** within the app.
4. Launch with `flutter run`.

## 📦 Build Instructions
To build a release APK, use the following command to ensure all dynamic icons are preserved:
```bash
flutter build apk --release --split-per-abi --no-tree-shake-icons
```
