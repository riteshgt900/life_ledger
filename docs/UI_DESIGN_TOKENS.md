# UI Design Tokens

This document serves as the technical style guide for Life Ledger, detailing the design tokens used across the application.

## 1. Color System (`AnalysisColors`)

The system follows a "Layered Surface" approach for depth.

| Layer | Purpose | Midnight (Default) |
|---|---|---|
| `layer0` | Background | `#0A0C10` |
| `layer1` | Canvas | `#0D1117` |
| `layer2` | Card/Surface | `#13171F` |
| `layer3` | Elevation/Modals | `#1A1F2C` |
| `layer5` | Input Fields | `#252B3B` |

### Semantic Accents
- **Primary**: `#4F8EF7` (Electric Indigo) - Main branding.
- **Secondary**: `#26D9A8` (Emerald Teal) - Balance / Success.
- **Tertiary**: `#F5A623` (Warm Amber) - Goals / Warnings.
- **Danger**: `#F2614A` - Expenses / Deletion.

## 2. Theme Presets
Life Ledger supports 10+ dynamic themes. The logic for each is defined in `AnalysisColors`.

| Theme | Vibe | Primary Color |
|---|---|---|
| **Midnight** | Default Dark | Indigo Blue |
| **Cyberpunk** | High Contrast | Neon Pink / Cyan |
| **Forest** | Organic | Leaf Green |
| **Arctic** | Clean/Icy | Soft Blue |
| **Neon Matrix** | Hacker | Electric Green |
| **Sakura** | Soft/Floral | Rose Pink |

## 3. Spacing & Shapes (`SpacingTokens`)
To ensure a consistent layout, use these predefined radii and padding values:

| Token | Value | Applied To |
|---|---|---|
| `r3` | 12px | Input fields |
| `r5` | 20px | Main cards / Glass containers |
| `r6` | 24px | Bottom sheets |
| `p4` | 16px | Default padding |
| `p6` | 24px | Section spacing |

## 4. Glassmorphism Settings
Standardized glass effect for premium feel:
- **Backdrop Blur**: 15.0 - 20.0 (Sigma).
- **Opacity**: 10% - 25% based on background.
- **Border**: 1px Solid with 5% white lerp (`borderDefault`).

## 5. Typography
- **Headlines**: `Outfit` (Bold/Medium).
- **Body**: `Inter` (Regular).
- **Mono**: `JetBrains Mono` (Used in specific analysis screens).

## 6. Iconography Strategy
### No-Emoji Policy
To maintain a professional, high-end aesthetic, the use of standard Unicode emojis is **strictly prohibited** in the UI.
- **Why**: Emojis feel cartoonish and inconsistent across platforms.
- **Replacement**: Use Material Symbols/Icons exclusively.
- **Mood Icons**: All mood levels map to `Icons.sentiment_*` variants.
- **Semantic Icons**: Use `Icons.savings_rounded`, `Icons.receipt_long_rounded`, etc.
