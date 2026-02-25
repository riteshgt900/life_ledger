# Life Ledger 🌌

**Life Ledger** is a premium, AI-powered **personal finance and life management** app built with Flutter. It uses Google Gemini AI to help you track money, health, habits, sleep, documents, travel, and much more — all stored privately on your device with a beautiful dark glassmorphic UI.

> 🔒 **100% local & private.** No cloud accounts. No data leaves your phone.

---

## 📸 Highlights

- 🤖 **AI-Powered** — Talk to your app in plain English
- 🎨 **Premium Dark UI** — Glassmorphism, animations, dynamic themes
- 🗄️ **Local SQLite Database** — Your data stays on your device
- 🌍 **All-in-One Life OS** — Finance, Health, Mind, Habits, Travel & more

---

## 💸 Finance & Money

### Smart Expense Tracking
- Add expenses by **typing naturally** — e.g. *"Lunch at McDonald's for ₹250"*
- The AI automatically picks the date, category, and amount
- Scan a **receipt photo** and let Gemini Vision extract every line item

### Budgets & Limits
- Set monthly spending caps per category (e.g. Groceries: ₹5000)
- Visual progress bars show how close you are to your limit

### Debt Manager
- Track who owes you and who you owe
- Mark debts as settled with one tap
- Split any expense with friends right from the app

### Recurring & Subscriptions
- Log monthly bills, EMIs, and subscriptions
- See upcoming payments in a 30-day forward calendar
- Subscription Manager shows your total monthly "burn rate"

### Savings Goals
- Create goals (e.g. "Buy a Laptop — ₹80,000")
- Track progress visually with a fill indicator

### Export Data
- Export all transactions to **CSV** or a formatted **PDF**
- Choose any date range and download instantly

---

## 📊 Analytics & Reports

- **Monthly Dashboard** — Income, Expenses, Net Savings at a glance
- **Spending Heatmap** — GitHub-style calendar; tap any day to see what you spent
- **Category Pie Charts** — See exactly where your money goes
- **6-Month Area Chart** — Track your financial trend over time
- **PDF Financial Reports** — One-tap export from the Analytics screen
- **FIRE Calculator** — Find out when you can retire based on your savings rate

---

## 🤖 AI Assistant

- **Natural Language Input** — Type or **speak** your entries
- **Voice Input** — Tap the mic and talk; speech is converted to text automatically
- **Receipt Photos** — Attach an image; AI extracts amounts and merchants
- **AI Coaching** — Get personalized tips based on your real spending data
- **Contextual Memory** — The AI remembers the conversation history
- **Custom Models** — Use `gemini-1.5-flash`, `gemini-1.5-pro`, or add your own
- **BYOK** — Bring your own Gemini API Key; usage tracked with a daily counter

---

## 🏋️ Health & Fitness

- **Body Metrics** — Log weight, body fat, and water intake daily
- **Fitness Logs** — Record workouts (type, duration, calories, intensity)
- **Nutrition Tracker** — Log meals with calorie and macro breakdown
- **Barcode Food Scanner** — Scan a barcode and pull nutrition info automatically from OpenFoodFacts

---

## 😴 Sleep, Mind & Well-being

- **Sleep Tracker** — Log bedtime, wake time, sleep quality, and notes
- **Mood Calendar** — Rate your mood (1–5) and tag emotions each day
- **Journal** — Write daily free-form notes or gratitude entries
- **Caffeine Tracker** — Log drinks and see your caffeine clearance over time
- **Energy Log** — Track energy levels throughout the day
- **Mindfulness Log** — Record meditation and breathing sessions

---

## ⏱️ Time, Productivity & Habits

- **Time Tracker** — Log focused work sessions by category
- **Habit Planner** — Create daily/weekly habits and check them off
- **Habit Streaks** — See how many days in a row you've kept each habit
- **Vision Board** — Pin your goals with images and target dates

---

## 📚 Learning & Career

- **Learning Log** — Track courses, books, and skills with time spent
- **Career Timeline** — Log milestones, promotions, interviews, and achievements
- **Home Task Manager** — Track maintenance and repair tasks with due dates
- **Vehicle Logs** — Log service records, fuel fill-ups, and insurance renewals

---

## ✈️ Travel

- **Trip Manager** — Create trips with a budget; all expenses auto-attach
- **Packing Lists** — Customizable checklists for each trip
- **Day-by-Day Planner** — Write your itinerary for each day of the trip
- **Forex Tracker** — Log exchange rates for multi-currency trips

---

## 🔒 Document Vault & Relationships

- **Document Vault** — Store passports, insurance, property docs with expiry alerts
- **Gift Log** — Remember what you gave and received, and how much it cost
- **Social Ledger** — Track favors and informal loans with friends and family

---

## 🛒 Shopping Intelligence

- **Wishlist** — Save items you want with a target price
- **Return Tracker** — Never miss a return deadline again
- **Price Alerts** — Track when prices drop (planned)

---

## 📈 AI Reporting (Phase 17)

- **FIRE Dashboard** — Financial Independence progress tracker
- **Year in Review** — Annual summary across all life domains
- **Cross-Domain Charts** — See how your spending correlates with mood or health
- **AI Life Coach** — Holistic, personalized suggestions based on all your data

---

## 🎨 Design & Customization

- **Dynamic Theming** — Choose from Midnight Blue, Cyberpunk, Forest, Sunrise, Ocean, Royal — or build your own custom palette
- **Custom Color Picker** — Mix your own background, card, and accent colors
- **Glassmorphism UI** — Frosted-glass cards with smooth blur and gradients
- **Animated Splash Screen** — A premium logo animation on launch
- **App Streak Counter** — Daily login streak shown on the home screen 🔥
- **Custom Categories** — Create your own spending categories with icon and color

---

## 🔐 Privacy & Security

- **Biometric Lock** — Protect the app with fingerprint or face recognition
- **Full Local Storage** — No accounts, no cloud sync, all data stays on device
- **Encrypted Key Storage** — Your API key is stored with `flutter_secure_storage`
- **JSON Backup & Restore** — Export your entire database to a JSON file and restore it anytime

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| Local Database | `sqflite` (SQLite, v14) |
| State Management | `provider` |
| AI Engine | `google_generative_ai` (Gemini) |
| Charts | `fl_chart` |
| Animations | `flutter_animate` |
| Barcode Scanner | `mobile_scanner` |
| OCR (Receipts) | `google_mlkit_text_recognition` |
| Security | `flutter_secure_storage` |
| Notifications | `flutter_local_notifications` |
| PDF Export | `pdf` + `printing` |

---

## 🚀 Getting Started

### 1. Clone the repo
```bash
git clone https://github.com/yourusername/life_ledger.git
cd life_ledger
```

### 2. Get dependencies
```bash
flutter pub get
```

### 3. Run the app
```bash
flutter run
```

### 4. Set up AI
- Go to **Settings → AI Configuration**
- Enter your [Google Gemini API Key](https://aistudio.google.com/app/apikey) (free tier available)
- Pick a model and set your daily request limit
- Start talking to your Life Ledger!

---

## 📦 Build for Production

**Android APK:**
```bash
flutter build apk --release --no-tree-shake-icons
```

**Android App Bundle (Play Store):**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

---

## 🗺️ Roadmap

All 18 Life OS phases have been implemented:

| # | Phase | Status |
|---|---|---|
| 1–9 | Finance, AI, Branding, Themes, Export, Scan, Categories | ✅ |
| 10A | Recurring & Split Expenses | ✅ |
| 10B | Performance & Rendering | ✅ |
| 10C | Wealth, Investments & Net Worth | ✅ |
| 11 | Health & Fitness Core | ✅ |
| 12 | Sleep, Mind & Emotional Well-being | ✅ |
| 13 | Time, Productivity & Habits | ✅ |
| 14A | Learning, Career & Home | ✅ |
| 14B | Travel Ledger Expansion | ✅ |
| 15 | Document Vault & Relationships | ✅ |
| 16 | Shopping Intelligence | ✅ |
| 17 | AI Reporting & Dashboards | ✅ |
| 18 | Ecosystem & Polish | ✅ |

---

## 🤝 Contributing

Contributions, bug reports, and feature requests are welcome!
Check the [issues page](https://github.com/yourusername/life_ledger/issues) to get started.

## 📝 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
