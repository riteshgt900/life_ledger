# Changelog

All notable changes to the Life Ledger project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.1.0] - 2026-03-13

### Added
- **Premium UX Suite**: 
  - Centralized `HapticSystem` for semantic tactile feedback.
  - Global `PageTransitionsTheme` (Cupertino-style fluidity).
  - Advanced micro-animations (Shimmers, Pulsed FAB, Staggered entries).
- **Tester Agent Suite (In Progress)**: Comprehensive automated verification for UI Vibe, Math Integrity, and AI Logic.
- **Update-Friendly Infrastructure**: 
  - Dynamic schema validation and auto-repair.
  - Resilient state initialization with error boundaries.
- **Smart Currency Formatting & Scaling**:
  - Global `AppFormat` integration for intelligent abbreviations (K, L, Cr, KCr).
  - UI scaling resiliency using `FittedBox` to prevent overflow in hero areas.

### Changed
- **Professionalism Overhaul**: Removed all emojis; replaced with high-end Phosphor/Material icons for a minimalist aesthetic.
- **Glass System**: Enhanced `GlassCard` with integrated shimmer support for better visual hierarchy.

---

## [1.0.0] - 2026-03-13

### Added
- **Documentation Suite**: Added comprehensive technical documentation in the `/docs` folder including architecture, data flow, components, and development guides.
- **AI Logs**: Initialized `AI_SUCCESS_LOG.md` and `AI_ERROR_LOG.md` for session tracking.
- **Project Structure**: Organized files into `core`, `domain`, `infrastructure`, and `presentation` layers.

### Changed
- **AppState**: Centralized more logic from UI into the monolithic state orchestrator.
- **Database**: Updated to version 18 with improved indexing for timeline search.

### Security
- Added biometric gate using `local_auth`.
- Encrypted sensitive API keys in `flutter_secure_storage`.

---

## [0.9.0] - 2026-02-24
### Added
- **Life OS Hub**: Initial release of Health, Mind, and Productivity modules.
- **Gemini Integration**: Initial support for natural language transaction parsing.

---

## [0.1.0] - 2026-01-15
### Added
- Initial project structure.
- Basic SQLite integration for expenses.
