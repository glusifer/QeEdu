# qeEdu

**An open-source, offline-first, cross-platform Flutter application for engineering-certification exam preparation.**

qeEdu (QualityEdify Education) teaches and retains large bodies of factual and procedural knowledge — such as weld defect acceptance criteria, NDT physics, coating inspection parameters, and code clauses — using active recall and spaced repetition.

## Why qeEdu?
- **Retention over Exposure:** Built around the **QE-SR v1** scheduling algorithm (a specialized SM-2 derivative), ensuring you learn material and retain it for exam day.
- **Offline First:** No account required. No telemetry. Your learning data stays on your device, making it perfect for remote sites.
- **Open Content (QE-CSV/1):** The app uses an open CSV format for all learning packs. You can author your own packs in Excel and import them easily.
- **Gamification & Habits:** Track your streaks, unlock achievements, and level up as you review.

## Installation
Currently available for Android (APK) and Windows (MSIX). Check the [Releases](../../releases) tab for the latest downloads.

## Usage
1. Open the app and go through the onboarding.
2. Download a `QE-CSV/1` formatted pack (or use the built-in sample).
3. Import the pack via the **Library** tab.
4. Go to **Home** and start your Daily Session!

## Documentation
- [How the Spaced Repetition Algorithm Works](docs/algorithm.md)
- [How to create your own packs](docs/pack_format.md)
- [Pack CSV Template](docs/pack_template.csv)

## Contributing
We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details on how to get started, run tests, and submit PRs.

## License
MIT License. See `LICENSE` for more information.
