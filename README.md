<div align="center">
  <h1>🎓 QE Edu</h1>
  <p><strong>An offline spaced-repetition app for engineering certification prep, for Android.</strong></p>

  [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
  [![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-%230175C2.svg?style=flat&logo=dart&logoColor=white)](https://dart.dev/)
</div>

---

**QeEdu (QualityEdify Education)** is an Android app that helps engineers and
inspectors retain large bodies of factual and procedural knowledge, such as
API, CSWIP, NDT, civil engineering codes and AMPP/NACE material, with
multiple-choice questions scheduled by a spaced-repetition algorithm (QE-SR).

## What it does

### Spaced repetition (QE-SR v1)
- Each answer is graded automatically from the options you pick: right or
  wrong. There is no self-assessment step.
- QE-SR is an SM-2 derivative with learning steps, a stricter graduation
  rule and lapse handling. The normative description is
  [docs/algorithm.md](docs/algorithm.md).
- The daily session mixes due reviews and new questions up to your daily
  goal. Wrong answers come back later in the same session.
- New questions come from your packs in turn, and a pack can be paused to
  leave it out of daily study.

### Library and the QE-CSV format
- Study packs are plain CSV files in the open `QE-CSV` format, editable in
  Excel or Google Sheets ([docs/pack_format.md](docs/pack_format.md)).
- The app includes a ready-made prompt you can give ChatGPT or Claude,
  together with your source material, to draft a pack
  ([docs/ai_pack_prompt.md](docs/ai_pack_prompt.md)). The app itself makes no
  network calls; you review and import the CSV yourself.
- Questions can show pictures, animated pictures and videos: a zip brings them
  together with the CSV, or you add your own to a question in the app.
- Packs are organised by chapter (topic). You can practise one chapter, your
  weakest questions, starred questions or your own collections.
- Full-text search (SQLite FTS5) across question stems and explanations.

### Progress and motivation
- Daily streak with streak freezes (one earned per 7-day streak).
- XP and levels, and 19 achievements.
- Statistics: activity heatmap, review forecast, retention, learning velocity,
  per-topic accuracy (weakest topics are the ones with the lowest accuracy)
  and session history.

### Offline and private
- No account, no telemetry, no cloud. Everything is stored on the device in
  SQLite.
- Local notifications: a daily reminder at the time you choose, a
  streak-at-risk reminder at 21:30 and a weekly summary.
- Backup: one-tap `.qebackup` export, optional automatic backups to a folder,
  and a restore that checks the file and rolls back if anything fails. A
  safety copy is made before a pack update, a pack deletion or a restore, with
  Undo. Android system backup also includes your progress, but not pictures and
  videos: its limit is 25 MB.
- Languages: English, Russian, Spanish, German and Arabic (right-to-left).

---

## Getting started

### Prerequisites
- Flutter 3.50.0 / Dart 3.14.0 (pinned in `.metadata`)
- Android SDK and an Android phone or emulator

### Run it
```bash
git clone https://github.com/glusifer/QeEdu.git
cd QeEdu
flutter pub get
flutter run
```

Generated code (Drift, localizations) is committed. After changing the
database schema or Drift tables, regenerate it with
`dart run build_runner build --delete-conflicting-outputs`.

### Checks
All checks run locally; there is no hosted CI.
```bash
dart run tool/check.dart           # format, analyze, tests, engine coverage
dart run tool/check.dart --device  # also on-device Patrol tests
```
See [AGENTS.md](AGENTS.md) for the full workflow, schema changes and the Play
release steps.

---

## Architecture

- **Framework:** Flutter, Android only.
- **State:** [Riverpod](https://riverpod.dev/).
- **Database:** [Drift (SQLite)](https://drift.simonbinder.eu/) with WAL and
  FTS5.
- **Routing:** [go_router](https://pub.dev/packages/go_router), including
  `qeedu://` links from notifications.
- **Design system:** a small Material 3 component kit in `lib/core/widgets`.

Code is organised by feature (`lib/features/<feature>/{data,domain,presentation}`);
domain code has no Flutter imports, which keeps the scheduling engine fully
unit-tested.

---

## Documentation

- [QE-SR algorithm](docs/algorithm.md)
- [QE-CSV pack format](docs/pack_format.md)
- [AI pack prompt](docs/ai_pack_prompt.md)
- [Performance notes](docs/performance.md)
- [Original development plan](docs/qeEdu_initial_plan.md) (historical; parts no
  longer apply, such as desktop and iOS support)

---

## License

Distributed under the MIT License. See `LICENSE`.
