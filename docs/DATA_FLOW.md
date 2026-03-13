# Data Flow

This document describes how data moves through the Life Ledger application, from user input to persistent storage.

## 1. Data Modification Flow (Write)

When a user performs an action (e.g., adding an expense, marking a habit as done), the following flow occurs:

```mermaid
sequenceDiagram
    participant User
    participant UI as Presentation (Screen/Widget)
    participant AS as AppState (Provider)
    participant DB as AppDatabase (Infrastructure)
    participant SQLite as SQLite (Disk)

    User->>UI: Action (e.g., Save)
    UI->>AS: Trigger Action (e.g., addExpense)
    AS->>AS: Update UI Loading State
    AS->>DB: Execute Query (e.g., insertEvent)
    DB->>SQLite: Commit Transaction
    SQLite-->>DB: Success
    DB-->>AS: Success
    AS->>AS: Refresh Cache (Reload Data)
    AS->>UI: notifyListeners()
    UI->>User: Update View
```

### Key Principles:
- **Single Source of Truth**: The `AppState` cache is the only data source components read from.
- **Reactive Updates**: Components never call `getEvents()` directly; they listen to `AppState`.
- **Async Persistence**: All database operations are `await`ed to ensure UI state remains consistent with disk state.

## 2. Data Retrieval Flow (Read/Boot)

Upon application startup:
1. `main()` calls `AppState.initialize()`.
2. `AppState` triggers parallel `_load...()` methods (e.g., `_loadEvents`, `_loadBudgets`).
3. Each method queries `AppDatabase`.
4. `AppDatabase` returns list of Maps.
5. `AppState` maps to Entities (`LifeEvent.fromMap`) and stores in private lists.
6. `notifyListeners()` triggers the first render.

## 3. Financial Calculation Flow

Aggregations (Total Spent, Net Worth) are calculated **on-demand** or during **refresh cycles** within `AppState`:
- **Current Month Spend**: Filter `events` by current month -> Sum `financialDetail.amount`.
- **Budget Progress**: Match `category` of `budget` against sum of `events` in that category.
- **Net Worth**: Sum of `Account` balances + `Investment` values - `Debt` totals.

## 4. AI / OCR Flow

Processing external data into the system:
1. **User** selects image or triggers assistant.
2. **UI** calls `AIService` or `OCRService`.
3. **Service** sends data to external API (Gemini / ML Kit).
4. **API** returns raw text components.
5. **Logic** cleans and maps raw text to a `LifeEvent` template.
6. **User** reviews/edits the template in `AddEventScreen`.
7. **Save** follows the standard Write flow.

## 5. Error Propagation Path

- **DB Errors**: Caught in `AppState` methods; displayed via `AppToast`.
- **API Errors**: Caught in services; returned as `null` or error objects to `AddEventScreen`.
- **Logic Errors**: Handled by try/catch blocks within `AppState`.
