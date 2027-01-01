<div align="center">
  <img src="assets/images/logo.png" alt="QeEdu logo" width="96">
  <h1>QeEdu</h1>
  <p><strong>Remember what you study. An offline spaced-repetition app for Android.</strong></p>

  [![Latest release](https://img.shields.io/github/v/release/glusifer/QeEdu?label=download)](https://github.com/glusifer/QeEdu/releases/latest)
  [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
  ![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)
</div>

QeEdu asks you multiple-choice questions and brings each one back just before
you would forget it. It was made for engineering certification exams (welding,
NDT, API, coating inspection), and it works for anything you can write as
questions, such as vocabulary. No account, no ads, no internet connection.

<p align="center">
  <img src="docs/screenshots/home.png" alt="Home: daily goal, due and new questions" width="23%">
  <img src="docs/screenshots/answer.png" alt="An answered question with its explanation" width="23%">
  <img src="docs/screenshots/stats.png" alt="Statistics: accuracy, streak and activity" width="23%">
  <img src="docs/screenshots/home-dark.png" alt="Home in dark mode" width="23%">
</p>

## Install

1. Download an APK from the
   [latest release](https://github.com/glusifer/QeEdu/releases/latest) on your
   phone. Android 7.0 or later is needed.
2. Open it and allow the installation from your browser when Android asks.

| File | For |
| :--- | :--- |
| `QeEdu-<version>.apk` | Every phone. Take this one if you aren't sure. |
| `QeEdu-<version>-arm64-v8a.apk` | Phones from about 2017 on. Smaller. |
| `QeEdu-<version>-armeabi-v7a.apk` | Older 32-bit phones. Smaller. |
| `QeEdu-<version>.aab` | App bundle for app stores. It can't be installed directly. |

To update, install the newer APK over the old one: your progress stays.
Uninstalling deletes it, so save a backup first (Settings, Create Backup).

## Add something to study

The app comes with a short sample pack. For your own subject you can:

- **Import a pack**: a CSV file you can write in Excel or Google Sheets, or a
  zip with pictures and videos. See the [pack format](docs/pack_format.md) and
  the [template](docs/pack_template.csv).
- **Let an AI draft it**: give the [ready-made prompt](docs/ai_pack_prompt.md)
  and your study material to ChatGPT, Claude or Gemini, check the result and
  import it. The app itself never goes online.
- **Turn a PDF into a pack** on your PC with Codex, Claude Code or Antigravity.
  Every question is checked against the PDF: see [pack maker](pack_maker/README.md).
- **Type words by hand** in any pack.

## Features

- **Spaced repetition.** Answers are graded for you, and every question gets
  its own schedule. The rules are written down in
  [docs/algorithm.md](docs/algorithm.md).
- **Daily sessions** of due and new questions. Wrong answers come back in the
  same session. Packs can be paused.
- **Extra practice** for one chapter, your weakest questions, starred questions
  or your own collections. It doesn't disturb the schedule.
- **Pictures, animations and videos** in questions, and a voice that reads
  questions and English words aloud.
- **Search** in all questions and explanations, notes, and editing of any
  question.
- **Statistics**: activity heatmap, forecast, retention and accuracy by topic.
- **Streaks, XP and 19 achievements**, and reminders if you want them.
- **Backups** in one file, by hand or automatic, and safety copies before
  anything is replaced.
- **English, Russian, Spanish, German and Arabic**, light and dark.

## Privacy

Everything stays on your phone. QeEdu has no account, no tracking and no
server. Android's own system backup includes your progress if you have it
switched on.

## Build it yourself

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50.0 and the
Android SDK.

```bash
git clone https://github.com/glusifer/QeEdu.git
cd QeEdu
flutter pub get
flutter run
```

`dart run tool/check.dart` runs the format check, the analyzer and all tests.

| Folder | Contents |
| :--- | :--- |
| `lib/core` | Database, theme, navigation, shared widgets |
| `lib/features` | One folder per feature: `data`, `domain`, `presentation` |
| `lib/l10n` | Translations |
| `test`, `patrol_test` | Unit and widget tests, tests on a phone |
| `drift_schemas` | Snapshots of every database version, for upgrade tests |
| `docs` | Algorithm, pack format, performance |

Built with [Riverpod](https://riverpod.dev/),
[Drift](https://drift.simonbinder.eu/) (SQLite with full-text search) and
[go_router](https://pub.dev/packages/go_router).

## Contribute

Bug reports and ideas go to [Issues](https://github.com/glusifer/QeEdu/issues).
[CONTRIBUTING.md](CONTRIBUTING.md) says how to send a change, and the
[changelog](CHANGELOG.md) lists what is new.

## License

[MIT](LICENSE). The fonts Inter and JetBrains Mono are under the
[SIL Open Font License](assets/fonts/OFL_Inter.txt).
