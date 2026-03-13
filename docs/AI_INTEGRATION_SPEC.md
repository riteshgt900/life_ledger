# AI Integration Specification

This document details the configuration and logic of the Gemini AI integration in Life Ledger.

## 1. Model Configuration
- **Provider**: Google Generative AI (Gemini).
- **Default Model**: `gemini-1.5-flash` (Optimized for speed/latency).
- **Alternative**: `gemini-1.5-pro` (Available via Settings for complex reasoning).
- **Initialization**: Requires an API Key stored in `flutter_secure_storage`.

## 2. Rate Limiting Logic
To prevent API lockout and manage free-tier quotas:
- **Requests per Minute**: Locked at **15**.
- **Window**: Sliding 60-second window tracked in `AIService._requestTimestamps`.
- **Error**: Throws `RateLimitException` when exceeded.

## 3. Core Intelligence Engines

### 3.1 Natural Language Parser (`parseEntryWithContext`)
- **Input**: User text + Current Date Context + List of Categories.
- **System Instructions**:
    - Act as a professional financial manager.
    - Extract `type`, `amount`, `title`, and match `category`.
    - Handle "squished" text (e.g., "Jan21 Grocery 500").
- **Output**: Structured JSON with an "events" array and an human-friendly "insight" string.

### 3.2 Vision OCR Engine (`parseReceipt`)
- **Input**: Receipt Image (bytes) + User Prompt.
- **Logic**:
    - Multi-part prompt (Text + Image).
    - Extracts line items, merchant name, and date from the image.
    - Fallback: Uses `google_mlkit_text_recognition` if AI fails or key is missing.

### 3.3 Insights Engine (`generateMonthlyAnalysis`)
- **Input**: Monthly sum of Income vs Expense + Category breakdown.
- **Behavior**: Provides 3 actionable insights: Health (Good/Caution), Key Observation, and a Tip.

## 4. Conversational Memory
- **Limit**: Keeps the last **5 turns** of chat in an in-memory list (`_sessionHistory`).
- **Persistence**: Memory is **not** persisted across app restarts (Privacy focused).

## 5. Security & Privacy
- **API Key**: Never stored in the database or logs. Only in Secure Storage.
- **Data Transmission**: Only the specific user prompt and necessary context (e.g., current category names) are sent to Google. PII is minimized.
