<div align="center">
  <h1>🎓 QeEdu</h1>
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
