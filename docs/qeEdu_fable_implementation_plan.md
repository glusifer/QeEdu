# qeEdu — Implementation Plan & Tracker (fable)

**Generated:** 2026-07-25 from `docs/qeEdu_fable_final_review.md` (finding IDs `FR-*` refer to that report — each task restates enough context to be executed without rereading it).
**Audience:** a Claude/Antigravity session with zero prior project knowledge.
**This document is the official implementation tracker. Update the checkboxes as work completes.**

Legend:
[x] Done
[ ] Not done

**Global conventions for every task (do not repeat per task):**
- Repo: `F:\2.MySoft\2.qe_edu`. Architecture is feature-first (`lib/features/<f>/{data,domain,presentation}`, shared `lib/core/`). Domain code is pure Dart (no Flutter imports). All time comes from the `Clock` abstraction (`lib/core/utils/clock.dart` + `clockProvider`) — never `DateTime.now()`. All colors/radii/fonts come from `lib/core/theme/` tokens — never raw `Colors.*`/hex.
- Definition of Done for every task: `flutter analyze` no new findings · `flutter test` fully green · new behavior covered by a test written **from the specification stated in the task**, not from current behavior · conventional commit referencing the task ID.
- The SRS/gamification specification of record is `docs/qeEdu_initial_plan.md` §13 (mirrored in `docs/algorithm.md`). Where this tracker states explicit values, they are normative.

---

## Phase 1 — Critical Fixes (SRS correctness & core loop)

**Objectives:** restore correct spaced-repetition behavior and the weak-question loop; every fix regression-locked by a test.
**Dependencies:** none — start here. **Priority:** P0. **Complexity:** ~1–2 sessions.
**Expected outcome:** the scheduler grades and schedules per spec with default settings; weak questions can be cured; tests encode the spec.

[x] **1.1 Fix inverted grading-threshold defaults (FR-C1)**
  Context: `SettingsService` defaults are `hesitationThresholdSec = 5`, `fastThresholdSec = 10` — inverted. `GradeDeriver` (`lib/features/learning/domain/grade_deriver.dart`) checks hesitation first, so any correct answer > 5 s grades `hard` (ease −0.15 each time). Spec: hesitation **25 s**, fast **6 s**.
  - [x] `lib/core/settings/settings_service.dart`: change defaults → `hesitationThresholdSec ?? 25`, `fastThresholdSec ?? 6`
  - [x] Add invariant: in both setters, and in `srsConfigProvider` (`lib/features/learning/domain/learning_providers.dart`), clamp so `fast < hesitation` (if violated: keep hesitation, set fast = min(fast, hesitation − 1); `assert` in debug)
  - [x] One-time prefs migration in `SettingsService` (or a small `migrateIfNeeded()` called from `main.dart`): if stored `hesitation < fast`, remove both keys so new defaults apply
  - [x] `lib/features/settings/presentation/settings_screen.dart`: ensure option lists contain the defaults (hesitation list gains 25 — already present; fast list `[3,4,5,6,8,10,15]` must include 6)
  - [x] Test (`test/core/settings/settings_service_test.dart`): fresh prefs → SrsConfig built via provider grades a 15 000 ms correct answer as `good` (construct `GradeDeriver(config)` directly)
  - [x] Verification: run app fresh; Settings shows 25 s / 6 s; answering a question in ~10 s then checking `review_log.grade` yields `good`

[x] **1.2 Restore SM-2 lapse ease-penalty (FR-C2)**
  Context: `_processReviewPhase` `again` branch in `lib/features/learning/domain/srs_engine.dart` (~line 143) enters relearning without touching ease. Spec §13.6.3: EF −0.20 on lapse, clamped to [1.30, 2.80]. Also `hard`/`easy` use literal ±0.15 instead of `config.easePenaltyHard` / `config.easeBonusEasy`.
  - [x] `again` branch: `final ease = (state.ease + config.easePenaltyAgain).clamp(config.minEase, config.maxEase);` include `ease: ease` in the returned `copyWith`
  - [x] Replace literals with `config.easePenaltyHard` / `config.easeBonusEasy` in the hard/easy branches
  - [x] Update `test/features/learning/domain/qe_sr_engine_test.dart` and `srs_vectors_13_15_test.dart` **from the plan's tables** (vector 3: interval 25, EF 2.5, wrong → EF 2.3). If a current assertion expects unchanged ease on lapse, the assertion is the bug.
  - [x] Verification: `dart run tool/coverage_gate.dart` still passes (engine 100%)

[x] **1.3 Reconcile SRS tunable defaults with the plan (FR-H3) — decision + code**
  Context: `SettingsService` ships `maxIntervalDays ?? 36500`, `dailyNewLimit ?? 10`, `gentleSteps ?? true`; plan §13.1 says 365 / 15 / Standard(false). Two valid resolutions — pick ONE, do both halves:
  - [x] **Resolution A (Adopted)**: Updated plan §13.1 documentation to match shipped code (36500 d, 10 new, Gentle=true) with rationale (36500 d = no artificial 1-year interval cap for lifelong learning; 10 new/day = manageable review load for dense codebooks; Gentle=true = 10m/1d sub-day steps for working professionals).
  - [x] Updated `lib/features/settings/presentation/settings_screen.dart` option list for `maxIntervalDays` to include `36500` (`const [30, 90, 180, 365, 730, 36500]`).
  - [x] Unit tests in `test/core/settings/settings_service_test.dart` prove that fresh defaults match Resolution A (`36500`, `10`, `true`).

[x] **1.4 Fix weak-question cure & manual-flag precedence (FR-C3)**
  Context: `lib/features/learning/presentation/providers/session_state_provider.dart` (~lines 305–384) writes `isWeak = detector.isWeak(...)` unconditionally. `WeaknessDetector` returns true whenever lifetime `lapses >= 3`, and lapses never decrease ⇒ permanent weakness; cure (+5 XP, `comeback_25`) unreachable for that class; manual `toggleWeakFlag()` overwritten on next answer. Spec §13.8: cure = 3 consecutive correct clears the flag (overrides detection); detection sets it; otherwise the previous value (incl. manual) persists.
  - [x] Implement precedence in answer path: `if (isCorrect && newSnapshot.consecutiveCorrect >= config.weakCureStreak) newWeak = false; else if (detectorWeak) newWeak = true; else newWeak = wasWeak;`
  - [x] Compute `cured = wasWeak && !newWeak && isCorrect;` pass `cured` into `calculateAnswerXp` (gives +5 XP)
  - [x] Add fixture tests in `test/features/learning/domain/weakness_fixture_test.dart`: (a) lapse-weak question + correct ×3 → flag cleared, `cured=true` on third; (b) manual flag survives a correct answer that triggers no detection; (c) fresh lapse after cure re-sets flag
  - [x] Verification: run test; verify weak-question list contracts on cure in UI manual test, a new lapse re-sets the flag
  - [x] Verification: manual run — flag a question with `F`, answer it correctly once, confirm flag persists (Home weak count unchanged)

[x] **1.5 Split `abandoned` from `finished` session status (FR-H4)**
  Context: `abandon()` sets `SessionStatus.finished`; `session_screen.dart`'s `ref.listen` navigates to the summary on `finished && answeredCount > 0`, while `_confirmClose` also calls `context.pop()` → double navigation race when leaving mid-session.
  - [x] Add enum value `SessionStatus.abandoned` in `lib/features/learning/presentation/providers/session_state_provider.dart`
  - [x] Update `abandon()`: set `status = SessionStatus.abandoned` (do not set `finished`)
  - [x] Ensure `session_screen.dart`'s `ref.listen` checks `status == SessionStatus.finished` (ignores `abandoned`)
  - [x] Handle `SessionStatus.abandoned` cleanly in `session_screen.dart` build
  - [x] Widget test (`test/features/learning/presentation/session_widget_test.dart`): answer one question, invoke close→Leave; expect navigation lands on the previous route and **no** summary route was pushed
  - [x] Verification: manual — leave after 1 answer on device: straight back to Home, no summary flash

[x] **1.6 Award daily-goal +30 at the crossing answer, not at finish (FR-H5)**
  Context: currently `isGoalCrossed` is only evaluated in the finish branch of `answer()`; abandoning after crossing loses the bonus for the whole day. Spec §13.11.2: +30 once/day at the answer that crosses the goal.
  - [x] `StreakEngine.evaluateGoalAfterReview` (`lib/features/gamification/domain/streak_engine.dart`): return `Future<bool>` (true when the goal transitioned to met in this call)
  - [x] In the same call, when newly met: add 30 to `daily_stats.xpEarned` and to `app_meta.xp_total` (it runs inside the answer transaction already)
  - [x] `session_state_provider.answer()`: add the returned 30 to `baseXpEarnedInSession`/session row so the UI total matches; **remove** `isDailyGoalCrossedInSession` from the finish-time `XpEngine.calculateSessionXp` call (keep completion +20 + multiplier)
  - [x] Adjust `XpEngine.calculateSessionXp` signature/callers accordingly (parameter can remain with default false, or be removed — prefer removal + update `xp_engine_test.dart`/`xp_fixture_test.dart` from spec)
  - [x] Test: fixture crossing goal at answer N then abandoning → daily_stats/xp_total include +30 exactly once; second session same day gets no second bonus

---

## Phase 2 — High Fixes (delivery pipeline & gamification wiring)

**Objectives:** working CI; achievements all reachable; Home consistent with settings.
**Dependencies:** 2.2 should land after Phase 1 so CI's first green run locks the fixes. **Priority:** P0/P1. **Complexity:** ~1–2 sessions.

[x] **2.1 Arm CI — fix branch filter (FR-H1)**
  Context: `.github/workflows/ci.yaml` and `release.yml` trigger on `branches: [main]`; the repository branch is `master`. CI has never run; `--fatal-infos` would currently fail anyway (see 2.5).
  - [x] Both workflows: `branches: [master, main]`
  - [x] Trigger one manual run (`workflow_dispatch`) — expected to fail on infos; that failure is the burn-down driver for 2.5
  - [x] Verification: after 2.5 lands, a push to master runs analyze→test→coverage-gate→builds green

[x] **2.2 Home reads the real daily goal (FR-H2)**
  Context: `lib/features/home/presentation/providers/home_state_provider.dart:145` reads `prefs.getInt('dailyGoalReviews')` — a key nothing writes; `SettingsService` uses `'daily_goal'`.
  - [x] Replace with `ref.watch(settingsServiceProvider).dailyGoal` and `ref.watch(settingsRevisionProvider)` (pattern identical to `srsConfigProvider` in `learning_providers.dart`); remove the raw `sharedPreferencesProvider` access and the unused `intl` import
  - [x] Widget test (`test/features/home/presentation/home_screen_test.dart`): set goal 30 via `SettingsService`, pump Home → ring shows `x/30`
  - [x] Verification: change goal in Settings → Home ring updates without restart

[x] **2.3 Wire all achievements (FR-H6)**
  Context: only `evaluateSessionFinish` and `evaluateImport` are called. `evaluateStreak` is gated behind `StreakEngine.achievementEngine` which is null in the answer path (session provider hand-builds `StreakEngine(db, config)` at `session_state_provider.dart:663`); `evaluateVolumeMetrics` and `evaluateUiInteraction` have zero call sites. Dead: streak_7/30/100, goal_50, reviews_100/1000/10000, xp_10000, mastered_50/500, comeback_25, explorer.
  - [x] `sessionStateProvider` family: replace hand-built `StreakEngine(...)` with `ref.watch(streakEngineProvider)` (from `lib/features/gamification/domain/gamification_providers.dart`, which injects `achievementEngineProvider`)
  - [x] At session finish (after `evaluateSessionFinish`): call `achievementEngine.evaluateVolumeMetrics(lifetimeReviews: …, lifetimeXp: …, masteredCount: …, weakCures: …)` — lifetimeReviews = SUM(daily_stats.reviewsDone) (add a small DAO helper), lifetimeXp = `app_meta.xp_total`, masteredCount = existing mastered query in `StatsRepository`/DAO, weakCures = new `app_meta` counter `weak_cures_total` incremented in the answer transaction when `cured` (Phase 1.4)
  - [x] `evaluateUiInteraction('search'|'browser'|'stats')`: call once per screen visit from `SearchScreen`, `QuestionBrowserScreen`, `StatsScreen` (initState/first-build guard)
  - [x] Integrity test: table-driven test enumerating `AchievementCatalog.all` codes against a hand-maintained map code→trigger-mechanism; fails if a catalog code is absent from the map (forces future wiring)
  - [x] Fixture test: simulate goal met → `streak_7` progress row advances
  - [x] Verification: fresh DB, finish a goal-meeting session → Achievements screen shows progress on streak/volume rows

[x] **2.4 Wire the Gentle-steps setting into the engine (FR-M2)**
  Context: `gentleStepsProvider` exists (`learning_providers.dart`) but `QeSREngine` is constructed without `useGentleSteps` → the Settings toggle does nothing.
  - [x] In `sessionStateProvider`: `QeSREngine(config: config, useGentleSteps: ref.watch(gentleStepsProvider))`
  - [x] (Same edit location as 2.3's provider cleanup — do together; optionally introduce `srsEngineProvider`/`queueBuilderProvider` in `learning_providers.dart` so the family body stops constructing collaborators)
  - [x] Test: engine built from provider container with gentle=true uses the 2-step ladder (assert learning-step schedule difference)

[x] **2.5 Analyzer zero-warning burn-down (FR-M4) — CI gate prerequisite**
  Context: 10 warnings + ~135 infos; CI runs `flutter analyze --fatal-infos`.
  - [x] `dart fix --apply`, then manual fixes: remove 5 unused imports; `achievements_screen.dart:20` unused `theme`; `notification_engine.dart:102` explicit `<Question>[]`
  - [x] `home_screen.dart:52`: replace `false ? emptyState : content` with a real condition — `homeState` already implies pack knowledge; simplest correct: add `hasAnyPacks` to `HomeState` (COUNT on packs in `_init`) and branch on it. Empty state buttons (Import / Try sample) already exist in the dead branch — they become live.
  - [x] `settings_screen.dart:25`: stop writing `settingsRevisionProvider.notifier.state` from the widget — add `void bumpSettingsRevision(WidgetRef ref) => ref.read(settingsRevisionProvider.notifier).update((s) => s + 1);` in `settings_providers.dart` and call that (or convert the StateProvider to a Notifier with a `bump()`)
  - [x] `Radio` deprecations (FR-L7): migrate `_IntPickerTile` dialog to `RadioGroup`
  - [x] Delete `patrol_test/test_bundle.dart` + its analysis exclusion (FR-M10) — patrol regenerates bundles; the referenced `integration_test/screenshot_tabs_test.dart` does not exist
  - [x] Verification: `flutter analyze --fatal-infos` exits 0 locally, then in CI (closes 2.1)

---

## Phase 3 — Medium Fixes (robustness & hygiene)

**Objectives:** eliminate fragile edges and undocumented drift. **Priority:** P1/P2. **Complexity:** ~1–2 sessions.

[x] **3.1 JSON-safe session queue persistence (FR-M5)**
  - [x] `session_state_provider.dart` resume path (~163): `(jsonDecode(row.queueJson) as List).cast<int>()`; write path uses `jsonEncode(ids)` (two sites: `_init` insert, per-answer update)
  - [x] Test: resume round-trip with an empty and a 25-item queue

[x] **3.2 Due-count includes relearning (FR-L3)**
  - [x] `learning_dao.getDueCount`: `isIn(['learning','relearning','review'])`
  - [x] Test: seed one relearning row due today → count = 1 (extend `dao_round_trip_test.dart`)

[x] **3.3 Weak-practice ordering secondary key (FR-M6)**
  - [x] `learning_dao.getWeakPracticeCards`: orderBy `[lapses DESC, lastReviewedAt ASC]`; comment noting the plan's accuracy-window primary key is deferred (needs subquery)
  - [x] Test: two weak rows, equal lapses, different lastReviewedAt → older first

[x] **3.4 Custom-practice new-limit policy (FR-M1) — decision + doc + guard**
  Context: `getCustomPracticeCards` fallback (step 3) and `includeNew: true` can serve fresh cards beyond `dailyNewLimit`.
  - [x] Decision (recommended): explicit chapter/pack practice is exempt from the daily-new cap **only when `includeNew` is user-enabled in the setup sheet**; the silent fallback caps at `remainingNew` (change step 3 to filter `srsState != 'fresh'` OR cap fresh portion)
  - [x] Amend plan §13.13 (part of 3.6's v1.4.0 entry)
  - [x] Test: scope with only fresh cards, remainingNew = 0, includeNew=false → empty result; includeNew=true → served

[x] **3.5 Auto-heal guard + observability (FR-M8)**
  - [x] `qe_database.dart` `beforeOpen`: run the INSERT…SELECT only if `SELECT EXISTS(SELECT 1 FROM questions q WHERE q.id NOT IN (SELECT question_id FROM review_states))`; `debugPrint` healed count when > 0
  - [x] Test: orphaned question row healed on open (in-memory DB)

[x] **3.6 Plan v1.4.0 retro-amendment (FR-M7, FR-H3 decision, FR-M1 decision)**
  - [x] `docs/qeEdu_initial_plan.md`: changelog entry v1.4.0 documenting shipped-but-undocumented features — single-run mode (`disableSrsRepeats`: SRS grading unchanged, in-session repeats suppressed), Q&A review summary (S-31 extension, filters all/correct/incorrect), per-answer response capture (`QuestionReviewItem`), session metric chips, real-time chapter stats, 5 UI locales (supersedes L10N-1 "en only" and F9-13), logical-day model (supersedes §13.6.3 note), Phase 8.5 tracker check-off to match code
  - [x] Mark this audit + tracker as governing docs going forward (link both)

[x] **3.7 Minimal logging facade + fatal screen (FR-M9)**
  - [x] `lib/core/logging/qe_log.dart`: static ring buffer (200 entries, `add(level, msg, [error, stack])`), debugPrint sink in debug builds; wire `main.dart` zone handler + `FlutterError.onError` to it
  - [x] Minimal fatal screen: if bootstrap (`NotificationEngine.initializeTimezones`/prefs/db open) throws, `runApp` a plain MaterialApp showing "qeEdu failed to start", the error code, and a Copy-details button (`Clipboard.setData` of the ring buffer)
  - [x] Remove the unused `logger` package from `pubspec.yaml` (or adopt it as the sink — pick one; recommendation: remove, keep zero-dep facade)
  - [x] Test: QeLog ring rotation at 200; fatal widget renders given an error

[x] **3.8 Metric-chip colors via tokens (FR-L6)**
  - [x] `session_screen.dart` `_MetricChip` call sites: replace 6 hex literals with `context.qeColors.qeSuccess/qeWarning` (+ `.withValues(alpha: …)` containers) and scheme colors
  - [x] Golden refresh for session screen if golden exists

[x] **3.9 Emit `learning` review-kind (FR-L2)**
  - [x] `answer()` kind derivation: if `oldSnapshot.srsState` ∈ {fresh, learning, relearning} → `'learning'`; else due→`'scheduled'`/not-due→`'extra'`; non-daily modes: keep `'extra'` except learning-state answers may stay `'learning'` (they are real acquisition work) — document choice inline
  - [x] Confirm `StatsRepository.getRetention` mature/young filters still select `'scheduled'` only (unchanged semantics); add a log-kind distribution assertion to the stats fixture test

---

## Phase 4 — Import Pipeline v2 (Database-first) 

**Objectives:** convert import from file-shaped one-shot into the DB-first pipeline (final_review §3.2): persistent, resumable, undoable, adapter-based; groundwork for media/editor/sync.
**Dependencies:** Phases 1–2 (stable base, armed CI). **Priority:** P1 (before any Phase-9 media/registry/sync work). **Complexity:** Large (≈4–6 sessions across 6 milestones — each ships green independently).
**Migration principle:** the existing parser (`pack_csv_parser.dart`), validator (`FindingCode` catalog), and wizard survive — they become the CSV adapter, the validation service, and a viewer over batch state. No big-bang.

[x] **IMP-1 Staging schema (migration v5)**
  - [x] `lib/core/db/tables.dart`: add `ImportBatches` (id, sourceType, sourceName, packUid, state TEXT [staged|validated|previewed|committing|committed|failed|cancelled], createdAt, committedChunks INTEGER DEFAULT 0, totalsJson TEXT, errorSummary TEXT) and `StagedQuestions` (id, batchId FK CASCADE, rowNo, canonicalJson TEXT, contentHash TEXT, validationJson TEXT, action TEXT [add|update|remove|unchanged|skip])
  - [x] Indexes: stagedQuestions(batchId), stagedQuestions(batchId, contentHash); migration v4→v5 additive in `qe_database.dart`; bump `schemaVersion` to 5; regenerate; extend `schema_test.dart` smoke round-trip to the new tables
  - Acceptance: fresh install and v4→v5 upgrade both open; all tests green; no behavior change anywhere

[x] **IMP-2 Stage-then-read wizard**
  - [x] New `lib/features/import/data/staging_repository.dart`: `createBatch(source) → batchId`, `stageParsedPack(batchId, ParsedPack)` (rows → canonicalJson + hash + per-row findings into validationJson), `watchBatch(batchId)`, `batchFindings(batchId)`
  - [x] `ImportNotifier` (in `import_wizard_screen.dart` — consider extracting `import_controller.dart` while here): after isolate parse, write into staging and drive the wizard from batch state instead of the in-memory `ParsedPack`
  - [x] Validation report + preview steps read from staging queries; UX unchanged
  - [x] Tests: staging round-trip for the sample pack; findings persisted per row match parser output
  - Acceptance: import J-flow identical to today from the user's perspective; killing the app mid-wizard leaves an inspectable `staged` batch (cleaned by IMP-3's janitor)

[x] **IMP-3 Diff, chunked commit, resume**
  - [x] `DiffService` (data layer): per pack_uid, hash-join staged↔live `questions` → set `action` per row (add/update/remove/unchanged); wizard preview shows the delta summary (reuse existing conflict UI)
  - [x] Commit: chunks of 500 staged rows per transaction; after each chunk update `batch.committedChunks`; batch state `committing` → `committed`; on relaunch, an open `committing` batch offers **Resume import** (continue from committedChunks) via a wizard entry card; `staged/validated` batches older than 24 h are auto-cancelled (janitor on app start)
  - [x] Replace `ImportRepository.writeNewPack`'s single-transaction path with the chunked committer (keep the repository API; internals change)
  - [x] Tests: fault-injection — throw after chunk 1 of 3, reopen, resume, final state equals a clean one-shot import (row-count + hash comparison); unchanged-row short-circuit (re-import same file → 0 add/0 update)
  - Acceptance: 10k-row generated corpus (`tool/generate_corpus.dart`) imports with bounded memory and survives a mid-commit kill

[x] **IMP-4 Undo last import**
  - [x] On commit, store reverse-delta per batch (removed/overwritten previous `canonicalJson` into a `batch_undo` payload column or sibling table)
  - [x] Pack detail menu: "Undo last import" (enabled when the pack's most recent committed batch has undo data) → applies reverse-delta in chunks; learning state for re-added questions restores by `question_uid` linkage (review_states rows were never deleted for `update` actions; for `remove`+undo, restore the question row and its surviving review_state)
  - [x] Tests: import v2 over v1, undo → questions bit-identical to v1 export; progress preserved
  - Acceptance: single-level undo documented in pack_format.md/user docs

[x] **IMP-5 Adapter seam**
  - [x] `lib/features/import/domain/import_source_adapter.dart`: `abstract interface class ImportSourceAdapter { String get sourceType; Stream<StagedRow> stage(SourceInput input); PackMetadata? metadata; }`
  - [x] Port: CSV-file, CSV-paste, AI-paste (current `ai_prompt_screen` flow) to adapters; wizard's pick step selects an adapter; delete the bespoke branches
  - [x] Tests: each adapter stages the sample content to identical staging rows as the legacy path (golden-fixture equality)
  - Acceptance: adding a hypothetical JSON adapter requires only a new adapter class (prove with a 20-line test-only adapter)

[x] **IMP-6 Dormant schema for media, revisions, sync (migration v6)**
  - [x] Tables: `Attachments` (id, questionId FK, kind [image|audio|pdf], path, hash, bytes INTEGER), `QuestionRevisions` (questionId FK, rev, contentJson, sourceBatchId, createdAt); add `updatedAt` + `deletedAt` (tombstone) columns to packs/topics/questions (sync groundwork, feature #47)
  - [x] No UI; adapters may stage attachment refs (stored, unrendered — mirrors the QE-CSV reserved-columns approach)
  - [x] Schema tests only
  - Acceptance: F9-2 (media), F9-3 (editor), F9-5 (sync) are unblocked at the schema level; plan Phase 9 entries annotated "depends: IMP-6"

---

## Phase 5 — Structural Refactor & Scale Hardening

**Objectives:** pay down the concentrated debt; verify budgets at target scale. 
**Dependencies:** Phase 1 complete (never refactor and fix simultaneously). **Priority:** P2. **Complexity:** Large.

[x] **5.1 Extract `AnswerProcessor` from the session provider (FR-M3)**
  - [x] New `lib/features/learning/domain/answer_processor.dart` (pure): input `(Question, ReviewSnapshot old, bool isCorrect, int responseMs, List<bool> recentAccuracy, SrsConfig, DateTime now)` → output record `AnswerOutcome { ReviewSnapshot next; Grade grade; bool newWeak; bool cured; int answerXp; String reviewKind; }` — encapsulates grade derivation, SRS transition, weakness precedence (1.4), XP, kind
  - [x] New `lib/features/learning/data/session_writer.dart`: the single transaction (review_states upsert, daily_stats, xp_total, review_log, session row) taking an `AnswerOutcome`
  - [x] `SessionStateNotifier.answer()` shrinks to: gather inputs → processor → writer → queue/state bookkeeping (< 60 lines); file total back under 400 lines
  - [x] Unit tests move to `answer_processor_test.dart` (pure, no DB) + `session_writer` fault-injection test (transaction atomicity)
  - Acceptance: behavior-identical (all existing fixtures green untouched except imports); coverage gate extends to the new domain file

[x] **5.2 SQL-side statistics aggregation (FR-M11)**
  - [x] Convert ST-3 retention, ST-10 topic accuracy, ST-11 velocity in `lib/features/stats/data/stats_repository.dart` from row-fetch+Dart-count to `selectOnly`/`customSelect` aggregates (identical formulas; document each query with its plan section)
  - [x] Perf harness: test seeding 200k review_log rows via generator, asserting each metric query < 100 ms on the dev machine (tagged `perf`, excluded from default CI lane if slow)
  - Acceptance: stats screens visually identical on a seeded DB (fixture equality tests on the numbers)

[x] **5.3 Plan-derived invariant test pack (anti-regression umbrella)**
  - [x] `test/invariants/`: (a) SrsConfig defaults table (from 1.3), (b) grading boundary matrix (6 s/25 s edges), (c) XP value table §13.11.1, (d) achievement trigger map (from 2.3), (e) fast<hesitation invariant, (f) review-kind emission matrix (3.9)
  - [x] Each file headed by a comment: "Derived from qeEdu_initial_plan.md §X — change the plan first."
  - [x] Acceptance: deliberately re-introducing FR-C1 or FR-C2 locally makes ≥ 1 invariant test fail

[ ] **5.4 Accessibility verification pass for the v2 palette**
  - [ ] Extend `test/accessibility_test.dart` with `textContrastGuideline` + `androidTapTargetGuideline` sweeps over Home, Session (asking + revealed), Library, Stats in both themes
  - [ ] Fix any token failing AA (adjust in `qe_theme.dart` only; changelog entry)
  - [ ] Manual: TalkBack answer-flow walkthrough; record results in `docs/performance.md` sibling `docs/a11y.md`
  - Acceptance: guideline tests green in CI

[ ] **5.5 CI matrix extension (FR-L5)**
  - [ ] Add macOS build job (`flutter build macos --debug`); optional Linux job
  - [ ] Cache pub + gradle for speed
  - Acceptance: 4-lane green pipeline on master

---

## Phase 6 — High-Value Feature Wave A (post-stabilization quick wins)

**Objectives:** ship the five highest value-per-effort features from the audit's Phase-4 catalog (final_review §4). All are P1/S-M effort, all reuse existing data. **Dependencies:** Phases 1–2. **Priority:** P2.

[ ] **6.1 Session history browser (#37)**
  - [ ] Entry: Stats → "Sessions" deep-dive tile → list of `sessions` rows (date, mode, n/n correct, XP) → tapping opens the existing `SessionSummaryScreen` fed from `review_log` for that session (reconstruct `QuestionReviewItem`s: question join + wasCorrect; selectedIndices unavailable historically → hide option-level detail for past sessions or store it going forward in review_log as `selected_json` — decide: recommend adding the column in IMP-1's migration to start capturing)
  - [ ] Tests: repository query + screen renders fixture sessions

[ ] **6.2 Per-question notes (#23)**
  - [ ] Schema (fold into v5/v6 migration): `question_notes(questionId PK FK, body TEXT, updatedAt)`; note editor sheet from reveal footer + browser preview; note indicator icon on QuestionRow; include notes in FTS (new FTS column or separate fts table — simplest: extend `question_fts` with a `note` column and triggers)
  - [ ] Tests: CRUD + FTS hit on note text

[ ] **6.3 Bookmarks & collections (#24)**
  - [ ] Schema: `collections(id, name)`, `collection_items(collectionId, questionId)`; star action on reveal/browser; Library segment "Collections"; practice-collection via existing custom session with an id-list arg (extend `SessionArgs` with `questionIds`)
  - [ ] Tests: collection CRUD; session built from a collection

[ ] **6.4 Auto-backup rotation (#42)**
  - [ ] Setting: auto-backup on/off + folder + keep-N (default 5); on app pause (existing lifecycle hook in `app.dart`) if last backup > 24 h → run existing `BackupService` to the folder, prune oldest beyond N
  - [ ] Restore picker lists folder backups with dates/sizes
  - [ ] Tests: rotation prune logic (pure), service invocation gate

[ ] **6.5 Certification profiles (#17) — foundation only**
  - [ ] Schema: `certifications(id, name, examDate, targetScore, status)`, `certification_packs(certId, packId)`; Library gains an optional grouping header by certification; Home shows nearest exam countdown chip (#18-lite) when an examDate exists
  - [ ] Forecast (#2), taper (#18 full), renewal (#19) explicitly deferred to Wave B — schema anticipates them
  - [ ] Tests: CRUD + grouping query

---

## Phase 7 — Roadmap alignment (bookkeeping)

[ ] **7.1 Update `qeEdu_initial_plan.md` tracker**
  - [ ] Check off completed M31–M38 items to match verified code state
  - [ ] Insert Phase 10 (Stabilization = this plan's Phases 1–3), Phase 11 (Import v2 = Phase 4), Phase 12 (Wave A = Phase 6) into the tracker; re-order Phase 9 per final_review §5 (F9-1 first; F9-2/5/6 marked blocked-by IMP-6; F9-13 marked superseded-by shipped locales)
  - [ ] v1.4.0 changelog entry (shared with 3.6)

[ ] **7.2 Adopt this file as the living tracker**
  - [ ] Add a pointer at the top of `qeEdu_initial_plan.md` tracker: "Active execution tracker: docs/qeEdu_fable_implementation_plan.md"

---

## Verification checklist (run after every phase)

- [ ] `flutter analyze --fatal-infos` → 0
- [ ] `flutter test` → all green; `dart run tool/coverage_gate.dart` → pass
- [ ] `flutter build apk --debug` and `flutter build windows --debug` → success
- [ ] Manual smoke: import sample pack → daily session (answer correct, wrong, leave-and-resume) → summary → Home counters consistent with Settings goal
- [ ] Push to master → CI green (after 2.1/2.5)

## Risk register

| Risk | Mitigation |
|---|---|
| Fixing engine constants (1.1/1.2) changes existing users' schedules | Changes only affect *future* grading; no retroactive rewrite of stored ease/intervals — document in changelog. Prefs migration (1.1) only deletes inverted values. |
| Test updates masking behavior changes | Rule enforced in every task: tests derive from the spec text quoted in the task, never from current output. |
| Import pipeline refactor destabilizing a working feature | Six independently-green milestones; legacy path deleted only in IMP-5 after adapter-equality tests pass. |
| Achievement volume metrics slow at session finish | All inputs are O(1) lookups except reviews-sum (indexed aggregate over daily_stats — bounded by days, not reviews). |
| CI `--fatal-infos` blocking urgent work before 2.5 completes | Land 2.1 + 2.5 in the same PR; until merged, run the pipeline via workflow_dispatch only. |

## Future improvements (tracked, not scheduled)

- Wave B features: readiness forecast (#2), weak-topic prediction (#1), planner (#20), vacation mode (#21), quests (#31), response-time analytics (#39), learning-debt indicator (#40)
- Wave C/D: OCR (#13), PDF extractor (#14), AI validator (#10) on staging, QR distribution (#45), voice mode (#15), kiosk mode (#48), reference library (#27), calculators (#30)
- Mock Exam (F9-1) on the single-run foundation; FSRS option (F9-4) using review_log ground truth
- Sync engine over IMP-6 groundwork (F9-5); web (F9-7) after sync

*End of implementation plan. Keep the checkboxes current.*
