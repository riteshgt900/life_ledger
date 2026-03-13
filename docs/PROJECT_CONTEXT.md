# Life Ledger Project Context
Last updated: 2026-03-07

## 1. Project Snapshot
- App type: Flutter mobile app (`provider` + `sqflite`) for personal finance + life tracking.
- Codebase size (approx):
  - `lib` Dart files: 101
  - `lib` LOC: 25,210
  - Screen files: 68
  - Service files: 10
  - SQLite tables: 43
- Tests:
  - `flutter test`: passing (19 tests)
  - Test footprint is narrow and mostly logic-smoke style.
- Static analysis:
  - `flutter analyze`: 292 issues
  - Current hard error: `test_csv.dart:4` (`ListToCsvConverter` undefined)

## 2. Product Scope and Module Layout
The app is positioned as an "all-in-one life ledger":
- Finance: events, budgets, bills, savings, subscriptions, recurring, debts, analytics, export.
- Life domains: health, mind, productivity, learning, travel, vault, shopping.
- AI: Gemini-powered parsing, receipt extraction, and insight/chat.
- Security and personalization: biometric gate, theme system, custom categories.

Primary folders:
- `lib/core`: theme, constants, shared services, app state.
- `lib/domain`: entities and parsing models.
- `lib/infrastructure`: SQLite DB + platform services (biometric, drive).
- `lib/presentation`: screens and UI widgets by feature area.

## 3. Runtime Architecture
## 3.1 App Boot Flow
Entry flow:
1. `lib/main.dart`
2. `NotificationService.init()` + daily nudge scheduling
3. `ChangeNotifierProvider<AppState>` with `AppState.initialize()`
4. `SplashScreen` -> `AppEntryPoint`
5. `Onboarding` gate via `SharedPreferences`
6. `AuthGate` (biometric lock if enabled)
7. `MainShell` (bottom navigation + add-event sheet)

Key note:
- `AppState` is the central orchestrator and mutable cache for almost every feature domain.

## 3.2 State Management Model
`AppState` is a large monolithic store:
- Holds UI state, dashboard aggregates, and domain datasets across finance + life modules.
- Owns writes to DB by calling `AppDatabase` directly.
- Triggers side effects (notifications, recurring auto-posts, permission requests).

Tradeoff:
- Very fast to ship features.
- High coupling between UI, domain rules, and persistence.
- Regression risk is high when touching shared state paths.

## 3.3 Data Layer
`AppDatabase` is a singleton with a single SQLite DB (`life_ledger.db`) and version `17`.
- Large surface: schema creation, migrations, and all CRUD/query/report logic in one class.
- Includes domain queries for finance, debt/split, health, mind, productivity, travel, vault, shopping.
- Also includes import/export JSON logic and CSV query helpers.

## 4. Integration Surface
## 4.1 External APIs and SDKs
- Gemini: `google_generative_ai` via `AIService`.
- OCR: `google_mlkit_text_recognition`.
- Google Drive backup: `google_sign_in` + Drive API.
- Notifications: `flutter_local_notifications` + `timezone`.
- Security: `local_auth`, `flutter_secure_storage`.
- Share/export: `share_plus`, `pdf`, `csv`.

## 4.2 Platform Permissions
Android manifest includes camera, media, mic, notifications, exact alarms, biometric.
iOS Info.plist includes camera/mic/speech keys.

Important gap:
- `PermissionService.requestGallery()` uses `Permission.photos`, but Info.plist currently has no `NSPhotoLibraryUsageDescription`.

## 5. Quality Baseline
## 5.1 Tests
`test/widget_test.dart` contains:
- Recurring date math checks.
- Basic budget/net worth arithmetic checks.
- Bill reminder date logic checks.
- Minimal empty-state widget check.

Coverage gaps:
- No end-to-end persistence tests.
- No migration contract tests.
- No integration tests for backup/restore, AI parsing, notifications, or category hierarchy.

## 5.2 Analyzer
Current analyzer state:
- 292 issues.
- 1 compile error from `test_csv.dart`.
- Many duplicate imports, deprecated API usage, async context issues, and lint drift.

This means static quality debt is high and can hide real regressions.

## 6. High-Risk Findings (Prioritized)
## P0-1: Fresh-install schema mismatch can break core writes/queries
Evidence:
- DB version is `17`: `lib/infrastructure/database/app_database.dart:32`
- `life_events` onCreate lacks `tags` and `is_flagged`: `:40-64`
- `custom_categories` onCreate lacks `parent_path`: `:268-274`
- These fields are only added in `onUpgrade(oldVersion < 17)`: `:834-844`
- `LifeEvent.toMap()` always writes `tags` and `is_flagged`: `lib/domain/entities/entities.dart:188-189`
- Inserts use `event.toMap()` directly: `lib/infrastructure/database/app_database.dart:1039-1043`
- Custom category query sorts by `parent_path`: `:2000`

Impact:
- New installs can fail when inserting events or loading custom categories.
- Existing upgraded installs may work, masking the issue during local testing.

## P0-2: Backup/restore is incomplete for most feature tables
Evidence:
- Export includes only a subset of tables: `app_database.dart:1529-1542`
- Import clears/inserts only a subset: `:1549-1582`
- Many later-phase tables (health, mind, habits, travel expansion, vault, shopping, recurring, bills, savings, investments, etc.) are excluded.

Impact:
- User trust risk: backup/restore can silently lose significant data.

## P0-3: Daily AI call counter has a date interpolation bug
Evidence:
- Escaped interpolation is literal text:
  - `secure_storage_service.dart:41` -> `'\${now.year}-\${now.month}-\${now.day}'`
  - `secure_storage_service.dart:58` -> same

Impact:
- Counter does not roll by real date.
- "daily limit used" UI can be inaccurate over time.

## P1-1: Event duplication action likely inserts invalid duplicate
Evidence:
- Duplicate flow uses `e.copyWith(...)` then `state.addEvent(newEvent)`:
  - `event_detail_screen.dart:629-636`
- `LifeEvent.copyWith` preserves `id`:
  - `entities.dart:133-135`
- `addEvent` passes existing `financialDetail` object through:
  - `app_state.dart:552-553`

Impact:
- Duplicate action can fail on primary key collision.
- Financial detail may still point to old `event_id`, creating linkage issues.

## P1-2: Recurring income flag can be lost on toggle
Evidence:
- Toggle rebuilds `RecurringTransaction` without `isIncome`:
  - `recurring_manager_screen.dart:40-49`

Impact:
- Income recurring rules can silently convert to expense behavior.

## P1-3: Custom category hierarchy logic is inconsistent
Evidence:
- `rootCategories` returns all custom categories, not only custom roots:
  - `category_constants.dart:105-108`
- `getChildren` only reads defaults, ignores custom children:
  - `:111-112`
- Startup initialize does not load custom categories:
  - `app_state.dart:218-235` (no custom-category load in init path)

Impact:
- Custom taxonomy can render incorrectly in selectors.
- App restart can lose in-memory custom category context until manually reloaded.

## P1-4: Finance Hub budget key mismatch
Evidence:
- Finance Hub reads `b['limit_amount']`:
  - `finance_hub_screen.dart:109`
- Budget table/API uses `amount`:
  - `app_database.dart:1693-1699`

Impact:
- Budget overview math can show wrong values/fallbacks.

## P1-5: Potential iOS gallery permission failure
Evidence:
- Gallery requests `Permission.photos`: `permission_service.dart:22-26`
- Info.plist has camera/mic/speech keys only in this section:
  - `ios/Runner/Info.plist:50-55`

Impact:
- Gallery-based receipt selection can fail on iOS permission path.

## P2-1: Performance hotspots from N+1 query patterns
Evidence:
- Event fetch loads events, then one financial query per event:
  - `app_database.dart:1089-1098`
  - `app_database.dart:1114-1122`
  - Similar pattern in search path.

Impact:
- Timeline/search performance degrades with data growth.

## P2-2: AI settings limit is not enforced in AI service
Evidence:
- `AIService` enforces only per-minute in-memory cap (`15/min`):
  - `ai_service.dart:22, 66-71`
- It increments call count but does not read/enforce stored daily limit:
  - `ai_service.dart:93`
  - no `getApiLimit()` usage in service logic.

Impact:
- User-configured daily cap is informational only.

## P2-3: Backup UX triggers interactive sign-in on screen load
Evidence:
- `BackupScreen.initState` immediately calls `_checkSignIn()`:
  - `backup_screen.dart:28-34`
- Service `signIn()` is interactive:
  - `google_drive_service.dart:18-21`

Impact:
- Unexpected auth prompt and poor UX when entering backup screen.

## 7. Architectural Debt Summary
Primary debt themes:
- Monolithic state and DB layers.
- Schema/model drift across phases.
- Feature growth outrunning test and migration safety.
- High analyzer debt obscuring real regressions.

## 8. Context for Future Fixes
## 8.1 Immediate Stabilization Queue
1. Fix schema parity for onCreate vs v17 expectations.
2. Expand backup/export/import to all persisted tables.
3. Fix secure-storage date interpolation.
4. Repair duplicate-event flow to create new IDs and linked financial IDs.
5. Preserve `isIncome` in recurring toggle.
6. Fix budget key mismatch (`limit_amount` -> `amount`).
7. Add iOS photo-library usage description.
8. Remove analyzer hard error in `test_csv.dart`.

## 8.2 Hardening Queue
1. Add migration contract tests:
   - New install schema test.
   - Upgrade path tests for vX -> latest.
2. Add backup round-trip tests for all tables.
3. Add core integration tests for:
   - Add event (expense/income) write path.
   - Category builder read/write path.
   - Recurring auto-post behavior.
4. Refactor event read paths to join financial details in fewer queries.

## 8.3 Feature Development Guidance
When adding new features:
1. Add entity model.
2. Add table + migration + onCreate parity in same PR.
3. Add AppDatabase CRUD/query API.
4. Add AppState load/cache + operations.
5. Add UI screen + navigation entry.
6. Update backup export/import schema.
7. Add tests for migration + round-trip persistence.

## 9. Key Files to Start From
- Boot and shell:
  - `lib/main.dart`
- State orchestration:
  - `lib/core/utils/app_state.dart`
- Persistence and migrations:
  - `lib/infrastructure/database/app_database.dart`
- Domain models:
  - `lib/domain/entities/entities.dart`
  - `lib/domain/models/ai_parsed_response.dart`
- AI and OCR:
  - `lib/core/services/ai_service.dart`
  - `lib/core/services/ocr_service.dart`
- Backup/export:
  - `lib/presentation/screens/backup/backup_screen.dart`
  - `lib/infrastructure/services/google_drive_service.dart`
  - `lib/core/services/export_service.dart`
- Category system:
  - `lib/core/constants/category_constants.dart`
  - `lib/presentation/screens/tools/category_builder_screen.dart`
- Recurring engine:
  - `lib/core/services/recurring_engine_service.dart`
  - `lib/presentation/screens/recurring/`

## 10. Current Assumptions
- This context is based on repository state as of 2026-03-07.
- Repository currently has pre-existing local uncommitted changes in core files (not modified by this analysis artifact).
- Findings are static-analysis and code-path based; runtime behavior still needs device-level validation for permissions, notifications, and background scheduling.
