# qeEdu — Final Comprehensive Audit (fable_final_review)

**Date:** 2026-07-25
**Auditor:** Claude (Fable 5) — independent verification pass; no finding accepted without reading the implementation
**Scope:** entire `lib/` (120 Dart files, ~15.5k lines ex-generated), `test/` (26 suites, 110 tests), `tool/`, `.github/`, `pubspec.yaml`, `assets/`, all `docs/`
**Baseline compared against:** `docs/audit_fable.md` (2026-07-18) and `docs/qeEdu_initial_plan.md` v1.3.0 (historical reference only)
**Build state at audit:** `flutter analyze` **0 errors** / 10 warnings / ~135 infos · `flutter test` **110/110 green** · schema **v4** · 5 UI locales (en/ru/es/de/ar) · debug builds verified earlier this cycle on Android + Windows

**Companion document:** `docs/qeEdu_fable_implementation_plan.md` — every finding below is converted into an actionable tracked task there. Finding IDs (`FR-*`) are stable and cross-referenced.

---

## 0. Executive verdict

qeEdu has grown from the M2 skeleton audited in July into a **feature-complete, well-structured application**: full learning loop, weak-question system, gamification, statistics, FTS5 search, QE-CSV/1+2 import with chapter intros, backup/restore, notifications, desktop support, five UI locales, and a real test suite with an engine-coverage gate. Architecture discipline (feature-first layers, pure domain engines, Riverpod DI, Clock injection — now **zero** raw `DateTime.now()` in `lib/`) is genuinely good.

**However, this audit found 3 Critical and 6 High defects — all in the learning/gamification core, and most introduced *after* the previous audit's fixes** (regressions from continued feature development). The worst: default grading thresholds are inverted (any correct answer slower than 5 seconds is graded "hard"), the SM-2 lapse ease-penalty has been silently dropped, CI has never run because workflows target a branch that doesn't exist, and 11 of 19 achievements are unreachable dead code. None of these are visible in a demo; all of them corrupt the product's core promise (calibrated spaced repetition) over weeks of real use.

**Production readiness: 6.5/10.** The gap to "ready" is narrow and well-defined: fix the Critical/High list (estimated 3–5 focused sessions), re-arm CI, and the app is a credible 1.0.

---

## 1. PHASE 1 — Verification of the previous audit (audit_fable.md)

Every prior finding re-verified by reading current code. Status legend: ✅ Fully Fixed · 🟡 Partially Fixed · ❌ Still Exists · ⚪ No Longer Applicable.

| Prior ID | Status | Evidence (file:line, current code) |
|---|---|---|
| **C1** weak system dead code | ✅ (with a NEW defect on the cure side → FR-C3) | `session_state_provider.dart:305–331` runs `WeaknessDetector` per answer against the last-N review_log window and writes `isWeak` (line 375). Detection works. Cure does not — see FR-C3. |
| **C2** XP split-brain | ✅ | Answer path uses `XpEngine.calculateAnswerXp` (line 334); `app_meta.xp_total` maintained per answer (394–405) and per finish-delta (503–527); session finish computes bonuses+multiplier once and stores into `sessions.xpEarned` (529–537); `StreakEngine` no longer writes the +30 itself (comment at `streak_engine.dart:99` — "XP logic moved to XpEngine"), so **no double count**. Summary displays stored values. |
| **C3** reviewKind hardcoded | ✅ | `session_state_provider.dart:343–357`: `extra` for non-daily modes and for non-due items in daily mode. (Plan's third kind `learning` still never emitted — recorded as FR-L2; ST-3 unaffected because its filter is `scheduled` + interval≥7.) |
| **C4** full-row overwrite loses flags | ✅ | Partial `ReviewStatesCompanion` upsert (`session_state_provider.dart:362–384`); `isSuspended` absent → preserved. (`isWeak` is always overwritten by the detector result — that is the FR-C3 mechanism, not a C4 regression.) |
| **H1** no resume/abandon | ✅ (with a NEW navigation race → FR-H4) | `SessionArgs.resumeSessionId` + queue rehydration (147–198); session row updated **per answer** (463–475); `abandon()` exists (585–597); Home shows Continue via `getActiveSession()` and auto-abandons >12h sessions (`home_state_provider.dart:80–91`, `learning_dao.dart:293–305`). |
| **H2** re-queue at end not gap | ✅ | Insert at `currentIndex + 1 + sameSessionGapCards` (`session_state_provider.dart:439–444`). |
| **H3** Clock unused | ✅ | `grep DateTime.now()` in `lib/` (excluding `clock.dart`, generated): **0 hits**. Clock injected everywhere incl. StatsRepository, ImportRepository, NotificationEngine, providers. |
| **H4** weak-injection count / custom new-limit | ✅ | Daily queue counts actual weak items via `getWeakCountForIds` (`session_queue_builder.dart:34–49`); custom queue passes `remainingNew` (82–103). Caveat: DAO fallback step 3 can serve fresh cards past the limit → FR-M1. |
| **H5** settings ignored / wrong defaults | 🟡 **Regressed differently** | `srsConfigProvider` exists and is wired (`learning_providers.dart`), Settings exposes the tunables — that part is fixed. BUT (a) Home reads goal from raw prefs key `'dailyGoalReviews'` which nothing writes (`home_state_provider.dart:145`; service key is `'daily_goal'`) → Home ring ignores the user's goal (FR-H2); (b) several defaults now contradict the plan and each other — hesitation **5 s**, fast **10 s** (inverted!), maxInterval **36 500**, newLimit 10, gentleSteps true (FR-C1, FR-H3). |
| **H6** dueFrom 04:00 missing | ⚪ (was partially wrong in the audit) → now ✅ and better | `date_utils.dart` implements a full **logical day** (04:00 boundary) used consistently for `dateKey`, day start/end, and `dueFrom`. Exceeds the plan's 04:00-due-only rule; internally consistent. |
| **H7** test gaps | ✅ (execution gap remains → FR-H1) | 26 suites incl. session widget tests, home/stats widget tests, goldens, streak/XP fixtures, §13.15 vector suite (`srs_vectors_13_15_test.dart`), notification-planner tests, search tests, integration `app_test.dart`; `tool/coverage_gate.dart` wired into CI. BUT CI itself never runs (FR-H1). |
| **M-a** dateKey duplication | ✅ | All call sites use `date_utils.dart`. (One dead `intl` import remains in home provider — lint noise.) |
| **M-b** catch-up heatmap holes | ✅ | Broken-streak days now also get a zero-activity `daily_stats` row (`streak_engine.dart:198–215`). |
| **M-c** "17-achievement" label | ✅ | Catalog has 19 codes; docs corrected. |
| **M-d** raw qtype strings | ✅ | `qtypes.dart` constants used at UI call sites (spot-checked `question_card.dart`). |
| **M-f** reference field on reveal | ✅ | Rendered in explanation panel. |
| **M-h** notification planner purity | ✅ | Pure `NotificationPlanner` + unit tests (`notification_planner_test.dart`); engine holds only platform/scheduling code with injected Clock. |

**Summary:** 13 ✅ · 1 🟡 (H5, regressed in a new form) · 0 ❌ · 1 ⚪. The previous audit's fixes held **except** where subsequent feature work (single-run mode, review summary, Q&A tracking, settings expansion) reintroduced drift — which is exactly what the new Critical/High findings below capture.

---

## 2. PHASE 2 — Full application audit

### 2.1 Finding format

Each finding: **Severity** (Critical / High / Medium / Low) · **Effort** (Quick Win < 1 h · Medium ≤ 1 day · Large ≤ 3 days · Major Refactor) · **Risk if ignored** · **Recommendation** · **Benefit**. File references are to current code.

### 2.2 CRITICAL findings

---

#### FR-C1 · Grading thresholds inverted — every correct answer slower than 5 s is graded "hard"

- **Where:** `lib/core/settings/settings_service.dart:96` (`hesitationThresholdSec ?? 5`), `:100` (`fastThresholdSec ?? 10`); consumed by `GradeDeriver` (`grade_deriver.dart:19–26`) via `srsConfigProvider`.
- **What:** The plan (and the SRS design) define hesitation = 25 s (slow-correct → `hard`) and fast = 6 s (fast-correct → `easy` candidate). Current defaults are hesitation **5 s** and fast **10 s** — semantically inverted (fast > hesitation). `GradeDeriver` checks hesitation first, so the effective behavior is: **any correct answer taking more than 5 seconds → `hard`** (ease −0.15 every time); ≤ 5 s → `easy`/`good`. The 10 s fast threshold is unreachable dead range. Reading a realistic certification MCQ takes 10–30 s, so in practice almost every correct review is punished as `hard`: ease grinds to the 1.30 floor, intervals grow only ×1.2, review load balloons, and the scheduler's calibration is destroyed.
- **Compounding:** the Settings UI option list for hesitation is `[10,15,20,25,30,45,60]` (`settings_screen.dart:98`) — the default `5` isn't even a representable choice, so the picker displays a value the user can never re-select.
- **Severity:** Critical · **Effort:** Quick Win (defaults) + Medium (stored-prefs migration & invariant).
- **Risk if ignored:** silently broken spaced repetition for every user; the app's core promise fails in a way no test or demo catches (all §13.15 vectors pass because they inject explicit config).
- **Recommendation:** (1) restore defaults hesitation = 25, fast = 6 in `SettingsService`; (2) enforce the invariant `fastThresholdSec < hesitationThresholdSec` in both the service setters and `srsConfigProvider` (clamp with a debug assert); (3) one-time prefs migration: if stored `hesitation < fast`, delete both keys (fall back to new defaults); (4) align Settings option lists to include defaults; (5) add a regression test constructing `SrsConfig` purely from a default `SettingsService` and asserting a 15 s correct answer grades `good`.
- **Benefit:** restores the entire SRS calibration; one of the two changes that most affect real learning outcomes.

---

#### FR-C2 · SM-2 lapse ease-penalty silently dropped (regression)

- **Where:** `lib/features/learning/domain/srs_engine.dart` `_processReviewPhase`, `again` branch (~line 143): enters relearning, increments lapses, resets counters — but performs **no ease change**. Plan §13.6.3 requires EF −0.20 (clamped ≥ 1.30) on every lapse. This penalty existed in the codebase earlier (fixed during the audit-correction cycle) and was lost in a later rewrite of the engine file.
- **Also:** `hard`/`easy` branches use literal `−0.15`/`+0.15` instead of `config.easePenaltyHard`/`config.easeBonusEasy` — the config fields exist but are dead (`srs_config.dart:16–18`). Harmless today (values identical) but guarantees the next "tune the constant" change silently does nothing.
- **Severity:** Critical (algorithm correctness) · **Effort:** Quick Win.
- **Risk if ignored:** chronically-failed cards keep their inflated ease, so after relearning they jump back to long intervals and fail again — the classic leech spiral SM-2's penalty exists to prevent. Interacts perversely with FR-C1 (easy cards over-punished, failing cards under-punished).
- **Recommendation:** in the `again` branch: `ease = (state.ease + config.easePenaltyAgain).clamp(config.minEase, config.maxEase)` and include it in the `copyWith`; switch `hard`/`easy` to the config constants; **update `qe_sr_engine_test.dart` and `srs_vectors_13_15_test.dart` from the plan's tables, not from current behavior** (vector 3 expects EF 2.5 → 2.3 on lapse — if the current test asserts 2.5, the test is wrong).
- **Benefit:** restores SM-2 semantics; unblocks any future constant tuning.

---

#### FR-C3 · Weak-question cure is impossible for lapse-triggered weakness; manual weak flags are overwritten

- **Where:** `session_state_provider.dart:325–331` computes `isNowWeak = detector.isWeak(...)` and writes it unconditionally (line 375). `WeaknessDetector.isWeak` (`weakness.dart:13`) returns `true` whenever `lapses >= 3` — and `lapses` is a lifetime counter that only ever increments (`srs_engine.dart`). Therefore any question that ever reaches 3 lapses is **permanently weak**: the plan's cure rule (§13.8.2 — 3 consecutive correct answers clear the flag) can never fire for the lapse-triggered class, `cured` is never true for them (no +5 XP), and `comeback_25` is nearly unreachable. Additionally, a **manual** flag set via `toggleWeakFlag()` (`session_state_provider.dart:599–610`, keyboard `F`) is silently overwritten by the detector on the very next answer — §13.8.5 (manual intent persists) is violated.
- **Severity:** Critical (the weak-question loop is the product's §4.3 differentiator; a one-way flag turns "fix your weaknesses" into an ever-growing pile) · **Effort:** Medium.
- **Recommendation:** implement the plan's precedence exactly in the answer path: `if (isCorrect && newSnapshot.consecutiveCorrect >= config.weakCureStreak) newWeak = false; else if (detectorWeak) newWeak = true; else newWeak = wasWeak;` — cure wins over detection, detection wins over carry-over, carry-over preserves manual flags. Set `cured = wasWeak && !newWeak && isCorrect` for the +5 XP. Add fixture tests: (a) lapse-weak question answered correct ×3 → flag cleared, +5 XP on the third; (b) manual flag survives a correct answer that triggers no detection; (c) flag re-sets on a fresh lapse after cure.
- **Benefit:** the weak → drill → cure loop actually closes; Weak Practice stays a focused set instead of a graveyard.

---

### 2.3 HIGH findings

---

#### FR-H1 · CI has never run — workflows target `main`, repository branch is `master`

- **Where:** `.github/workflows/ci.yaml` (`branches: [main]` for push and PR) and `release.yml`; `git status` → `On branch master … origin/master`.
- **What:** every push lands on `master`; the workflow triggers only for `main` (the `workflow_dispatch` added in commit `287be48` exists precisely because someone noticed it never fires). Net effect: **no automated analyze/format/test/coverage/build gate has ever executed** — which is how FR-C1/C2 regressions shipped. Second-order problem: `flutter analyze --fatal-infos` with the current ~135 infos means the pipeline will fail the moment it *is* armed.
- **Severity:** High · **Effort:** Quick Win (branch) + Medium (lint-debt payoff to survive `--fatal-infos`).
- **Recommendation:** change both workflows to `branches: [master, main]`; run the pipeline once manually; then burn down the info/warning list (FR-M4) so the gate holds. Add a branch-protection note to CONTRIBUTING.
- **Benefit:** every subsequent finding in this report becomes regression-protected instead of advisory.

---

#### FR-H2 · Home daily-goal reads a phantom preference key

- **Where:** `home_state_provider.dart:145`: `prefs.getInt('dailyGoalReviews') ?? 20`. `SettingsService` stores the goal under `'daily_goal'` (`settings_service.dart:12`). Nothing anywhere writes `'dailyGoalReviews'`.
- **What:** the Home goal ring and CTA always show `/20` regardless of the user's setting, while the streak engine (via `srsConfigProvider` → `s.dailyGoal`) uses the real value — so Home can show 18/20 "not done" while the streak silently completed at 15, or vice versa. Also an architecture smell: the provider bypasses the typed `SettingsService` facade entirely.
- **Severity:** High (visible trust-breaking inconsistency in the primary loop) · **Effort:** Quick Win.
- **Recommendation:** `final dailyGoal = ref.watch(settingsServiceProvider).dailyGoal;` plus `ref.watch(settingsRevisionProvider)` for reactivity (same pattern as `srsConfigProvider`); delete the raw-prefs access and the unused `intl` import; widget-test Home with a non-default goal.
- **Benefit:** Home, streak engine, and Settings agree on one number from one source.

---

#### FR-H3 · SRS tunable defaults contradict the plan (beyond FR-C1)

- **Where:** `settings_service.dart`: `maxIntervalDays ?? 36500` (plan: 365, UI range 30–730 — 36 500 is "no cap for a century"), `dailyNewLimit ?? 10` (plan 15), `gentleSteps ?? true` (plan: Standard preset default). Settings UI ranges don't contain some defaults, so pickers render unselectable states.
- **What:** individually small, together they change scheduler behavior materially (uncapped intervals defeat §13.6.3's cap semantics; Gentle-by-default halves the learning-step ladder for everyone). Whether intentional product decisions or drift, they are undocumented — the plan still states the old values, violating the project's own plan-first rule.
- **Severity:** High · **Effort:** Quick Win (values) + decision needed (see implementation plan Phase 1 task 1.3: either restore plan defaults or amend the plan §13.1 table — pick one, do not leave the contradiction).
- **Benefit:** deterministic, documented scheduler behavior; Settings UI that can represent its own defaults.

---

#### FR-H4 · `abandon()` triggers the finish-listener → navigation race on leaving a session

- **Where:** `session_state_provider.dart:585–597` — `abandon()` sets `status: finished` without clearing counters; `session_screen.dart:66–74` — a `ref.listen` reacts to `finished && answeredCount > 0` by `pushReplacementNamed(sessionSummary)`. `_confirmClose` (`session_screen.dart:17–45`) awaits `abandon()` then calls `context.pop()`.
- **What:** leaving mid-session after answering ≥ 1 question fires **both** navigations: the listener replaces the session route with the summary while `_confirmClose` pops. Outcome depends on frame ordering — user may land on an unexpected summary, or the pop may remove the freshly-pushed summary, or (worst) pop one route too many. Classic dual-writer navigation.
- **Severity:** High (core-loop UX, intermittent → hard to reproduce in QA) · **Effort:** Quick Win.
- **Recommendation:** make the intent explicit: add a terminal status `abandoned` (or a `wasAbandoned` flag) distinct from `finished`; the listener navigates to summary only on `finished`; `_confirmClose` remains the sole navigator for abandonment. Widget-test: answer 1, leave via dialog → lands on Home, no summary.
- **Benefit:** deterministic exit flow; also gives the summary/abandon paths independent analytics semantics.

---

#### FR-H5 · Daily-goal +30 bonus is only awarded if the session finishes

- **Where:** `session_state_provider.dart:477–527`: `isGoalCrossed` is evaluated only inside the `nextIndex >= updatedQueue.length` (finish) branch; `calculateSessionXp` adds the +30 there. Plan §13.11.2: the crossing bonus is awarded "at the answer that crosses it, **even mid-session**", once per day.
- **What:** a user who crosses the goal at answer 20 of 25 and then leaves (or the app dies) never receives the +30 — and because `wasGoalMetAtStart` will be `true` for every later session today, the bonus is lost for the whole day. The XP a user *sees* on the crossing answer and what is *stored* diverge exactly in the emotionally-salient moment the bonus exists for.
- **Severity:** High (gamification correctness; interacts with FR-H4 abandon path) · **Effort:** Medium.
- **Recommendation:** award +30 transactionally at the crossing answer: `StreakEngine.evaluateGoalAfterReview` already knows the transition — have it return `bool goalNewlyMet` (it did in an earlier iteration; the return was dropped) and, when true, add 30 to `daily_stats.xpEarned`, `xp_total`, and the running session XP inside the same answer transaction. Remove `isDailyGoalCrossedInSession` from the finish-time `calculateSessionXp` call (keep completion +20 and the multiplier there). Update `xp_fixture_test.dart` accordingly.
- **Benefit:** stored XP == experienced XP; abandon no longer eats the day's bonus.

---

#### FR-H6 · 11 of 19 achievements are unreachable dead code

- **Where:** `AchievementEngine` exposes `evaluateStreak`, `evaluateVolumeMetrics`, `evaluateUiInteraction`, `evaluateImport`, `evaluateSessionFinish`. Call-site grep across `lib/`:
  - `evaluateSessionFinish` → session finish ✓ (first_steps, perfect_20, early_bird reachable)
  - `evaluateImport` → import wizard ✓ (first_import, packs_5 reachable)
  - `evaluateStreak` → called **only** inside `StreakEngine` *when its optional `achievementEngine` is non-null* — but the `StreakEngine` used in the answer path is constructed **without** it (`session_state_provider.dart:663`: `StreakEngine(db: db, config: config)`); the fully-wired `streakEngineProvider` (`gamification_providers.dart`) is used only for `evaluateCatchup`, which never calls `evaluateStreak`. → **streak_7/30/100, goal_50: dead.**
  - `evaluateVolumeMetrics` → **zero call sites** → reviews_100/1000/10000, xp_10000, mastered_50/500, comeback_25: dead.
  - `evaluateUiInteraction` → **zero call sites** → explorer: dead.
- **Severity:** High (more than half the achievement catalog can never unlock; a user with a 30-day streak sees "Streak 7" locked forever — worse than not having achievements) · **Effort:** Medium.
- **Recommendation:** (1) replace the ad-hoc `StreakEngine` construction in `sessionStateProvider` with `ref.watch(streakEngineProvider)` (this is also a DRY fix — the provider family currently hand-builds four collaborators that providers already exist for); (2) call `evaluateVolumeMetrics` at session finish (lifetime reviews from `daily_stats` sum, xp from `xp_total`, mastered count via existing DAO, weak-cures via a small counter in `app_meta` incremented on cure — depends on FR-C3); (3) call `evaluateUiInteraction('search'|'browser'|'stats')` from the three screens' `initState`/build-once hooks; (4) fixture test asserting every catalog code has at least one live trigger path (a test that greps the wiring table, so future additions can't silently orphan).
- **Benefit:** the entire motivation layer starts functioning; removes a class of "provider exists but hand-rolled instance used instead" bugs.

---

### 2.4 MEDIUM findings

| ID | Finding | Where | Effort | Risk / Recommendation |
|---|---|---|---|---|
| **FR-M1** | Custom-practice fallback bypasses the daily-new limit: if scope has no seen cards and no remaining allowance, DAO step 3 serves *any* cards incl. fresh (`learning_dao.dart:227–241`); `includeNew: true` ignores the limit entirely (`:200`). Defensible UX ("practice this chapter" on a fresh pack must not be empty) but undocumented and it also front-loads `wasNew` counting inconsistencies. | learning_dao | Quick Win | Decide + document: either treat explicit chapter practice as exempt (amend plan §13.13 with the fallback rule) or cap fallback at `remainingNew`. Add a test either way. |
| **FR-M2** | `sessionStateProvider` hand-constructs `SessionQueueBuilder`, `QeSREngine`, `GradeDeriver`, `StreakEngine` inline instead of using/creating providers; `QeSREngine` is built without `useGentleSteps` wiring — **`gentleStepsProvider` exists but is dead**, so the Gentle/Standard setting has no effect. | session_state_provider.dart:656–676 | Quick Win | Introduce `srsEngineProvider`/`queueBuilderProvider` (or at minimum pass `useGentleSteps: ref.watch(gentleStepsProvider)`); reuse `streakEngineProvider` (overlaps FR-H6). Test: gentle toggle changes step ladder. |
| **FR-M3** | `session_state_provider.dart` is 676 lines; `answer()` alone ~320 lines mixing grading, weakness, XP, persistence, queue mutation, achievements, navigation state. Violates the project's own 400-line file / 40-line function caps; it is the highest-churn, highest-bug-density file in the repo (all three Criticals live here or are consumed here). | learning/presentation/providers | Large | Extract a pure-ish `AnswerProcessor` domain service (inputs: snapshots, config, clock; output: an `AnswerOutcome` record of new state, xp, weakness, log entry) and a data-layer `SessionWriter` for the transaction. Controller shrinks to orchestration. Do this **after** C1–C3 land (don't refactor and fix simultaneously). |
| **FR-M4** | Analyzer debt: 10 warnings + ~135 infos. Notables: dead empty-state branch `false ? … : …` (`home_screen.dart:52` — the "No Packs Yet" UI can never render), 5 unused imports, `settings_screen.dart:25` mutates `settingsRevisionProvider.notifier.state` from a widget (protected-member violation — add an `bump()` method or use `update()`), `notification_engine.dart:102` untyped list. CI's `--fatal-infos` will fail until this is zero (FR-H1 dependency). | repo-wide | Medium | `dart fix --apply`, then manual pass. Wire the Home empty state to a real `packCount == 0` condition (the provider already loads packs — or drop the branch and keep the Library CTA as the single entry). |
| **FR-M5** | Session resume parses `queueJson` by string-stripping brackets and splitting on commas (`session_state_provider.dart:163–170`) instead of `jsonDecode`. Works for the current int-array format; breaks the moment the payload evolves; already inconsistent with the writer which builds JSON via interpolation. | session_state_provider | Quick Win | `(jsonDecode(row.queueJson) as List).cast<int>()` + `jsonEncode` on write. |
| **FR-M6** | Weak-practice ordering is `lapses DESC` only (`learning_dao.dart:87`); plan §13.8.4 orders by recent-accuracy ASC, then lapses DESC, then least-recently-reviewed. Recency tiebreak was present earlier and lost. | learning_dao | Quick Win | Add `OrderingTerm.asc(reviewStates.lastReviewedAt)` as secondary; accuracy-window ordering optional (needs subquery — acceptable to defer with a comment). |
| **FR-M7** | Undocumented features shipped past the plan: single-run mode (`disableSrsRepeats`), full Q&A review summary with filters (445-line summary screen), per-answer response tracking (`QuestionReviewItem`), real-time chapter stats, 5 UI locales, session metric chips. All *good* features — but the plan-first contract (§24.10) says the plan is updated first; today the plan says "en only" while the app ships ar/de/es/ru, etc. | docs vs code | Medium | Retro-amend `qeEdu_initial_plan.md` (changelog entry v1.4.0) describing each shipped feature and its decisions (esp. single-run: grades SRS normally but suppresses in-session repeats — worth stating explicitly since it changes §13.6.2 behavior when enabled). |
| **FR-M8** | `beforeOpen` auto-heal runs an `INSERT … SELECT` over all questions on **every** app start (`qe_database.dart:75–82`). Correct and idempotent, but at 50k questions it's an avoidable full-scan write attempt each launch; also it papers over whatever import bug orphaned states (worth a log line when it actually inserts >0). | qe_database | Quick Win | Guard with a cheap `SELECT EXISTS` first; log heal count via debugPrint/QeLog when non-zero. |
| **FR-M9** | No logging facade: plan §10.7's `QeLog` (ring buffer surfaced in a fatal screen) was never built; `logger` package is declared in pubspec but unused; error paths use `debugPrint` (silent in release). S-90 fatal screen also absent — bootstrap failure = blank screen. | core/logging (missing) | Medium | Minimal `QeLog` (200-entry ring, debugPrint sink in debug) + wrap `main()`'s zone handler to store; add a bare-bones fatal error screen with "copy details". Drop the `logger` dep or actually use it. |
| **FR-M10** | `patrol_test/test_bundle.dart` references `../integration_test/screenshot_tabs_test.dart` which doesn't exist; the file is excluded from analysis/format (commit `0d535f8`) rather than fixed — dead scaffold in the repo. | patrol_test/ | Quick Win | Delete the stale bundle (patrol regenerates it) or fix the reference; remove the exclusion. |
| **FR-M11** | Stats retention (`getRetention`) and several dashboards load `review_log` rows into Dart and filter/aggregate in memory (`stats_repository.dart:198+` fetches rows then counts). Fine at current volumes; at the plan's 500k-log target this becomes the slowest screen. | stats_repository | Medium | Convert the hot metrics (ST-3, ST-10, ST-11) to SQL aggregates (`selectOnly` + count/filter or `customSelect`); keep formulas identical; add a generated-corpus perf test using `tool/generate_corpus.dart`. |

### 2.5 LOW findings

| ID | Finding | Recommendation |
|---|---|---|
| FR-L1 | `SrsConfig.easePenaltyAgain/Hard/easeBonusEasy` fields dead (literals used) — folded into FR-C2's fix. | Use config constants. |
| FR-L2 | `review_kind='learning'` never emitted; learning-phase answers in daily mode log as `scheduled`. Stats unaffected today (ST-3 filters mature review-state), but the log is less analyzable than designed. | Emit `learning` when `stateBefore ∈ {fresh, learning, relearning}`. |
| FR-L3 | `getDueCount` counts `srsState IN ('learning','review')` — excludes `relearning`; Home "Due now" undercounts items in relearning while the queue builder includes them. | Add `'relearning'` to the IN-list. |
| FR-L4 | Achievements screen is a vertical list (design mockups showed a badge grid); cosmetic divergence from the adopted v2 design. | Optional grid layout pass. |
| FR-L5 | iOS/macOS/Linux never built in CI (Android+Windows only); plan targets best-effort compile-clean. | Add a macOS build job (also covers iOS toolchain syntax) if runner budget allows. |
| FR-L6 | `session_screen` metric chips use six hardcoded hex colors for the Learned/To-Repeat chips, bypassing `QeColors` (`session_screen.dart:163–185`) — the only remaining raw-hex island after the theme sweep. | Route through `qeColors.qeSuccess/qeWarning` with alpha containers. |
| FR-L7 | `settings_screen` numeric pickers use deprecated `Radio.groupValue/onChanged` (deprecation infos) — will break on a future Flutter major. | Migrate to `RadioGroup` wrapper. |
| FR-L8 | `docs/qeEdu_initial_plan.md` is 215 KB in one file; tracker at top mitigates, but section anchors drift as content is inserted. | Optional: split tracker into its own file at the next amendment. |

### 2.6 Area-by-area assessment (condensed)

| Area | State | Notes |
|---|---|---|
| Architecture / folders / dependency direction | **Strong** | Feature-first `data/domain/presentation` held throughout; domain stays Flutter-free; core never imports features; the one inversion (session provider hand-building engines) is FR-M2. |
| Riverpod usage | Good with lapses | Providers + family/autoDispose used correctly; `ref.listen` for navigation; lapses: hand-built collaborators (FR-M2/H6), widget-side `.state` mutation (FR-M4). |
| Database (Drift) | **Strong** | v4 additive migrations, FTS5 external-content + triggers, WAL, FK pragmas, auto-heal (FR-M8), schema smoke test. Missing: drift schema-dump regression files (verifier was abandoned due to FTS5 — acceptable, documented). |
| SRS engine | Good structure, **broken constants** | Pure, Clock-free (takes `now`), deterministic fuzz; FR-C1/C2/H3 are configuration/regression issues, not design issues. |
| Import (CSV) | **Strong** | QE-CSV/1+2, chapter intros, delta/conflict flow, isolate parse, paste-mode, drag-drop, formula-injection hygiene on export, per-code validator tests, sample-pack regression test. Redesign for scale in Phase 3 below. |
| Statistics | Good | All metric screens live; FR-M11 scaling caveat; heatmap hole-fix verified. |
| Gamification | Engine good, **wiring broken** | XP unified (C2 ✓); achievements majority-dead (FR-H6); goal bonus timing (FR-H5). |
| Notifications | Good | Pure planner + tests; inexact scheduling; Clock-injected; reschedule hooks on lifecycle. |
| Offline | **Excellent** | Zero network calls anywhere in `lib/` (fonts bundled, url_launcher hands off externally). |
| Navigation | Good | go_router + refresh-listenable (router no longer rebuilt on state change — commit `ec2c94b` fixed the GlobalKey collision properly); FR-H4 is a screen-level race, not a router defect. |
| Theme / design system | **Strong** | v2 Deep Titanium tokens consistently applied; single raw-hex island (FR-L6); both themes hand-authored; goldens updated. |
| Accessibility | Fair | Semantics on option tiles/keyboard shortcuts/`accessibility_test.dart` exist; no full TalkBack/contrast audit evidence for the *new* v2 palette (cyan-on-dark passes; light-derived values chosen for AA but unverified by tooling). |
| Localization | Ahead of plan | 5 locales incl. RTL (ar); extraction tooling in `tool/`; plan not updated (FR-M7); no pseudo-locale overflow test. |
| Testing | Good breadth | 110 tests: engine vectors, fixtures, widget, golden, integration scaffold, coverage gate — but unexecuted in CI (FR-H1) and the engine tests must be re-derived from the plan after FR-C2. |
| Security | Good | No dynamic code, no network, CSV treated as data, export formula-prefix hygiene; backup restore path has revert-on-failure. |
| Documentation | **Excellent** | Plan, algorithm.md, pack_format.md, ai_pack_prompt.md, performance.md, audit trail — rare for a project this size; drift issue is FR-M7. |
| Technical debt | Moderate, concentrated | Debt clusters in one file (session provider) + settings defaults + analyzer noise; the rest of the codebase is clean. |

---

## 3. PHASE 3 — Question Import System redesign

### 3.1 Context

The current importer (CSV → isolate parse → validate → single write transaction) is correct and well-tested, but it is **file-shaped, not data-shaped**: one-shot, all-or-nothing, no persistent import history, no resumability, no media, and every future source (AI output, JSON, API, collaborative editing) would need its own parallel path. At the stated target (100k+ questions, cloud sync, collaborative editing), the import boundary becomes the system's central data-ingestion API — it should be designed as one.

### 3.2 🥇 Option 1 — Database-first Import Pipeline (RECOMMENDED)

**Core idea:** imports are *data*, not events. Every import becomes a persistent, inspectable, resumable database entity moving through explicit states. Parsers are thin adapters that normalize any source into staging tables; all validation, diffing, committing, and rollback operate on the database — never on files.

**Architecture**

```
source adapters (CSV v1/v2 · JSON · AI-paste · future API)      ← thin, per-format
        │  normalize → canonical StagedQuestion records
        ▼
STAGING LAYER (new tables)
  import_batches(id, source_type, source_name, pack_uid, state, created_at,
                 totals_json, error_summary)      state: staged→validated→previewed→committing→committed│failed│cancelled
  staged_questions(batch_id, row_no, canonical_json, content_hash, validation_json, action)  action: add│update│remove│unchanged│skip
        │  ValidationService (pure, reuses today's FindingCode catalog)
        │  DiffService (hash-join staged ↔ questions per pack_uid)
        ▼
COMMIT LAYER
  chunked transactions (500 rows) flipping staged→live, batch.state tracks cursor
  → resumable after crash: re-open batch, continue from last committed chunk
  → rollback: batches are the undo log (committed batch stores reverse-delta)
        ▼
LIVE TABLES (existing packs/topics/questions/… unchanged)
  + attachments(id, question_id, kind[image|audio|pdf], blob/path, hash)   ← media-ready
  + question_revisions(question_id, rev, content_json, source_batch_id)    ← versioning
```

**How it satisfies each required dimension**

- **Workflow:** wizard becomes a *viewer* over `import_batches` — pick source → adapter stages → validation report reads `validation_json` → preview reads the diff `action` column → commit. The UI can be closed at any step and reopened; state lives in the DB.
- **Validation pipeline:** unchanged pure validator (`FindingCode` catalog is reused verbatim) but findings persist per staged row → filterable, exportable, re-checkable after edits.
- **Duplicate detection:** content-hash column on both staged and live questions (already exists live: `content_hash`); hash-join gives add/update/unchanged in SQL, cross-pack duplicate report is one GROUP BY.
- **Conflict resolution / versioning / incremental updates:** per-row `action` is editable in the preview (bulk-editing = UPDATE on staging); pack `version` + `question_revisions` capture history; re-imports are naturally incremental (unchanged rows short-circuit by hash).
- **Rollback / error recovery / resume:** batch states + chunk cursor make every failure mode explicit; "undo this import" = apply reverse-delta of a committed batch; a crash mid-commit resumes or rolls back deterministically on next open.
- **Logging:** batch rows *are* the audit log (who/what/when/how many/what failed).
- **Performance / scalability:** staging inserts are append-only and chunked off the UI isolate; commit is chunked; 100k-row imports become bounded-memory streaming (adapter reads file in slices → staging), which the current in-memory `ParsedPack` cannot do.
- **Offline:** all local, no change to OFF-1.
- **Cloud-sync readiness:** this is the decisive advantage — a future sync engine is *another adapter* writing staged rows from the server plus an uploader reading committed batches. Add ULID ids + `updated_at`/tombstones on live tables when sync arrives; the pipeline itself needs no rework. Same for a web app (server runs identical staging semantics) and collaborative editing (edits = single-row batches with review states).
- **Media/attachments:** adapter stages attachment refs; commit copies bytes into `attachments` (or app-dir files with hash names) — `.qepack` zip support slots in as one more adapter.
- **AI questions / AI validation:** the existing AI-paste screen becomes an adapter; an optional AI-validation step is just another writer of `validation_json` on staged rows before commit.

**Trade-offs:** +2 tables and a state machine; slightly more code than today for the simple happy path; migration effort (below). All acceptable at the stated scale.

### 3.3 🥈 Option 2 — Enhanced in-memory ETL (evolve the current design)

Keep `ParsedPack` in memory; add: chunked streaming parse, a serialized "checkpoint" file for resume, an in-memory diff editor, and an undo journal file per import. **Pros:** smallest delta from today; no schema change. **Cons:** resume/rollback via ad-hoc files reinvents (badly) what SQLite already guarantees; memory-bound at 100k rows; every future source still needs bespoke plumbing; sync-readiness ~zero; bulk-editing an in-memory structure duplicates staging-table semantics without their durability. Reasonable only if the scale ambitions are dropped.

### 3.4 🥉 Option 3 — File-based pack repository (packs stay files; DB is an index)

Packs live as canonical files (CSV/zip) in an app-managed library folder; the DB holds only an index + learning state keyed by `question_uid`; "import" = copy file + reindex. **Pros:** trivially syncable as blobs (Drive/Dropbox-style); human-inspectable; simple mental model. **Cons:** two sources of truth (file vs index) with all the drift bugs that implies; per-question operations (edit, revision history, partial update, collaborative merge) are terrible on flat files; FTS/statistics still need full DB mirroring, so you pay for both models; media in zips complicates diffing. Fits a "dumb pack manager", not a learning platform.

### 3.5 Comparison matrix

| Dimension | 🥇 DB-first pipeline | 🥈 Enhanced ETL | 🥉 File repository |
|---|---|---|---|
| Correctness under crash (resume/rollback) | ●●● (transactional states) | ●○ (checkpoint files) | ●● (files atomic, index rebuilds) |
| 100k-question scalability | ●●● streaming, bounded memory | ● memory-bound | ●● (reindex slow) |
| Duplicate/diff/conflict power | ●●● SQL over staging | ●● in-memory | ● file-level only |
| Media & attachments | ●●● first-class table | ● bolt-on | ●● in-zip, hard to diff |
| Bulk editing / partial import | ●●● UPDATE staging | ●● | ○ |
| Cloud sync / API / web readiness | ●●● adapters + batches | ○ | ●● blob sync only |
| Collaborative editing path | ●● (revisions + batches) | ○ | ○ |
| Implementation effort from today | Medium-Large | Small | Medium |
| Reuse of existing code | Validator, FindingCodes, adapters wrap current parser | ~all | parser + new indexer |
| Long-term maintainability | ●●● one pipeline for every source | ● N bespoke paths | ●● dual-truth risk |

### 3.6 Recommendation & migration strategy

**Adopt Option 1.** It is the only design where the roadmap's endgame (cloud sync, web, collaboration, AI generation at volume) consists of *adding adapters* rather than re-architecting, and it converts today's weakest guarantees (resume, rollback, audit) into properties of the schema. The current, well-tested parser/validator survives intact as the CSV adapter + validation service — this is an extension, not a rewrite.

**Migration (no big-bang; each phase ships green):**
1. **IMP-1 Schema:** add `import_batches`, `staged_questions` (+ indexes) as migration v5; no behavior change.
2. **IMP-2 Staging write:** current parser output written into staging instead of held in `ParsedPack`; wizard reads validation/preview from staging. Same UX.
3. **IMP-3 Chunked commit + resume:** replace the single write transaction with chunked commit tracked on the batch; add "resume interrupted import" entry when an open batch exists.
4. **IMP-4 Undo:** store reverse-delta on commit; "Undo import" action on pack detail (single-level, most-recent batch).
5. **IMP-5 Adapter seam:** formalize `ImportSourceAdapter` interface; port CSV-file, CSV-paste, and AI-paste to it; delete bespoke paths.
6. **IMP-6 Attachments + revisions tables** (dormant until media/editing features land) — schema now, features later.

Detailed tasks with acceptance criteria: implementation plan, Phase 4.

---

## 4. PHASE 4 — Fifty new feature proposals

Not present in `qeEdu_initial_plan.md` (incl. its Phase 9 list) — Phase-9 items (mock exam, media packs, editor, FSRS, sync, registry, web, Anki import, TTS, multi-profile, dashboards, widgets, locales, semantic search) are **excluded** here as already planned. Columns: **Cx** complexity (S/M/L/XL) · **Pri** (P1 highest) · **Phase** = suggested implementation wave (A = post-fix polish, B = differentiation, C = platform/AI, D = ecosystem).

### A. Adaptive learning & intelligence
| # | Feature | Description & user value | Business value | Cx | Pri | Phase | Expansion |
|---|---|---|---|---|---|---|---|
| 1 | Weak-topic prediction | Per-topic risk score from rolling accuracy trend + lapse velocity; surfaces "topics likely to fail next" before they fail. Data already in review_log/topics. | Differentiator vs dumb-deck apps | M | P1 | B | feeds #4, #22 |
| 2 | Exam-readiness forecast | Given an exam date, project mastery coverage at date from current velocity (ST-11) and retention (ST-3); traffic-light per pack. | The single question every candidate asks | M | P1 | B | per-topic drill plans |
| 3 | Adaptive session composer | Session mix (new/due/weak ratios) auto-tuned from recent accuracy instead of fixed percentages; bounded by user settings. | Better outcomes, no user effort | M | P2 | B | full bandit optimization |
| 4 | Personal difficulty calibration | Track per-user difficulty offsets vs authored difficulty; re-rank "hard for *you*". | Data moat per user | M | P2 | B | pack-level crowd calibration |
| 5 | Optimal-time coach | Learn user's best-performing hour from log accuracy-by-hour; suggest reminder time accordingly. | Sticky habit | S | P3 | B | circadian session sizing |
| 6 | Forgetting-curve visualizer | Per-question/topic projected retention curve chart; tap "review now" to reset. | Makes SRS tangible → trust | M | P3 | B | interactive what-if |
| 7 | Interleaving optimizer | Extend §13.10.2 to similarity-aware interleaving (same-tag adjacency penalty). | Learning-science edge | M | P3 | C | embedding-based (post-semantic-search) |
| 8 | Confusion-pair detection | Detect option pairs frequently confused (chosen-wrong distribution per question); drill contrasting pairs together. | Unique insight from MCQ data | L | P2 | C | AI-generated contrast questions |

### B. AI-powered (local-first, opt-in network)
| # | Feature | Description | Value | Cx | Pri | Phase | Expansion |
|---|---|---|---|---|---|---|---|
| 9 | AI explanation-on-demand | "Explain differently" button: builds a copy-paste prompt (offline) or calls a user-configured API key (opt-in) to re-explain a missed question. | Turns wrong answers into lessons | M | P1 | C | inline tutor thread |
| 10 | AI question validator | Second-pass prompt/API that audits an imported pack for wrong keys, ambiguous stems, duplicate concepts; writes findings into the (Phase-3) staging validation layer. | Pack quality at scale | M | P2 | C | auto-fix suggestions |
| 11 | AI distractor upgrader | Regenerate weak distractors (ones nobody ever picks — detectable from logs) via prompt. | Keeps old packs sharp | M | P3 | C | — |
| 12 | AI syllabus mapper | Paste an official exam syllabus; AI maps pack topics to syllabus clauses, showing coverage gaps. | Directly answers "am I covered?" | L | P2 | C | auto-generate gap packs |
| 13 | OCR pack capture | Photograph a printed question bank page; on-device OCR (ML Kit) → staged questions for review. | Unlocks paper-only material | L | P2 | C | batch scanning |
| 14 | PDF chapter extractor | Local PDF text extraction feeding the existing AI-prompt flow with per-chapter text pre-split. | Removes the copy-paste friction | M | P2 | C | figures via OCR |
| 15 | Voice review mode | TTS reads stem+options; user answers by voice (A/B/C/D) via on-device speech recognition; hands-free commute study. | New study context | L | P3 | C | full voice assistant |
| 16 | AI study-plan generator | Given exam date + hours/week, emit a week-by-week plan (packs/chapters per week) as in-app planner entries (#20). | Onboarding wow | M | P2 | C | plan auto-repair when behind |

### C. Study planning & certification management
| # | Feature | Description | Value | Cx | Pri | Phase | Expansion |
|---|---|---|---|---|---|---|---|
| 17 | Certification profiles | First-class "Certification" entity grouping packs, exam date, target score, status (preparing/scheduled/passed); multi-cert dashboard. | Matches users' real mental model | M | P1 | B | renewal reminders (#19) |
| 18 | Exam-day countdown & taper | Countdown widget + automatic "taper mode" final week (review-only, no new). | Reduces exam-week anxiety | S | P1 | B | — |
| 19 | Recert/renewal tracker | Certifications expire (CSWIP 5-year, NACE 3-year): store attained certs + expiry; notify at 6/3/1 months. | Retention loop for *past* users — brings them back | S | P2 | B | document vault (#43) |
| 20 | Study planner calendar | Weekly planner: assign chapters/packs to days; done-state syncs with actual sessions; ICS export. | Structure for long campaigns | L | P2 | B | AI-filled (#16) |
| 21 | Vacation mode | Explicit pause: freezes streak, reschedules due-pileup across N return days instead of one avalanche. | Prevents post-break churn | M | P2 | B | auto-detect via inactivity |
| 22 | Pre-exam weak sweep | One-tap "final sweep" building a session of every weak + every never-mastered item in a certification, ordered by predicted risk (#1). | The last-48-hours ritual | S | P1 | B | printable sheet (#28) |

### D. Content & knowledge tools
| # | Feature | Description | Value | Cx | Pri | Phase | Expansion |
|---|---|---|---|---|---|---|---|
| 23 | Per-question notes | Personal note field on any question (shown on reveal); searchable. | Externalizes mnemonics | S | P1 | A | sync/export with pack |
| 24 | Bookmarks & collections | Star questions into named collections ("Formulas", "Tricky clauses"); practice a collection. | Lightweight curation | S | P1 | A | share collection as pack |
| 25 | Flashcard companion mode | Optional cloze/flashcard rendering for collections (front=stem, back=answer+explanation) for quick flip-review — *separate from* graded SRS sessions. | Casual review mode | M | P3 | B | print/export |
| 26 | Engineering notebook | Markdown scratch-pages per certification (formulas, sketches); linkable from question notes. | Keeps everything in one app | L | P3 | C | drawing layer |
| 27 | Reference library | Bundled quick-reference tables (weld symbols, NDT method comparison, unit conversions) as static searchable pages; community-extensible via a reference-pack format. | Daily-utility beyond study | M | P2 | B | pack-linked deep refs |
| 28 | Printable summaries | Export chapter intro + key points + weak questions to a print-ready PDF cheat-sheet. | Bridges to paper studiers | M | P3 | B | — |
| 29 | Question feedback flags | "Report issue" on a question (wrong key/typo/outdated) stored locally + exportable to pack author as CSV. | Quality loop for the pack ecosystem | S | P2 | A | registry-integrated (post-F9-6) |
| 30 | Engineering calculators | Port the qc_tools calculator suite (heat input, preheat, CEV…) as an optional module — the original ecosystem link, now as *content*. | Cross-sell both audiences | L | P3 | D | context links from questions |

### E. Gamification & motivation (beyond current XP/streaks)
| # | Feature | Description | Value | Cx | Pri | Phase | Expansion |
|---|---|---|---|---|---|---|---|
| 31 | Daily quests | Rotating micro-goals ("cure 2 weak", "90% accuracy over 10") with small XP; generated from the user's own data. | Variety within the loop | M | P2 | B | quest chains |
| 32 | Season recap ("Wrapped") | Monthly/quarterly auto-generated recap card (reviews, best streak, most-improved topic) — shareable image, no network. | Organic marketing | M | P3 | B | year recap |
| 33 | Personal records board | Fastest perfect session, longest streak, best week — records with dates. | Self-competition (fits no-social stance) | S | P3 | A | — |
| 34 | Streak milestones ceremony | Visual streak "chapters" (7/30/100/365) with distinct flame styles on the badge. | Cheap delight | S | P3 | A | — |
| 35 | Focus mode | Session option hiding all counters/chips — just the question; for anxious test-takers. | Accessibility of attention | S | P3 | A | — |
| 36 | Optional local leaderboard vs self | "You vs last month" comparative dashboard (explicitly not social). | Progress salience | S | P3 | B | opt-in cloud boards (post-sync) |

### F. Analytics & insight
| # | Feature | Description | Value | Cx | Pri | Phase | Expansion |
|---|---|---|---|---|---|---|---|
| 37 | Session replay/history browser | Browse past sessions (list exists in DB) with per-session Q&A review (summary screen already built — just needs a history entry point). | Near-free feature: data + UI exist | S | P1 | A | export session PDF |
| 38 | Time-of-day performance heatmap | Accuracy by hour×weekday grid from review_log. | Self-knowledge | S | P3 | B | feeds #5 |
| 39 | Response-time analytics | Distribution of response times per topic; flags "slow but correct" topics (fragile knowledge) distinct from weak. | Second dimension beyond accuracy | M | P2 | B | feeds grading calibration |
| 40 | Learning-debt indicator | Projected due-load curve 30 days ahead with "debt" warning when intake outpaces sustainable review capacity. | Prevents the classic SRS death spiral | M | P2 | B | auto-throttle new intake |
| 41 | Pack quality analytics | Per-pack: never-correct questions, never-wrong (too easy), dead distractors — author-facing report. | Feeds #10/#11/#29 | M | P3 | C | — |

### G. Platform, data & ecosystem
| # | Feature | Description | Value | Cx | Pri | Phase | Expansion |
|---|---|---|---|---|---|---|---|
| 42 | Auto-backup rotation | Scheduled local backups (keep last N) to a user-chosen folder; restore picker shows dates/sizes. | Data-loss insurance without cloud | S | P1 | A | cloud target later |
| 43 | Certificate document vault | Attach PDFs/photos of attained certificates to certification profiles (#17); expiry parsed to feed #19. | One-app career record | M | P3 | C | export CV summary |
| 44 | Deep OS integration | Android app-shortcuts ("Daily session", "Weak practice"), Windows jump-list equivalents. | Friction removal | S | P2 | A | wearable glance |
| 45 | Import from URL/QR | Trainer shows a QR encoding a pack URL/file; students import by scanning (download only on explicit user action, satisfying OFF-1's user-initiated exception). | Classroom distribution killer-feature | M | P2 | C | registry integration |
| 46 | Pack diff viewer | Before re-import commit, human-readable side-by-side of changed questions (uses Phase-3 staging diff). | Trainer trust in updates | M | P2 | C | — |
| 47 | Multi-device conflict prep | ULIDs + updated_at + tombstones on live tables (schema-only groundwork for F9-5 sync, per Phase-3 design). | De-risks the future sync epic | M | P3 | D | full sync engine |
| 48 | Kiosk/classroom mode | Locked single-pack practice mode for shared training-center tablets (PIN-exit). | B2B opening | M | P3 | D | trainer dashboard tie-in |
| 49 | Accessibility pack: dyslexia mode | Toggle: increased letter-spacing, optional OpenDyslexic-style rendering, longer default thresholds (ties to FR-C1's invariant). | Inclusion + differentiation | M | P3 | B | — |
| 50 | Home-screen semantic search bar | Search from Home across questions *and* notes *and* references with recent-queries — powered by existing FTS, one unified entry. | Makes the app the lookup tool on-site | S | P2 | A | semantic upgrade (F9-14) |

**Top-5 by value/effort:** #37 session history (S, data exists) · #23 notes (S) · #24 bookmarks (S) · #42 auto-backup (S) · #17 certification profiles (M, unlocks #2/#18/#19/#22).

---

## 5. PHASE 5 — Roadmap review (qeEdu_initial_plan.md)

**State:** M0–M30 complete; Phase 5a corrections done; Phase 8.5 (M31–M38) largely implemented (schema v4, QE-CSV/2, chapter detail, AI prompt screen verified in code — tracker likely needs check-off); Phase 9 remains future.

| Issue | Detail | Action |
|---|---|---|
| **Missing: regression-hardening phase** | Nothing in the roadmap owns "keep the fixed things fixed" — exactly how FR-C1/C2 recurred. | Insert **Phase 10: Stabilization** (this audit's fixes + CI arming + plan-derived invariant tests) as the immediate next phase — before any Phase 9 item. |
| **Missing: import evolution** | Phase 9's F9-2/F9-6 assume media & registry but no milestone covers the import architecture they require. | Insert **Phase 11: Import Pipeline v2** (Phase-3 design, tasks IMP-1…6). |
| **Missing dependency declarations** | F9-5 (sync) silently depends on ID/tombstone groundwork; F9-2 (media) on attachments storage — both delivered by Phase 11. | Mark F9-2, F9-5, F9-6 as blocked-by Phase 11 in the tracker. |
| **Incorrect priority** | F9-13 (locales) is listed future but 5 locales already shipped — mark done/superseded. F9-9 (TTS) rises in value if #15 voice mode is pursued. | Re-status F9-13; note F9-9 linkage. |
| **Suggested reordering (Phase 9)** | Value-first order for this product: F9-1 Mock Exam (top user ask, low risk) → F9-2 media packs (after Phase 11) → F9-3 editor (staging tables make it cheap) → F9-12 widgets → F9-4 FSRS → F9-6 registry → F9-5 sync → F9-7 web → remainder. | Adopt order in tracker. |
| **Suggested removals** | None — but F9-8 (Anki converter) should stay explicitly out-of-app (separate repo) to protect scope. | Annotate. |
| **Additions** | New-feature waves A–D from Phase 4 above, inserted as Phases 12–13 candidates after stabilization; certification profiles (#17) deserves milestone status (it reshapes IA). | Tracker updated via implementation plan. |
| **Doc hygiene** | Tracker check-state for M31–M38 lags code; shipped-but-undocumented features (FR-M7) need a v1.4.0 amendment. | Task in implementation plan Phase 5. |

The updated actionable roadmap is generated as `qeEdu_fable_implementation_plan.md` (Phases 1–6 there = the concrete execution order).

---

## 6. PHASE 7 — Final scoring

| Dimension | Score /10 | Rationale (evidence-based) |
|---|---|---|
| Architecture | **8.5** | Feature-first layering held under heavy iteration; pure domain; DI throughout; one inversion (FR-M2). |
| Maintainability | **7** | Excellent docs & conventions; dragged down by the 676-line session provider (FR-M3) and analyzer noise (FR-M4). |
| Scalability | **7** | Indexed DB, paging, FTS good; in-memory import (Phase 3) and Dart-side stats aggregation (FR-M11) are the 100k-scale gaps. |
| Code quality | **7** | Idiomatic, typed, zero TODOs, zero raw now(); regressions show review-gap not skill-gap; lint debt open. |
| Performance | **7.5** | Isolate parsing, WAL, chunked writes, budgets doc; unverified on 50k corpus recently; auto-heal scan (FR-M8). |
| Database | **8.5** | Clean v1→v4 additive migrations, FTS5+triggers, auto-heal, cascade fix; missing dump-based migration regression tests (accepted FTS5 limitation). |
| UI | **8** | v2 design system consistently tokenized; goldens; one raw-hex island (FR-L6). |
| UX | **7** | Strong daily loop, review summary, resume; abandon race (FR-H4) and Home-goal mismatch (FR-H2) are visible warts. |
| Accessibility | **6.5** | Semantics, shortcuts, a11y test exist; no verified TalkBack/contrast audit for the new palette; dyslexia/large-font sweeps unproven. |
| Testing | **7.5** | 110 tests across all layers + engine-coverage gate; two flaws: CI never executed them (FR-H1), and engine tests must re-derive from plan post-FR-C2. |
| Documentation | **9** | Plan + algorithm + pack format + AI prompt + perf + audits; drift (FR-M7) is the only deduction. |
| Security | **8** | No network, no dynamic code, injection-hygiene on export, safe restore; no threat-model doc. |
| Offline support | **9.5** | Genuinely everything offline incl. fonts; the only network is user-initiated external links. |
| Future readiness | **7** | Clock/adapters/pure engines age well; import (file-shaped) and missing sync groundwork hold it back — both addressed by Phase 3 plan. |
| Feature completeness | **8** | Full plan through Phase 8.5 + extras (locales, review summary, single-run); achievements half-dead (FR-H6) prevents higher. |
| **Overall production readiness** | **6.5** | Gap = the Critical/High list, all sharply defined. Post-Phase-1-fixes projection: **8+**. |

### Top 20 strengths
1. Pure, deterministic SRS engine (Clock-free, seeded fuzz) — testable to the vector level
2. Zero raw `DateTime.now()` in lib — full Clock injection achieved
3. Feature-first architecture survived months of AI-driven iteration intact
4. Transactional answer write path (states+stats+log+session in one tx)
5. Drift schema with clean additive v1→v4 migrations and auto-heal
6. FTS5 external-content search with trigger sync
7. QE-CSV/1+2 spec + validator with per-code tests and sample-pack regression test
8. Import wizard: isolate parsing, paste mode, drag-drop, conflict flow
9. Logical-day (04:00) time model applied consistently everywhere
10. Offline purity — no network calls at all
11. Five UI locales including RTL Arabic, with extraction tooling
12. v2 Deep Titanium design system fully tokenized; theme-swept codebase
13. Session resume + stale auto-abandon
14. Q&A review summary with filtering — genuine learning value
15. Backup/restore with revert-on-failure
16. Pure NotificationPlanner with unit-tested eligibility/copy
17. Engine 100%-coverage gate script wired into (dormant) CI
18. 110-test suite spanning unit/widget/golden/integration
19. Documentation culture: plan-as-contract + algorithm/pack-format docs
20. XP single-write-path (answer → daily_stats + xp_total + session, one authority)

### Top 20 weaknesses
1. FR-C1 inverted grading thresholds (SRS calibration destroyed by defaults)
2. FR-C2 lapse ease-penalty dropped (regression)
3. FR-C3 permanent weak flags; cure/manual rules violated
4. FR-H1 CI never runs (wrong branch) — root enabler of all regressions
5. FR-H6 11/19 achievements unreachable
6. FR-H2 Home goal reads phantom pref key
7. FR-H4 abandon/finish navigation race
8. FR-H5 goal +30 lost unless session finishes
9. FR-H3 undocumented default drift (maxInterval 36500, gentle-by-default)
10. FR-M3 676-line god-provider concentrating all core logic
11. FR-M2 dead `gentleStepsProvider` — Gentle setting has no effect
12. FR-M4 ~145 analyzer findings incl. dead Home empty-state
13. FR-M11 stats aggregate in Dart, not SQL (scale ceiling)
14. FR-M9 no logging facade / fatal screen (silent release failures)
15. FR-M5 string-hacked queueJson parsing
16. FR-M7 plan/code drift on shipped features (plan-first contract broken)
17. FR-M1 custom-practice new-limit bypass undocumented
18. FR-L3 due-count excludes relearning state
19. Import memory-bound at large pack sizes (Phase 3)
20. Accessibility unverified against the new v2 palette

### Top 20 quick wins (≤ 1 h each)
1. Fix CI branch filter → arm the pipeline (FR-H1a)
2. Restore hesitation/fast defaults 25/6 (FR-C1a)
3. Re-add lapse ease penalty + config constants (FR-C2)
4. Home goal via SettingsService (FR-H2)
5. maxInterval 365 / newLimit 15 / gentleSteps false — or plan amendment (FR-H3)
6. Abandoned-vs-finished status split (FR-H4)
7. `streakEngineProvider` reuse in session provider (FR-H6a)
8. Wire `evaluateUiInteraction` in 3 screens (FR-H6c)
9. `jsonDecode` for queueJson (FR-M5)
10. Add relearning to getDueCount (FR-L3)
11. Weak ordering secondary key lastReviewedAt (FR-M6)
12. Wire `useGentleSteps` into engine construction (FR-M2)
13. `dart fix --apply` sweep (FR-M4 start)
14. Home empty-state real condition or removal (FR-M4)
15. Metric-chip colors → QeColors (FR-L6)
16. Delete stale patrol bundle + exclusion (FR-M10)
17. Auto-heal guard + log (FR-M8)
18. Settings picker lists include defaults (FR-C1d)
19. Session-history entry point over existing summary (#37 feature, small)
20. `settingsRevisionProvider` bump method (FR-M4)

### Top 20 long-term improvements
1. Database-first import pipeline (Phase 3 / IMP-1…6)
2. AnswerProcessor extraction from the god-provider (FR-M3)
3. SQL-side stats aggregation + 50k perf harness (FR-M11)
4. Achievement trigger-wiring integrity test (FR-H6d)
5. Plan-derived invariant test pack (defaults, thresholds, constants — anti-regression)
6. QeLog + fatal screen (FR-M9)
7. Certification profiles entity (#17) and dependent features (#2/#18/#19/#22)
8. Sync groundwork: ULIDs, updated_at, tombstones (#47)
9. Attachments + revisions schema (IMP-6) enabling media & editor
10. Mock Exam mode (F9-1) on the single-run foundation already built
11. Session history browser (#37) growing into full analytics (#38–41)
12. Accessibility audit + dyslexia mode (#49, FR area)
13. Weak-topic prediction (#1) → readiness forecast (#2)
14. Notes (#23) + bookmarks/collections (#24) content layer
15. Auto-backup rotation (#42)
16. Pack diff viewer (#46) on staging diff
17. AI validation pass in staging (#10)
18. QR/URL classroom distribution (#45)
19. macOS/Linux CI lanes (FR-L5)
20. Reference library module (#27) and calculator port (#30)

### Debt & durability estimates
- **Technical debt:** ~12–18 focused engineering days total. Concentration is favorable: ~70% of it sits in five files (session provider, settings service defaults, srs_engine constants, CI yaml, learning_dao edges) — this is *paydown-friendly* debt, not smeared-everywhere debt.
- **Production readiness:** 6.5/10 today. After implementation-plan Phase 1 (criticals + CI): **8/10, shippable beta**. After Phase 2–3: 9/10.
- **Five-year maintainability:** **Good (7.5/10) conditional on process.** The architecture, documentation, and test culture are built to last; the demonstrated failure mode is *unreviewed regression between audit cycles* (every Critical here is a regression, not an original design flaw). With CI armed (FR-H1) and the plan-derived invariant tests (long-term #5), the same codebase projects to 8.5+; without them, expect this audit's findings to recur in new forms within months.

---

*End of final review. Every finding above maps to a tracked task in `docs/qeEdu_fable_implementation_plan.md`.*
