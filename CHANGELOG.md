# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- A safety copy of all study data is made before a pack update, a pack
  deletion and a restore. The first two offer Undo right away; the last three
  copies are under Settings, Safety copies.

### Changed
- Android only: the iOS, Windows, Linux, macOS and web builds were removed.
- The home-screen widget was removed.
- An answer is saved the moment it is revealed; Next waits for the save and
  shows a saving state.
- Revealed options say "Correct answer" / "Your answer" in words, not only
  by colour.
- The session header is one line ("12 / 20 · 3 to repeat").
- More of the interface is translated into Russian, Spanish, German and
  Arabic.
- Importing a pack that is already installed shows how many questions are
  new, changed and removed before anything is written.
- Hosted CI was replaced by a local check script (`tool/check.dart`).
- Built with Flutter 3.50.0. Material widgets now come from the separate
  `material_ui` package; go_router moved to 18, the Android Gradle plugin to
  9.3.1, Gradle to 9.5.0 and Kotlin to 2.4.20. `custom_lint` and
  `riverpod_lint` were dropped because they crash on Dart 3.14.

### Fixed
- Updating a pack keeps progress, notes, stars and certification links.
  Questions the new version removed are hidden instead of deleted.
- An interrupted import leaves the installed pack as it was.
- Scheduling follows docs/algorithm.md: each answer is recorded once, option
  order and re-asked questions behave as specified, one definition of
  "mastered".
- Home, Stats and Profile update after a session and recover from errors.
- Reminders are delivered, survive reboots and app updates, and no longer
  need the exact-alarm permission.
- Links to the daily session open it, and closing it returns Home.
- Restore checks the backup before replacing data and rolls back on failure;
  the app restarts in place afterwards.
- Auto-backup writes to a folder it can use and reports failures.
- Android system backup keeps the study database.
- Release builds are signed with the Play upload key only.
- The backup file records the real app version.
- Missed days are recorded on the right dates: the last completed day stays
  completed, and opening the app between midnight and 04:00 no longer ends a
  streak.
- Reaching the daily goal no longer counts as an extra wrong answer in the
  day's statistics.
- Completed days, review counts and streaks that earlier versions recorded
  wrongly are corrected once, when the app is first opened.

## [1.0.0] - 2026-07-21

### Added
- **Core Engine**: Complete QE-SR v1 spaced repetition algorithm.
- **Import Pipeline**: Fully functioning CSV parser mapped to the `QE-CSV/1` specification.
- **UI/UX**: Dark and light mode themes mirroring the QualityEdify design language.
- **Library**: Package management, archive tools, and offline CSV exporting.
- **Gamification**: Streaks, XP calculations, and 17 unique achievements.
- **Statistics**: Granular metrics including a 12-month heatmap, due forecast, and mastery curves.
- **Search**: Blazing-fast SQLite FTS5 search system across all stems and explanations.
- **Accessibility & Localization**: Comprehensive TalkBack/Narrator support, WCAG AA compliance, and full translation scaffolding.

### Initial Release
- This is the initial public offering of the qeEdu platform.

## [0.1.0] - 2026-07-17

### Added

- M0: Repository scaffold with Flutter project structure
- CI pipeline (analyze, test, build Android/Windows; later replaced by a local check script)
- Full dependency list per architecture plan §10.4
- Folder skeleton for feature-first architecture
- MIT license
