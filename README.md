# 🌸 MindBloom

A calm, modern, student-friendly mental wellness companion built with **Flutter** and **Dart**.

> MindBloom supports everyday self-care, reflection, and gentle planning. It is **not** therapy, medical diagnosis, or an emergency service.

---

## ✨ Features

### 🏠 Daily Hub (Home)
- Time-aware greeting with a gentle daily focus
- **One-tap quick mood check-in** directly from Home
- Live **Today's tasks** list synced across tabs
- **One self-care suggestion** adapted to today's mood and time of day
- One-tap shortcuts to **Guided Breathing** and **Journal**

### 💗 Mood Tracking
- 5 mood states with friendly emojis (`😢` `😔` `😌` `🙂` `🌸`)
- Optional context tags (`📚 Exam stress`, `😴 Sleep`, `🫶 Friends`, `🏡 Family`, `✏️ Classes`, `🍵 Rest`, `🚶 Movement`)
- Private notes with full **edit** and **delete** history
- Accurate date-aligned **Weekly (7-day)** and **Monthly (30-day)** trend views
- Observational, **non-diagnostic** reflection summaries

### ✅ Gentle Task & Focus Planner
- Task priorities (`🌱 Gentle`, `✨ Focus`, `📌 Important`)
- Optional **due dates** synced directly with the **Calendar**
- Optional **gentle reminders** (no guilt-based alerts or streak penalties)
- Filter views: `All`, `Active`, `Today`, `Done`
- Built-in **Focus / Short Break timer** (25 / 5 min)
- Dynamic **"Break down a task"** tool to turn heavy tasks into a 2-minute first step

### 🌬️ Guided Breathing
- Three calming rhythms: **Box 4-4-4-4**, **4-7-8 Rest**, and **Gentle 4-6**
- Smooth expanding/contracting pacing circle that respects **reduced motion** settings
- Screen-reader live announcements for each breathing phase and cycle counter

### 📔 Private Journaling
- Optional student-friendly daily prompts (cycle or hide for free-writing)
- Local private reflection history with **search** and **delete**

### 💬 Bloom Companion & Support Resources
- Supportive, rule-based reflection chat with crisis keyword detection linking straight to **Get help now**
- Curated external support resources with graceful link error handling
- Always-available **Get help now** button on **every** screen (including login, pushed routes, and the PIN lock screen)

### 🔐 Privacy, Security & Data Controls
- **Explicit Guest Mode** (entries stay on your device) alongside **Firebase email/password auth**
- **Optional App Lock (4–6 digit PIN)** stored with a stretched, salted SHA-256 hash
- **Export my data (JSON)** preview & clipboard copy (PIN secrets are automatically excluded)
- **Delete all local data** and **Delete account** controls with confirmation dialogs
- Local persistence across restarts via `shared_preferences`

### 🎨 Design, Accessibility & Responsiveness
- **MindBloom Pink** brand identity plus 4 additional calm colour palettes
- Full **Light / Dark / System** mode support
- **Poppins** typography via `google_fonts`
- WCAG AA contrast ratios in light and dark mode
- Comfortable touch targets (48dp+), `Semantics` labels, and decorative emoji exclusion for screen readers
- Responsive layouts for small phones, large phones, tablets, and landscape (with `NavigationBar` on mobile and `NavigationRail` + 2-column Home hub on wide screens)

---

## 🛠️ Tech Stack

| Layer | Choice |
| :--- | :--- |
| Framework | Flutter (`3.35.2` in CI) & Dart (`>=3.0.0 <4.0.0`) |
| State Management | `provider` + `ChangeNotifier` (`WellnessStore`) |
| Local Persistence | `shared_preferences` |
| Auth | `firebase_core` & `firebase_auth` (with explicit local guest mode) |
| Typography | Poppins (`google_fonts`) |
| Calendar | `table_calendar` |
| External Links | `url_launcher` |
| CI / CD | GitHub Actions (`analyze`, `test`, APK & Web builds) + Vercel |

---

## 📁 Project Structure

```text
lib/
├── auth/                  # AuthController, AuthRepository, AuthUser, AuthWrapper
├── companion/             # Rule-based supportive companion engine
├── data/                  # WellnessStorage (SharedPreferences & in-memory)
├── features/mood/         # MoodAnalytics (7-day & 30-day trends, tag summary)
├── models/                # Domain models with JSON serialization
├── screens/               # Home, Mood, Tasks, Breathing, Journal, Calendar, Companion, Resources, Profile, Info, Login
├── security/              # AppLockService (salted SHA-256 PIN hashing)
├── state/                 # WellnessStore (single source of truth)
├── theme/                 # Palette, tokens, light/dark themes, mood visuals
├── widgets/               # MindBloomAppBar, HelpNowButton/Sheet, AppLockGate, ResponsivePage, SectionHeader
└── main.dart              # App entry point & routing
test/
├── companion_response_engine_test.dart
├── phase1_design_system_test.dart
├── phase2_persistence_home_test.dart
├── phase3_mood_tracking_test.dart
├── phase4_tasks_v2_test.dart
├── phase5_breathing_journal_test.dart
├── phase6_security_privacy_test.dart
├── phase7_ui_polish_test.dart
└── widget_test.dart
```

---

## 🚀 Getting Started

```bash
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run unit and widget tests
flutter test

# Run the app
flutter run
```

---

## 📦 Builds & Deployment

- **GitHub Actions** ([flutter_build.yml](.github/workflows/flutter_build.yml)): Runs `flutter analyze`, `flutter test`, builds the **Android APK** (`MindBloom-APK`) and **Web** bundle (`MindBloom-Web`) on pushes to `main` and `version`.
- **Vercel** ([vercel.json](vercel.json)): Builds Flutter Web into `build/web` with SPA routing configured. Set **Framework Preset** to `Other` and **Output Directory** to `build/web`.

---

## ⚠️ Important Notice

The **Get help now** sheet currently ships with **placeholder crisis contact details**. Before publishing to real students, replace those placeholders with verified campus, regional, and emergency support numbers and keep their verification date updated.

---

## 📷 Screenshots

_Add updated screenshots of Home (light & dark), Mood trends, Tasks, Breathing, and Journal here._
