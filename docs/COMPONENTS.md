# Component Registry

This document catalogues the UI components and design system used in Life Ledger.

## Design System Summary

- **Theme**: Premium Dark (Glassmorphism inspired).
- **Core Colors**:
    - Background: `AnalysisColors.layer0` (#080D18)
    - Surface: `AnalysisColors.layer1` / `layer2` (semi-transparent with blur)
    - Accents: `AnalysisColors.accentPrimary` (Gold/Citrus), `AnalysisColors.accentSecondary` (Blue)
    - Semantic: `AnalysisColors.expense` (Red), `AnalysisColors.income` (Green)
- **Typography**: Inter (via Google Fonts).
- **Spacing**: Token-based system in `SpacingTokens`.

## Core UI Components (`lib/core/components`)

| Component | Purpose | Key Props |
|-----------|---------|-----------|
| `PremiumButton` | Unified button with primary/secondary/ghost variants | `label`, `onTap`, `variant`, `isLoading` |
| `MetricCard` | Displaying KPIs with trend indicators | `title`, `value`, `icon`, `color` |
| `CustomNumpad` | Custom financial input pad | `onKeyPressed`, `onBackspace`, `onClear` |
| `GlassContainer` | Standard container with backdrop blur and border | `child`, `opacity`, `blur` |
| `CategoryPill` | Displaying category icons and names with color-coding | `category`, `onTap` |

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
