# Project Roadmap

This document outlines the strategic direction and technical evolution of Life Ledger.

## 🟢 Priority 1: Immediate Stability (Next 2 Weeks)
- **Schema Alignment**: Refactor `AppDatabase._onCreate` to include all version 18 columns (`tags`, `is_flagged`, `receipt_path`) to prevent fresh install crashes.
- **Storage Fix**: Correct the string interpolation bug in `SecureStorageService` where `\${now.year}` is being stored literally.
- **Analyzer Cleanup**: Address the ~290 lint warnings to reach a zero-warning baseline for future builds.

## 🟡 Priority 2: Enhanced Intelligence (Next 1 Month)
- **Smart Keyboard**: Implement a custom numeric keyboard with a built-in calculator for amount entry.
- **Batch Processing**: Allow AI Assistant to categorize multiple un-categorized transactions in one prompt.
- **Contextual Notifications**: AI-powered reminders (e.g., "You've spent 80% of your food budget this week, want to skip dining out?").

## 🟠 Priority 3: Architecture Modernization (Next 3 Months)
- **AppState Decomposition**: Break the monolithic `AppState` into specialized Providers (e.g., `FinanceProvider`, `LifeProvider`, `AIProvider`).
- **Repository Pattern**: Introduce a proper Repository layer between `AppState` and `AppDatabase` for cleaner testing.
- **Encryption**: Implement SQLCipher for database-level encryption of sensitive financial records.

## 🔴 Priority 4: Future Horizons (Long-term)
- **Cross-Platform Sync**: Complement Google Drive with a custom P2P sync engine for multi-device support.
- **Web Portal**: Read-only web dashboard for deep financial analysis on desktop.
- **Life Dashboard 2.0**: A "Personal Year in Review" system with AI-generated storytelling of the user's autobiography.
---
*Note: This roadmap is living and will be updated as new technical debt or user requests are identified.*
