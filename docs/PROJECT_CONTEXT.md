# Project Context: Life Ledger

This document serves as the master reference for the Life Ledger project, detailing its purpose, business logic, and operational environment.

## 1. Project Purpose
Life Ledger is a "Lifetime Digital Autobiography" system. It aims to be the single source of truth for a user's life, combining:
- **Financial Tracking**: Comprehensive expense/income management, budgeting, and net worth analysis.
- **Life OS**: Tracking wellness (health/mind), growth (learning/productivity), and experiences (travel/shopping).
- **AI Intelligence**: Using Gemini AI for smart parsing, receipt OCR, and conversational insights.

## 2. Target Users
- Individuals wanting a high-fidelity record of their financial and personal history.
- Users looking for a "private-first" alternative to cloud-only finance apps.
- Power users who value customizability (categories, themes, automation).

## 3. Core Business Logic Rules
- **Everything is a LifeEvent**: All data entries (expenses, habit completions, health logs) are stored as `LifeEvent` objects in the database.
- **Single Currency Baseline**: While multiple currencies may be supported in UI, the system calculates and stores values in a primary baseline (INR).
- **Local First**: Persistence is primarily SQLite. Cloud sync (Google Drive) is an optional, user-triggered backup.
- **Privacy Core**: Financial and personal data never leaves the device unless explicitly sent to AI services or backup. Biometric lock is the primary gate.

## 4. User Journey Maps

### 4.1 Daily Expense Entry
`MainShell` -> `FAB (+)` -> `AddEventScreen` -> `Numpad Input` -> `Category Selection` -> `Save` -> `Timeline Update`.

### 4.2 Split/Settle Flow
`Timeline` -> `EventDetail` -> `Split Action` -> `Select Person` -> `Assign Amounts` -> `Save Split`.
`Debt Summary` -> `Settle Action` -> `Mark as Paid` -> `Reimbursement Entry Created`.

### 4.3 Trip Tracking
`Life Hub` -> `Trips` -> `Create Trip` -> `Link Expenses during entry` -> `Trip Dashboard (Budget vs Actual)`.

## 5. Environment Modes
- **Development**: Debug mode with performance overlays and detailed logging.
- **Production**: Release mode with biometric lock enabled and minimized logging.

## 6. Design System Summary
- **Typography**: `Outfit` and `Inter` (dynamic selection).
- **Core Palette**: 
    - `Primary`: Gold/Citrus (#FFD700 / #FFB800)
    - `Secondary`: Stealth Blue
    - `Danger`: Semantic Red (#FF4B4B)
    - `Success`: Semantic Green (#00C853)
- **Glassmorphism**: 10-20px backdrop blur used on all major overlays and the navigation bar.

## 7. Security & Authentication
- **Biometric Gate**: Uses `local_auth` to lock the app.
- **Secure Storage**: `flutter_secure_storage` used for sensitive keys like AI API keys and daily limits.
- **Encryption**: Database file is unencrypted, but hosted in the app's private data storage.

## 8. High-Risk Findings (Technical Debt)
> [!WARNING]
> **Schema Drift**: The SQLite version is v18, but `onCreate` sometimes lags behind incremental `onUpgrade` migrations. Always verify `onCreate` parity when adding columns.

> [!IMPORTANT]
> **Monolithic AppState**: `AppState` handles everything from DB writes to UI tab swapping. This makes testing difficult and increases the risk of side-effect bugs.

> [!CAUTION]
> **Backup Completeness**: Not all tables are currently included in the JSON export/import. Verify `AppDatabase.exportToJson` before marking a new feature as "backup-safe".
