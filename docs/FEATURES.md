# Feature Registry

Life Ledger is a comprehensive system divided into three primary hubs: **Finance**, **Life OS**, and **Ecosystem/AI**.

---

## 1. Finance Hub (The "Ledger")

| ID | Feature | Status | Key Files |
|----|---------|--------|-----------|
| **FIN-01** | Transaction Entry | Implemented | `add_event_screen.dart`, `app_state.dart` |
| **FIN-02** | Multi-account Support | Implemented | `finance_hub_screen.dart`, `entities.dart` |
| **FIN-03** | Budgeting System | Implemented | `budget_manager_screen.dart`, `AppDatabase` |
| **FIN-04** | Bill Reminders | Implemented | `bill_reminders_screen.dart`, `NotificationService` |
| **FIN-05** | Debt & Split Tracking | Implemented | `debt_manager_screen.dart`, `split_expense_screen.dart` |
| **FIN-06** | Recurring Transactions | Implemented | `recurring_manager_screen.dart`, `RecurringEngine` |
| **FIN-07** | Investment & Wealth | Implemented | `wealth_hub_screen.dart`, `investment_form.dart` |
| **FIN-08** | Net Worth Tracking | Implemented | `you_screen.dart`, `AppState.netWorth` |

### Core Rules:
- **FIN-01**: Supports AI-powered auto-categorization and live budget metering during entry.
- **FIN-05**: Automatically creates "Settlement" entries when a debt is marked as paid.

---

## 2. Life OS Hub (The "Digital Autobiography")

| ID | Feature | Status | Key Files |
|----|---------|--------|-----------|
| **LIFE-01** | Health Dashboard | Implemented | `health_dashboard.dart`, `health_metrics` table |
| **LIFE-02** | Mood & Mind Journal | Implemented | `mind_hub_screen.dart`, `LifeEvent.moodScore` |
| **LIFE-03** | Habit Tracker | Implemented | `productivity_center.dart`, `habit` table |
| **LIFE-04** | Travel & Trips | Implemented | `trip_list_screen.dart`, `trip_detail_screen.dart` |
| **LIFE-05** | Secure Vault | Implemented | `vault_hub_screen.dart`, `vault_item` table |
| **LIFE-06** | Shopping Lists | Implemented | `shopping_hub_screen.dart`, `shopping_item` table |

### Core Rules:
- **LIFE-04**: One Trip can contain many `LifeEvent` IDs.
- **LIFE-05**: Items in the vault are hidden unless Biometric authentication is passed.

---

## 3. AI & Ecosystem Features

| ID | Feature | Status | Key Files |
|----|---------|--------|-----------|
| **AI-01** | Gemini Assistant | Implemented | `ai_assistant_screen.dart`, `AIService` |
| **AI-02** | Receipt OCR | Implemented | `ocr_service.dart`, `AddEventScreen` |
| **AI-03** | AI Reporting | Implemented | `ai_reporting_screen.dart`, `Gemini` |
| **ECO-01** | Cloud Backup | Implemented | `backup_screen.dart`, `GoogleDriveService` |
| **ECO-02** | Export (PDF/CSV) | Implemented | `export_service.dart`, `FinanceHub` |
| **ECO-03** | Custom Theme Engine | Implemented | `custom_theme_screen.dart`, `ThemeScheduler` |

### Core Rules:
- **ECO-03**: Supports schedule-based theme switching (e.g., specific theme for night).

---

## 4. Infrastructure & UX Improvements

| ID | Feature | Status | Key Files |
|----|---------|--------|-----------|
| **INF-01** | Atomic Reliability | Implemented | `app_database.dart`, `app_state.dart` |
| **UX-01** | Premium Haptic Engine | Implemented | `haptic_system.dart` |
| **UX-02** | Fluid Motion Suite | Implemented | `app_theme.dart`, `home_screen.dart` |
| **UX-03** | Smart Currency Formatting | Implemented | `formatting_utils.dart`, `AppFormat` |

### Core Rules:
- **INF-01**: Mandatory schema repair on every startup to ensure update-friendliness.
- **UX-01**: Semantic haptics (Light/Medium/Heavy) based on action intent.
- **UX-02**: Staggered list entries and global Cupertino transitions.
- **UX-03**: Intelligent scaling (L/Cr/KCr) with `FittedBox` overflow prevention for high-value resilience.

---

## 4. Feature Dependencies

- **Budgets** require **Transactions** to have a valid category.
- **Debts** require **Persons** to be registered in the system.
- **Trip Budgets** aggregate all **Transactions** linked via `trip_id`.
- **Net Worth** aggregates **Accounts**, **Investments**, and **Debts**.
