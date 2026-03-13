# Life Ledger Architecture

This document provides a technical deep-dive into the architecture of Life Ledger, a lifetime digital autobiography and personal finance system.

## High-Level Architecture

Life Ledger follows a layered architecture pattern, optimized for rapid feature development while maintaining a clean separation between UI and persistence.

```mermaid
graph TD
    UI[Presentation Layer - Widgets/Screens]
    Provider[State Management - AppState]
    Domain[Domain Layer - Entities/Models]
    Infra[Infrastructure Layer - Database/Services]
    DB[(SQLite - life_ledger.db)]
    AI[Generative AI / OCR Services]

    UI --> Provider
    Provider --> Infra
    Provider --> Domain
    Infra --> DB
    Infra --> AI
```

### 1. Presentation Layer (`lib/presentation`)
The UI is built with a feature-first organization.
- **Screens**: Full-page widgets (e.g., `FinanceHubScreen`, `LifeOSHubScreen`).
- **Widgets**: Reusable UI components (e.g., `PremiumButton`, `MetricCard`).
- **Navigation**: Controlled by `MainShell` using an `IndexedStack` for the 4 primary hubs (Home, Finance, Life, You).

### 2. State Management (`lib/core/utils/app_state.dart`)
The app uses a monolithic `AppState` class (via `provider`) as the central orchestrator.
- **Responsibilities**:
    - Centralized cache for all domain data (events, budgets, trips, etc.).
    - Business logic execution (e.g., splitting expenses, calculating net worth).
    - Triggering persistence calls to `AppDatabase`.
    - Managing global UI state (e.g., current tab, theme presets).
- **Update Cycle**: UI triggers a method -> `AppState` updates DB -> `AppState` refreshes local cache -> `notifyListeners()` -> UI rebuilds via `Consumer` or `Selector`.

### 3. Domain Layer (`lib/domain`)
Defines the core business objects and rules.
- **Entities**: Pure data classes with `toMap()` and `fromMap()` (e.g., `LifeEvent`, `FinancialDetail`).
- **Models**: Specialized data structures for logic (e.g., `AIParsedResponse`).
- **Enums**: Strongly typed categories like `EventType`, `TransactionType`, `Frequency`.

### 4. Infrastructure Layer (`lib/infrastructure`)
Handles communication with external systems.
- **Database (`app_database.dart`)**: A monolithic singleton managing SQLite. Includes complex joining logic to link `LifeEvent` with `FinancialDetail`.
- **Services**: Wrappers for hardware and external APIs:
    - `AIService`: Google Gemini integration.
    - `OCRService`: Google ML Kit for receipt scanning.
    - `NotificationService`: Local notifications and scheduling.
    - `GoogleDriveService`: Backup and restore via Google Drive API.
    - `PermissionService`: Centralized permission handling.

### 4.1 Resiliency Layer (Infrastructure Safety)
To ensure the app is "Update-Friendly", a safety layer monitors initialization:
- **Schema Repair**: `AppDatabase._verifyAllTableSchemas` cross-references the actual DB state with the expected version on every launch.
- **Fail-Safe Init**: `AppState.initialize` wraps all data loading in try-catch boundaries, preventing a single table corruption from bricking the entire UI.

## Database Design

Life Ledger uses SQLite (version 18 as of 3/13/2026).

### Core Relationship: Event-Financial Detail
The most critical link in the system.
- `life_events`: Stores the "What, When, Where" (title, category, timestamp, notes).
- `financial_details`: Stores the "Money" (amount, transaction type, linked account).
- Relationship: 1:1 via `eventId` (foreign key).

### Feature Modules
The database spans ~43 tables categorised into:
- **Finance Hub**: `budgets`, `savings_goals`, `bill_reminders`, `investments`, `insurance`, `credit_cards`, `fd_accounts`, `recurring_transactions`.
- **Life OS**: `health_metrics`, `habits`, `mind_entries`, `productivity_tasks`, `travel_expansion_info`, `vault_items`, `shopping_items`.
- **Social**: `persons`, `debts`, `expense_splits`.

## Authentication & Authorization Flow

The app implements a standard local-first secure access flow:
1. **SplashScreen**: Performs initialization.
2. **AppEntryPoint**: Checks if onboarding is complete via `SharedPreferences`.
3. **AuthGate**: If 'Security' is enabled in settings, triggers `local_auth` (Biometrics/PIN).
4. **MainShell**: Renders the authenticated dashboard.

## API Reference (External Services)

| Service | provider | Purpose | Data Flow |
|---------|----------|---------|-----------|
| **Gemini AI** | `google_generative_ai` | Financial analysis & Assistant | Title/Context -> AI -> Logic -> AppState |
| **ML Kit OCR** | `google_mlkit_text_recognition` | Receipt processing | Image Path -> OCR -> Parsed Map -> AddEvent Form |
| **Drive API** | `googleapis/google_sign_in` | Cloud Backup | DB File -> JSON Stream -> Google Drive Sync |

## Build & Deployment Pipeline

- **Tools**: VS Code, Flutter SDK, Android Studio, Xcode.
- **Optimization**: Uses `FlutterDisplayMode` for high refresh rates on Android.
- **Icon Generation**: `flutter_launcher_icons` with adaptive icon support.
- **Building**: Standard release build with `--no-tree-shake-icons` (due to dynamic category icons).
