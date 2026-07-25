<div align="center">
  <h1>🎓 QE Edu</h1>
  <p><strong>An offline-first, highly opinionated spaced-repetition application for rigorous engineering certification prep.</strong></p>

  [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
  [![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-%230175C2.svg?style=flat&logo=dart&logoColor=white)](https://dart.dev/)
  [![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](http://makeapullrequest.com)
</div>

---

**QeEdu (QualityEdify Education)** is a cross-platform mobile and desktop application designed specifically to help engineers and inspectors retain massive bodies of complex factual and procedural knowledge—such as API, CSWIP, NDT physics, civil engineering codes, and AMPP/NACE parameters.

Built on a powerful custom Spaced Repetition System (**QE-SR**), the app guarantees you learn the material, combat the forgetting curve, and walk into exam day with absolute confidence.

---

## ✨ Key Features

### 🧠 Advanced Spaced Repetition (QE-SR v1)
QeEdu doesn't just show you flashcards. It uses a specialized derivative of the SM-2 algorithm customized for high-stakes certification. The algorithm tracks your exact masteries and weaknesses, ensuring you study *only* what you are about to forget.

### 📚 AI-Powered Library & QE-CSV/2 Open Format
We don't lock you into a proprietary ecosystem. 
- **Open Standard:** All study packs use the open, easily editable `QE-CSV/2` schema. You can build packs in Excel or Google Sheets.
- **Generate with AI:** Our built-in AI prompt generator allows you to paste your textbook chapters into ChatGPT or Claude and instantly receive a perfectly formatted spaced-repetition pack.
- **Chapter Deep-Dives:** Drill down into specific topics, read AI-generated chapter summaries, and launch targeted practice sessions strictly for your weak spots in a given chapter.

### 🎮 Gamification & Analytics
Motivation is half the battle when studying for months.
- **Streaks & Freezes:** Maintain your daily study streak. Earn "streak freezes" to protect your progress on rest days.
- **Leveling System:** Earn XP for learning new cards and mastering reviews.
- **Rich Analytics:** Visualize your retention rates, forecast future review loads, and view your study activity on a GitHub-style heatmap.
- **Achievements:** Unlock up to 17 unique badges as you reach significant learning milestones.

### 🌍 Truly Offline & Localized
- **Privacy First:** No accounts, no telemetry, no cloud lock-in. Your data is stored purely locally via SQLite, making it perfect for studying on remote engineering sites without internet.
- **Localization:** Full L10n support, including comprehensive RTL (Right-to-Left) rendering and Arabic translation.

---

## ⚔️ Why QeEdu over Anki?

Anki is a brilliant general-purpose flashcard tool. QeEdu is a purpose-built **engineering certification weapon**. Here is exactly why it matters:

| Feature | 🃏 Anki | 🎓 QeEdu |
|---------|---------|---------|
| **Target audience** | General learners, students, language learners | Professional engineers & inspectors (API, CSWIP, NDT, AMPP/NACE, Civil, E&I) |
| **Pack format** | Proprietary `.apkg` (binary, requires Anki to edit) | Open `QE-CSV/2` — editable in Excel / Google Sheets by anyone |
| **AI pack generation** | Manual card creation only | Built-in AI prompt generator — paste your textbook into ChatGPT/Claude and get a ready-to-import pack in seconds |
| **Algorithm** | SM-2 (1987, general-purpose) | **QE-SR v1** — SM-2 derivative tuned for high-stakes certification: harder graduation thresholds, penalizes "Again" more aggressively, prioritises safety-critical recall |
| **Spaced repetition scheduling** | Correct / Incorrect (4 buttons) | 5-grade self-assessment calibrated to engineering precision (1 = Blackout → 5 = Perfect instant recall) |
| **Weak-topic drills** | Manual deck filtering | Automatic: AI-identified weakest topics surfaced automatically, dedicated drill mode launched in one tap |
| **Chapter / topic structure** | Flat decks or manual subdeck hierarchy | First-class topic hierarchy per pack: drill by chapter, topic, or across packs simultaneously |
| **Analytics** | Basic stats only | Retention heatmap (GitHub-style), velocity graph, forecast calendar, per-topic accuracy, streak history, XP timeline |
| **Gamification** | None (community add-ons) | Built-in: XP system, level progression, 17 achievement badges, streak + streak freezes |
| **Offline / privacy** | Anki Desktop: offline ✅ · AnkiWeb: cloud sync required | **100% offline, zero accounts, zero telemetry** — works in remote yards with no signal. SQLite on-device only |
| **Cloud dependency** | AnkiWeb sync requires account; mobile app requires sync | **No cloud, ever** — your data lives only on your device |
| **Notifications** | None built-in | Smart local notifications: daily reminders, streak-at-risk alerts (21:30), weekly summary — no push servers |
| **UI / UX complexity** | Feature-dense, steep learning curve | Opinionated, single-path UX — Daily Session in one tap from Home |
| **Mobile experience** | AnkiDroid (community port, inconsistent UX) | Native Flutter — identical UX on Android and iOS |
| **Desktop** | Native apps per platform | Single Flutter codebase — Android, iOS, Windows in one release |
| **Localisation** | Community translations (variable quality) | Built-in: English, Russian, Spanish, German, Arabic (RTL) |
| **Backup / restore** | Manual `.apkg` export | One-tap `.qebackup` export + atomic restore |
| **Search** | Basic deck search | Full-text FTS5 search with ranked results and keyword highlights (M22) |
| **Customisable study mode** | Custom deck ordering available | Daily Goal, learning-step gentleness, filter by topic/pack/new/due — all configurable |
| **Open source** | ✅ (GPL) | ✅ (MIT) |
| **License** | GPL | MIT — more permissive for organisational deployment |
| **Price** | Free (desktop) / $24.99 one-time (iOS) | Free — always |

### 🔑 The decisive advantages for engineers

> **1. Domain-tuned algorithm.** QE-SR applies tighter failure penalties and longer initial intervals than vanilla SM-2, because forgetting an API 570 corrosion allowance calculation in an exam is categorically worse than forgetting a French vocabulary word.

> **2. AI-native pack creation.** Engineers do not have time to manually type 500 flashcards from a 300-page codebook. QeEdu's AI prompt workflow lets you generate a complete, chapter-structured, review-ready pack from a PDF paste in under 2 minutes — for any code, any discipline, any exam.

> **3. Zero friction daily habit.** Anki requires navigating decks, choosing what to study, and managing sync. QeEdu reduces the daily study act to a single tap — the algorithm decides what you need, the app starts the session, and you study. That matters enormously on a 12-hour offshore shift.

> **4. Complete offline privacy.** Many engineering sites have strict IT policies or simply have no connectivity. QeEdu requires no internet, no account, no sync server — ever. Your revision materials, exam strategies, and performance data belong only to you.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (latest stable)
- Dart SDK

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/glusifer/QeEdu.git
   cd QeEdu
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (Drift, Riverpod, Localizations)**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 🏗️ Architecture & Tech Stack

QeEdu is built with maintainability and performance in mind, enforcing strict separation of concerns across a Domain-Driven Clean Architecture.

- **Framework:** Flutter (Android, iOS, Windows, Web)
- **State Management:** [Riverpod](https://riverpod.dev/) for robust, testable dependency injection and reactive state.
- **Database:** [Drift (SQLite)](https://drift.simonbinder.eu/) providing a typesafe, high-performance local database.
- **Routing:** [GoRouter](https://pub.dev/packages/go_router) for deep-linking and declarative navigation.
- **Design System:** A fully bespoke, modular UI toolkit utilizing Material 3 design tokens.

---

## 📖 Documentation

- **[Spaced Repetition Algorithm (QE-SR)](docs/algorithm.md)**: Deep dive into the math behind the scheduling.
- **[QE-CSV/2 Specification](docs/pack_format.md)**: How to structure your custom study packs.
- **[AI Pack Generation Prompt](docs/ai_pack_prompt.md)**: The exact prompt to give LLMs to automatically generate high-quality packs from your PDFs.
- **[Development Plan & Trackers](docs/qeEdu_initial_plan.md)**: Our extensive architectural blueprint and milestone tracker.

---

## 🤝 Contributing

We welcome contributions from the community! Whether it's fixing bugs, adding new features, or improving translations, your help is appreciated.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'feat: add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

Please ensure you run `flutter analyze` and `flutter test` before submitting your PR!

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

<div align="center">
  <i>Built for the rigors of engineering.</i>
</div>
