# Contributing to qeEdu

First off, thank you for considering contributing to qeEdu! It's people like you that make qeEdu a great tool for the engineering community.

## Development Setup
1. **Prerequisites:** Flutter SDK (`^3.12.1`) and Dart.
2. **Clone the repo:** `git clone https://github.com/glusifer/QeEdu.git`
3. **Install Dependencies:** `flutter pub get`
4. **Code Generation:** `dart run build_runner build --delete-conflicting-outputs`

## Pull Request Process
1. Ensure your code passes all linting: `flutter analyze`
2. Ensure you have added or updated tests, and run the test suite: `flutter test`
3. Follow the strict architectural guidelines outlined in the `docs/qeEdu_initial_plan.md`.
4. Update the `CHANGELOG.md` with details of changes to the interface.
5. Create a Pull Request describing your changes.

## Performance Budgets
If you are adding new features, please consult the Performance Strategy in the initial plan. All interactions must hit strict frame and memory limits to ensure the application continues running beautifully on lower-end devices.
