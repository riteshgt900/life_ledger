# AI Error Log
> This file tracks errors, failed approaches, and bugs encountered during AI-assisted development. Used for backtracking and avoiding repeated mistakes.

## How To Use This File
- AI must log every error encountered during development.
- AI must log every approach that FAILED and why.
- Before starting any task, AI should scan this file for related past errors.
- Never delete entries — only append.

---

## Log Entries

### ✅ [ERR-SCH-01] Database Schema Mismatch
- **Date**: 2026-03-13 (Fixed)
- **Task Being Attempted**: Infrastructure Analysis
- **Error Message or Symptom**: `onCreate` lacked `tags` and `is_flagged` columns; schema version desynced.
- **Resolution**: Seeded `db_schema_version` to `18`. Aligned `_onCreate` with Entity maps. Purged dead upgrade columns. [FIXED 2026-03-13]

### ✅ [ERR-AI-KEY] Literal String Interpolation in Storage
- **Date**: 2026-03-13 (Fixed)
- **Task Being Attempted**: Security Service Analysis
- **Error Message or Symptom**: `\${now.year}` used as literal text in storage keys.
- **Resolution**: Corrected interpolation to standard `${}` in `SecureStorageService`. [FIXED 2026-03-13]

### ❌ [ERR-BLD-01] Tree Shaking Icons Failure
- **Date**: 2026-02-28 (Historical Reference)
- **Task Being Attempted**: Release Build Generation
- **Error Message or Symptom**: `Error: Avoid non-constant invocations of IconData or try to build again with --no-tree-shake-icons.`
- **Lesson Learned**: Always use `--no-tree-shake-icons` for release builds of this project due to dynamic icon data in constants.
### ❌ [ERR-IMP-01] Missing Import after UI Refactor
- **Date**: 2026-03-13
- **Task Being Attempted**: AddEventScreen Redesign
- **Error Message or Symptom**: `Error: The getter 'PermissionService' isn't defined for the type '_AddEventScreenState'.`
- **Resolution**: Restored missing `PermissionService` import that was accidentally deleted during the `multi_replace_file_content` call.
- **Lesson Learned**: Always double-check imports when doing large-scale file overhauls, especially when adding new components.
