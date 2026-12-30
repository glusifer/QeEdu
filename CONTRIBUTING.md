# Contributing to QeEdu

Bug reports, ideas and pull requests are welcome. For anything larger than a
fix, please open an issue first, so nobody builds something that can't be
merged.

## Setup

1. Install Flutter 3.50.0 (Dart 3.14.0) and the Android SDK.
2. `git clone https://github.com/glusifer/QeEdu.git`
3. `flutter pub get`
4. `flutter run`

Generated code is committed. After changing the database, run
`dart run build_runner build --delete-conflicting-outputs`.

## Before you open a pull request

1. Run `dart run tool/check.dart`. It checks the format, runs the analyzer and
   the tests, and is the only gate: there is no hosted CI.
2. Add a test that fails without your change.
3. Describe the change in `CHANGELOG.md`, under Unreleased.
4. Scheduling, XP and streaks follow [docs/algorithm.md](docs/algorithm.md),
   and packs follow [docs/pack_format.md](docs/pack_format.md). If you change
   one of these rules, change the document first.

[AGENTS.md](AGENTS.md) has the full workflow, database changes and releases.

## Study packs

Don't add packs that copy exam questions, books or standards you have no right
to publish.
