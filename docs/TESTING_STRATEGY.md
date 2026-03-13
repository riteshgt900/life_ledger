# Testing Strategy

This guide details how to verify the correctness of the Life Ledger codebase.

## 1. Testing Philosophy
- **AppState First**: 80% of bugs live in the state orchestrator. Unit tests should focus on `AppState` methods.
- **UI Smoke Tests**: Widget tests verify that large hubs (Finance, Life OS) render without crashing.
- **No Mock DB**: For complex queries, use an `in-memory` SQLite instance in tests rather than mocking the DB class.

## 2. Unit Testing (`AppState`)
Tests in `test/app_state_test.dart` (Example) should cover:
- **Data Load**: Verify `initialize()` correctly maps DB maps to Entities.
- **Filtering**: Sums and month filters must handle edge cases (leap years, month overlaps).
- **Mutation**: Adding an expense must update the `events` list and the `totalIncome/Expense` caches simultaneously.

## 3. Widget Testing
Located in `test/widget_test.dart`.
- Verify the `MainShell` navigation bar switches tabs.
- Verify that tapping the FAB opens the `AddEventScreen`.
- Verify that `AnalysisColors` apply correctly to a test widget.

## 4. Verification Commands

### Run All Tests:
```bash
flutter test
```

### Analyze Code (Lints):
```bash
flutter analyze
```

## 5. Manual QA Checklist
Always perform these checks after major structural changes:
1. **Biometric Lock**: Enable in Settings and ensure it guards app entry.
2. **AI Categorization**: Type "Swiggy 300" in Add Expense and verify the AI pill suggests "Food".
3. **Budget Meter**: Verify the red overspend warning appears when typing an amount above a category limit.
4. **Export/Import**: Perform a JSON export, reset the app, and import to verify data integrity.

## 6. Known "Unstable" Areas
- **Google ML Kit**: OCR testing requires a physical device or a simulator with camera support.
- **Notification Scheduling**: Hard to verify in standard unit tests; requires manual verification of the reminder queue.
