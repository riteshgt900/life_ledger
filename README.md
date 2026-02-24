# Life Ledger 🌌

**Life Ledger** is a premium, AI-powered personal finance and lifestyle management application built with Flutter. It leverages the cutting-edge intelligence of Google's Gemini models to fundamentally change how you track expenses, manage debts, and analyze your financial behavior—all wrapped in a stunning, modern dark-mode aesthetic with glassmorphic UI elements.

---

## 🚀 Key Features

### 🧠 Intelligent AI Assistant
- **Natural Language Parsing**: Just type "Lunch at Subway for $12" and the AI will automatically categorize, date, and input the expense correctly.
- **Receipt Scanning**: Upload a photo of a receipt, and Gemini Vision precisely extracts the line items, totals, and merchants for you.
- **Contextual Insights**: The AI Assistant analyzes your current budget, category spending, and recent history to provide personalized financial advice and tips.
- **Conversational Memory**: Chat with the assistant fluidly—it remembers the context of what you just tracked or asked.
- **Bring Your Own Key (BYOK)**: Connect your own Gemini API Key securely with customizable request limits and model selection (e.g., `gemini-1.5-flash` or `gemini-1.5-pro`).

### 📊 Interactive Analytics & Heatmaps
- **Beautiful Dashboards**: Instantly see your monthly overview—Total Income, Total Expenses, and Net Savings.
- **Spending Heatmap**: A year-long GitHub-style calendar heatmap showing daily transaction density. Tap any day to see a bottom-sheet breakdown of your specific purchases.
- **Category Breakdowns**: Interactive pie charts detailing where your money went, down to the exact percentage.
- **6-Month Comparisons**: Track your financial trajectory over half a year using sleek area charts.

### 🤝 Smart Debt Manager
- **Track "Who Owes Who"**: Keep a ledger of friends, family, or colleagues.
- **Settle Up Seamlessly**: Mark debts as paid with a single click and automatic ledger balancing.
- **Total Privacy**: Add or permanently soft-delete people and their associated data cleanly from your database.

### 🧳 Trip & Budget Modes
- **Trip Tracking**: Going on a vacation? Isolate expenses under a specific Trip Name, allocate a target budget, and track total spend independently of your everyday categories.
- **Category Limits**: Set monthly caps for specific categories (e.g., "Groceries: $300") and watch the visual progress bars fill up.

### 🔒 Privacy-First Architecture
- **Local SQLite DB**: All your financial transactions, trips, debts, and budgets are stored securely on your local device. No centralized tracking servers.
- **Secure Key Storage**: Your Gemini API Key is encrypted and stored safely via `flutter_secure_storage`.

---

## 🎨 UI/UX Highlights
Built natively for high performance, Life Ledger features:
- **Glassmorphism**: Translucent floating cards and UI overlays for a deep, premium feel.
- **Dynamic Theming**: Elegant gradients, subtle pulsing animations, and floating snackbars that enhance, rather than disrupt, user flow.
- **Fluid Navigation**: Bottom navigation bars combined with modal bottom sheets for uninterrupted data entry.

---

## 🛠️ Tech Stack & Setup

- **Framework**: Flutter (Dart)
- **Local Database**: `sqflite` (SQLite)
- **State Management**: `provider`
- **Charts & Graphs**: `fl_chart`
- **AI Engine**: `google_generative_ai` (Gemini REST APIs)
- **Security**: `flutter_secure_storage`

### Getting Started

1. **Clone the repo**
   ```bash
   git clone https://github.com/yourusername/life_ledger.git
   cd life_ledger
   ```

2. **Fetch Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the App**
   ```bash
   flutter run
   ```

4. **Configure AI**
   - Go to **Settings > AI Configuration**.
   - Input your [Google Gemini API Key](https://aistudio.google.com/app/apikey).
   - *Optional:* Adjust your Daily Request Limit and Model Engine.
   - Start chatting!

---

## 📦 Building for Production

**Android (APK):**
```bash
flutter build apk --release
```

**Android (AppBundle):**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

---

## 🤝 Contributing
Contributions, issues, and feature requests are welcome!
Feel free to check the [issues page](https://github.com/yourusername/life_ledger/issues) if you want to contribute.

## 📝 License
This project is licensed under the MIT License - see the LICENSE file for details.
