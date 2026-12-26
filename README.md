<div align="center">

# 🌸 MindBloom

### Student-friendly mental wellness companion

Check in with your mood, plan gently, breathe and reflect<br>in a calm space built for everyday self-care

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase_Auth-DD2C00?style=for-the-badge&logo=firebase&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)

<img src="https://open-sdg.org/sdg-translations/assets/img/goals/en/3.png" width="60" alt="SDG 3: Good Health and Well-being">

<br>

[Features](#-features) · [Quick Start](#-getting-started) · [Testing](#-testing) · [Structure](#-project-structure) · [Privacy](#-privacy--security)

</div>

> [!NOTE]
> MindBloom supports everyday self-care, reflection and gentle planning. It is **not** therapy, medical diagnosis or an emergency service.

---

## ✨ Features

| | Feature | Highlights |
|:-:|---|---|
| 🏠 | **Daily hub** | Time-aware greeting, one-tap mood check-in, today's tasks, one adapted self-care suggestion, shortcuts to breathing and journal |
| 💗 | **Mood tracking** | 5 mood states, context tags, editable private notes, 7-day and 30-day trends, non-diagnostic summaries |
| ✅ | **Task & focus planner** | Priorities, due dates synced with the calendar, gentle reminders, filters, 25 / 5 min timer, task breakdown tool |
| 🌬️ | **Guided breathing** | Box 4-4-4-4, 4-7-8 Rest and Gentle 4-6 with an animated pacing circle |
| 📔 | **Private journal** | Optional daily prompts, search and delete |
| 💬 | **Bloom companion** | Rule-based reflection chat with crisis keyword detection and curated support resources |
| 🆘 | **Get help now** | Available on every screen, including login and the PIN lock screen |
| 🎨 | **Design** | 5 colour palettes, Light / Dark / System modes, Poppins, layouts for phones, tablets and landscape |
| ♿ | **Accessibility** | WCAG AA contrast, 48dp+ touch targets, screen-reader labels and announcements, reduced motion |

## 🧰 Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (3.35.2 in CI) + Dart (`>=3.0.0 <4.0.0`) |
| State management | `provider` + `ChangeNotifier` (`WellnessStore`) |
| Local persistence | `shared_preferences` |
| Authentication | `firebase_core` + `firebase_auth`, with local guest mode |
| Typography | Poppins (`google_fonts`) |
| Calendar | `table_calendar` |
| External links | `url_launcher` |
| CI / CD | GitHub Actions + Vercel |

---

## 🚀 Getting Started

**Prerequisites:** Flutter SDK (CI uses 3.35.2).

```bash
flutter pub get      # install dependencies
flutter run          # run the app
```

---

## 🧪 Testing

```bash
flutter analyze      # static analysis
flutter test         # unit and widget tests
```

<details>
<summary><b>Test coverage by file</b></summary>

| File | Area |
|---|---|
| `companion_response_engine_test.dart` | Companion responses |
| `phase1_design_system_test.dart` | Design system |
| `phase2_persistence_home_test.dart` | Persistence and Home |
| `phase3_mood_tracking_test.dart` | Mood tracking |
| `phase4_tasks_v2_test.dart` | Tasks |
| `phase5_breathing_journal_test.dart` | Breathing and journal |
| `phase6_security_privacy_test.dart` | Security and privacy |
| `phase7_ui_polish_test.dart` | UI polish |
| `widget_test.dart` | Widgets |

</details>

---

## 📦 Builds & Deployment

- **GitHub Actions** ([flutter_build.yml](.github/workflows/flutter_build.yml)): analyzes, tests and builds the Android APK (`MindBloom-APK`) and web bundle (`MindBloom-Web`) on pushes to `main` and `version`.
- **Vercel** ([vercel.json](vercel.json)): builds Flutter Web into `build/web` with SPA routing. Set **Framework Preset** to `Other` and **Output Directory** to `build/web`.

---

## 🗂 Project Structure

<details>
<summary><b>Click to expand</b></summary>

```text
lib/
├── auth/            # AuthController, AuthRepository, AuthUser, AuthWrapper
├── companion/       # Rule-based companion engine
├── data/            # WellnessStorage (SharedPreferences & in-memory)
├── features/mood/   # MoodAnalytics (trends and tag summary)
├── models/          # Domain models with JSON serialization
├── screens/         # App screens
├── security/        # AppLockService (PIN hashing)
├── state/           # WellnessStore (single source of truth)
├── theme/           # Palette, tokens, themes, mood visuals
├── widgets/         # App bar, help button, lock gate, shared layout
└── main.dart        # Entry point & routing
test/                # Unit and widget tests
```

</details>

---

## 🔒 Privacy & Security

> [!IMPORTANT]
> In **guest mode**, entries stay on your device. Email and password sign-in is handled by Firebase.

- Optional 4–6 digit app lock, stored as a stretched, salted SHA-256 hash
- Export your data as JSON (PIN secrets excluded)
- Delete all local data or your account, with confirmation

> [!WARNING]
> **Get help now** currently shows **placeholder crisis contacts**. Replace them with verified campus, regional and emergency numbers before real students use the app.

---

## 📄 License

© 2026 MindBloom. All rights reserved.
