# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `pack_maker/`: a folder for the PC that turns any PDF into a pack. An AI agent
  (Codex, Claude Code or Antigravity) writes the questions, and a script checks
  each one against the PDF, makes a review page and builds the zip. The app
  itself is unchanged.

## [1.1.0] - 2026-12-30

### Added
- Packs can be paused: "Packs you study" on Home lists them with a switch each.
  A paused pack gives no new cards and no reviews to daily study, and isn't
  counted on Home, in reminders or in the forecast. Its progress and its review
  dates stay, and it can still be practised from the Library.
- Every question can be changed from its preview: text, answers, which of them
  are right, explanation and reference. A changed question keeps its schedule.
  A pack update leaves the changes alone and still brings news for the parts
  you didn't touch, and "Restore original" goes back to the pack's version.
- Vocabulary cards say their English words, each with its own button, in a
  session and in the question preview. The phone's own voice is used, British
  if there is one. When the English word is the answer, its button appears
  after answering (docs/pack_format.md, section 12.12).
- "Listen" reads any other question aloud, in the language of its pack.
- "Add word" in a pack or a chapter adds words by hand: chapter, word and
  answer, and optionally wrong answers, an explanation, a reference, pictures
  and videos. Missing wrong answers are borrowed from other questions of the
  pack in each session. Added words come first among the new questions, stay
  when the pack is updated, and can be changed or deleted from Browse.
- Questions can show pictures, animated pictures and videos, with the
  question or with the explanation. A pack brings them in a zip together with
  its CSV (docs/pack_format.md, section 12.8).
- "Your pictures and videos", next to the explanation, adds your own to any
  question. They stay when the pack is updated.
- Backups contain the pictures and videos.
- "Create Backup" can save the file on the phone, in Download/QeEdu, or share
  it. Automatic backups never delete a file saved this way.
- A safety copy of all study data is made before a pack update, a pack
  deletion and a restore. The first two offer Undo right away; the last three
  copies are under Settings, Safety copies.
- Question search opens from the Library and finds codes such as API-510.
- An exam can lose its date.
- Android 13 and later offer the app's languages in the system settings.

### Changed
- A switched-off switch is easy to see in dark mode.
- New cards come from the packs in turn. Before, a pack gave none until every
  pack imported earlier had run out.
- Extra practice leaves the schedule alone when the answer is right. A wrong
  answer still brings the question back.
- Weak questions fill up to 20 % of a session (was 15 %).
- Next and Confirm stay at the bottom of the screen, a phone held sideways
  gets the menu at the side, and every screen fits at 200 % text.
- "Continue learning" lists the packs studied last.
- Deleting a collection or an exam asks first.
- The longest "Maximum interval" reads "No limit" instead of "36500 days".
- A large import reads its rows faster.
- Imports leave no second copy of the pack in the database, the images take
  0.6 MB instead of 36 MB, and dashboards reload once per answer.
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
- In Arabic, "+484 XP" and the titles, questions and answers of an English pack
  read in the right order on every screen. Russian uses one word for packs.
  Long pack titles show in full with large text, and the + button for exams has
  a name for screen readers.
- "Save Note" stays above the keyboard with the phone sideways.
- Reminders can come at the exact minute: "Reminders on time" in Settings asks
  Android for it. Without it they can be up to an hour late, as before.
- `docs/pack_template.csv` can be imported, and a row with too few or too many
  fields says how many it needs.
- Your own collections can be filled: the bookmark in the question preview
  adds a question to them or takes it out.
- A note can be written from the question preview in Browse, as My Notes says.
- Automatic backups go to Download/QeEdu when the phone gives the app no
  storage folder of its own, instead of a private folder that nothing else
  can read.
- Settings says why the last automatic backup failed.
- The pictures beside automatic backups stay out of the phone's gallery.
- Updating a pack keeps progress, notes, stars and certification links.
  Questions the new version removed are hidden instead of deleted.
- An interrupted import leaves the installed pack as it was.
- Scheduling follows docs/algorithm.md: each answer is recorded once, option
  order and re-asked questions behave as specified, one definition of
  "mastered".
- Home, Stats and Profile update after a session and recover from errors.
- Reminders are delivered, survive reboots and app updates, no longer need the
  exact-alarm permission, and follow the phone to another time zone.
- Links to the daily session open it, and closing it returns Home.
- Restore checks the backup before replacing data and rolls back on failure,
  settings included; the app restarts in place afterwards.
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
- The one-day learning step waits for tomorrow, and reading a long question
  no longer counts as hesitating.
- Home offers only what is left to do today.
- Learning settings take effect at once.
- Session history, the Retention and Velocity screens and chapter numbers
  show real figures; the question preview marks the correct answer.
- The session history, the answers in the session summary and "All caught up"
  stay readable with large text and sideways, and the heatmap names the right
  weekdays.
- Import and Achievements lead back to Home.
- A finished day no longer cancels tomorrow's reminder, and the exam
  countdown lasts until exam day is over.
- Intervals grow by the capped ease, cards relearned together spread over
  several days, and a card is a day late only from 04:00.
- With Standard steps, the 10-minute step waits its 10 minutes instead of
  coming back within seconds, and the longest overdue cards come first.
- An app update that is cut off while it upgrades the study data leaves the
  data as it was and tries again at the next start.
- An interrupted session continues where it stopped.
- Every achievement can be earned, and only when it is.
- Profile, the session summary and the achievements share one XP total.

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
