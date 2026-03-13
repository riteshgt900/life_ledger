# AI Error Log
> This file tracks errors, failed approaches, and bugs encountered during AI-assisted development. Used for backtracking and avoiding repeated mistakes.

## How To Use This File
- AI must log every error encountered during development.
- AI must log every approach that FAILED and why.
- Before starting any task, AI should scan this file for related past errors.
- Never delete entries — only append.

---

## Log Entries

### ❌ [ERR-SCH-01] Database Schema Mismatch
- **Date**: 2026-03-13 (Observed during analysis)
- **Task Being Attempted**: Infrastructure Analysis
- **Error Message or Symptom**: `onCreate` lacks `tags` and `is_flagged` columns but `LifeEvent.toMap()` writes them.
- **Resolution**: Documented as high-risk finding in `PROJECT_CONTEXT.md`. Future fix required to align `onCreate` with the latest migration version.

### ❌ [ERR-AI-KEY] Literal String Interpolation in Storage
- **Date**: 2026-03-13 (Observed during analysis)
- **Task Being Attempted**: Security Service Analysis
- **Error Message or Symptom**: `\${now.year}` used as literal text in keys for AI call counting.
- **Resolution**: Logged as a bug in `TROUBLESHOOTING.md`. Requires fixing interpolation to use real variable values.

### ❌ [ERR-BLD-01] Tree Shaking Icons Failure
- **Date**: 2026-02-28 (Historical Reference)
- **Task Being Attempted**: Release Build Generation
- **Error Message or Symptom**: `Error: Avoid non-constant invocations of IconData or try to build again with --no-tree-shake-icons.`
- **Lesson Learned**: Always use `--no-tree-shake-icons` for release builds of this project due to dynamic icon data in constants.
