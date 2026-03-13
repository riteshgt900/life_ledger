# Component Registry

This document catalogues the UI components and design system used in Life Ledger.

## Design System Summary

- **Iconography**: Minimalist & Professional (Moving away from emojis to vector icons).
- **Feedback**: Semantic Haptics & Fluid Motion.

## Core UI Components (`lib/core/components`)

| Component | Purpose | Key Props |
|-----------|---------|-----------|
| `GlassCard` | Semi-transparent card with blur and shimmer | `child`, `enableShimmer`, `onTap` |
| `HapticSystem` | Unified tactile feedback utility | `lightTap()`, `success()`, `heavyDelete()` |
| `SuccessCheckmark` | Drawing animation for positive reinforcement | `size`, `color` |
| `AppFormat` | Smart currency formatting utility | `smartCurrency()`, `compactCurrency()` |

## Navigation System

### `MainShell`
The root layout manager.
- **Technique**: `Stack` with an `IndexedStack` for persistency and a floating `_buildFloatingNavBar`.
- **Interactions**: Tapping the Center FAB opens the `AddEventScreen` modal.

## Major Feature Screens

### Finance Hub (`lib/presentation/screens/finance`)
- `FinanceHubScreen`: Overview of net worth, budgets, and upcoming bills.
- `TransactionTimeline`: Infinite scrolling list of life events.
- `BudgetManagerScreen`: CRUD for individual category budgets.

### Life OS Hub (`lib/presentation/screens/life_os`)
- `LifeOSHubScreen`: Dashboard for non-financial life domains.
- `HealthDashboard`: Metric tracking for Weight, BP, etc.
- `ProductivityCenter`: Habit tracking and daily tasks.

### Event Details (`lib/presentation/screens/event_detail`)
- `EventDetailScreen`: Comprehensive view of a single transaction or life entry.
- **Extended Panels**: Budget impact gauge, Tags row, Quick Actions (Duplicate, Share, Flag).

## Modal & Overlay System

The app uses standard `showModalBottomSheet` with custom styling for its entry forms.
- **AddEventScreen**: A specialized full-height modal for quick data entry.
- **CategoryPicker**: A bottom-sheet hierarchy for selecting categories.

## Styling Approach

- **Vanilla Flutter**: Most styling is done via `BoxDecoration` and `TextStyle`.
- **Tokens**: Colors are centralized in `AnalysisColors` (lib/core/theme/color_tokens.dart).
- **Animations**: Powered by `flutter_animate` for subtle entry and hover effects.
- **Resiliency**: The app uses `FittedBox` scaling patterns in the `HomeScreen` and `AddEventScreen` to ensure typography remains readable and overflow-free even with extremely large currency values.
