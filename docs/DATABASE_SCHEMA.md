# Database Schema Reference

This document provides a field-level reference for the Life Ledger SQLite database (Version 18).

---

## 1. Core Engine Tables

### `life_events`
The master table for all entries in the timeline.
- `id` (TEXT PRIMARY KEY): UUID.
- `event_type` (TEXT): `income`, `expense`, `habit`, `task`, etc.
- `category` (TEXT): Full path (e.g., "Food > Restaurant").
- `title` (TEXT): Display title.
- `description` (TEXT): Extended notes.
- `event_datetime` (INTEGER): Epoch timestamp.
- `tags` (TEXT): Comma-separated tags.
- `is_flagged` (INTEGER): 0 or 1.
- `receipt_image_path` (TEXT): Local path to OCR image.

### `financial_details`
Joined 1:1 with `life_events` for money-related entries.
- `id` (TEXT PRIMARY KEY): UUID.
- `event_id` (TEXT): FK to `life_events.id`.
- `amount` (REAL): Transaction value.
- `currency` (TEXT): Baseline INR.
- `transaction_type` (TEXT): `debit` or `credit`.
- `payment_platform` (TEXT): `Cash`, `UPI`, `Card`, etc.

---

## 2. Planning & Goals

### `budgets`
- `category` (TEXT): Unique category name.
- `amount` (REAL): Limit.
- `period` (TEXT): `monthly`, `weekly`.

### `savings_goals`
- `target_amount` (REAL).
- `current_amount` (REAL).
- `target_date` (INTEGER).

---

## 3. Life OS Hubs

### `trips`
- `status` (TEXT): `planned`, `active`, `completed`.
- `budget` (REAL).
- `total_spent` (REAL): Cached aggregate.

### `habits` & `habit_completions`
- `frequency` (TEXT): `daily`, `weekly`.
- `habit_id` (TEXT): FK to `habits.id`.

### `health_metrics`
- `weight` (REAL), `body_fat` (REAL), `water_intake` (INTEGER).

---

## 4. Administrative Tables

### `app_metadata`
- `key` (TEXT PRIMARY KEY): e.g., `db_schema_version`.
- `value` (TEXT).

### `custom_categories`
- `icon_code` (INTEGER).
- `color_hex` (TEXT).
- `parent_path` (TEXT): For hierarchical support.

---

## 5. Relationship Map
```mermaid
erDiagram
    life_events ||--|| financial_details : "has money info"
    life_events ||--o{ event_links : "is source"
    trips ||--o{ life_events : "contains"
    habits ||--o{ habit_completions : "tracked by"
    persons ||--o{ split_transactions : "owes/is owed"
    life_events ||--o{ split_transactions : "split into"
```
