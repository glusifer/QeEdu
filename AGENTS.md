# Agent workflow for QeEdu

Android-only Flutter app. There is no hosted CI: the local gate below is the
only regression protection, so run it before every push to `master`.

## Every change
1. Keep each fix in its own commit with a regression test that fails before
   the fix (domain/provider/widget test as appropriate).
2. Run the gate: `dart run tool/check.dart`
   (pub get → `dart format` check → `flutter analyze --fatal-infos` →
   `flutter test --coverage -x perf` → 100 % SRS-engine coverage gate).
   Golden tests (`golden` tag) run only on Windows, the reference machine.
3. If the change touches UI, navigation, Android config or native code, also
   run on the connected Android device:
   `dart run tool/check.dart --device` (adds `patrol test`; tests live in
   `patrol_test/`, each starts from a clean install), and capture
   before/after screenshots of the affected screens.
4. Push only when every step is green. Fix failures; never skip, disable or
   weaken a test to get green.

## Setup
- Flutter 3.50.0 / Dart 3.14.0 (see `.metadata`).
- Patrol CLI: `dart pub global activate patrol_cli` (4.7.0+ is required by
  `patrol` ^4.10.0; see the Patrol compatibility table).
  The gate runs it via `dart pub global run`, so no PATH change is needed;
  add `%LOCALAPPDATA%\Pub\Cache\bin` to PATH only to type `patrol` directly.
- Xiaomi/HyperOS test phone: Developer options need "Install via USB" and
  "USB debugging (Security settings)" (SIM + Mi account + mobile data). Every
  adb install still shows an Install confirmation on the phone, so the
  `--device` run is attended: tap Install twice per run (app + test APK)
  within ~10 s. The gate re-grants the background-activity-start permission
  (app op 10021) itself.
- Schema change: bump `schemaVersion`, then snapshot it with
  `dart run drift_dev schema dump lib/core/db/qe_database.dart drift_schemas/`
  and `dart run drift_dev schema generate drift_schemas/ test/core/db/generated/`
  (delete the generated `schema.dart` helper), and extend
  `test/core/db/migration_v1_to_current_test.dart` to start from it.
- Regenerate goldens (Windows only): `flutter test --update-goldens -t golden`.
- Perf harnesses: `flutter test -t perf`; corpus: `dart run tool/generate_corpus.dart`.

## Release
- Signing: copy `android/key.properties.example` to `android/key.properties`
  (git-ignored) and point it at the upload keystore. Release builds fail
  without it; they never fall back to the debug key.
- Version: `version: X.Y.Z+N` in `pubspec.yaml`. `N` is the Play versionCode:
  raise it for every upload, never reuse one. Bump `X.Y.Z` for user-visible
  releases.
- Google Play: `flutter build appbundle --release`, then upload
  `build/app/outputs/bundle/release/app-release.aab`.
- GitHub: `flutter build apk --release` makes the APK for every phone. For a
  smaller one, add `--target-platform android-arm64` (or `android-arm`).
  Don't use `--split-per-abi`: it changes the versionCode, and a phone with
  such an APK then refuses the normal one as a downgrade. Build files go up as
  assets of the GitHub release, never into git.
- Before uploading, install the release build over the previous release on
  the test phone (`adb install -r`) and check progress survived.
- Never change `applicationId` or, once published, the app signing key: Android
  then refuses the update, and uninstalling deletes the study data.
- A phone with a profile or debug build (debug key) can't update to the Play
  version. Save a backup outside the app and check it before uninstalling.

## References
- Algorithm (normative): `docs/algorithm.md`
- Pack format: `docs/pack_format.md`
- Labels such as "audit C-07" in comments and tests name findings of earlier
  code audits. The comment next to the label says what the finding was.
