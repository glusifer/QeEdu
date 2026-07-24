# qeEdu — Intermediate Audit Report (audit_fable)

**Date:** 2026-07-18
**Auditor:** Claude (Fable 5) — independent of implementation agent
**Scope:** full `lib/` + `test/` + build config vs `docs/qeEdu_initial_plan.md` v1.0.0 (the Plan)
**Build state at audit:** compiles Android + Windows, `flutter analyze` 0 errors, 59 tests green

---

## 1. Verdict

Implementation reached tracker Phase 7 (M0–M21 claimed done). Architecture, folder layout, design-system kit, DB schema, CSV pipeline, and SRS engine core follow the Plan well. **But 4 critical defects break the retention loop the app exists for** — worst: weak-question detection is dead code, so Weak Practice can never work. Tracker over-reports: M15 is NOT done; M13/M16 partially done. Fix Critical + High items before starting M22.

Severity: **C** critical (core loop broken) · **H** high (plan violation, user-visible) · **M** medium (drift/debt).

---

## 2. Critical findings

### [x] C1 — Weak-question system is dead code (M15 falsely marked done) -COMPLETED
- `weakness.dart` detector exists but **nothing ever writes `isWeak=true`**.
- Answer path (`session_state_provider.dart:168`) hardcodes `isWeak: false` on every review — even erases a manually set flag, and `isSuspended: false` same line erases suspension.
- Consequence: `buildWeakQueue` / Weak Practice / Home weak card / `comeback_25` achievement query `isWeak=true` — always empty. Plan §13.8 loop (detect, drill, cure, +5 XP) nonfunctional.
- **Fix:** in answer transaction, run detector per §13.8.1/13.8.2 against review_log window + lapses; write computed flag; preserve `isSuspended` from old row; add cure XP.
- 🔴 **Impact if unaddressed:** Users will not be able to practice their weak areas, breaking the core retention loop of the application.

### [x] C2 — XP split-brain (Plan §13.11) -COMPLETED
- `XpEngine.calculateAnswerXp` correct but **unused by the answer path** — provider re-implements inline (`session_state_provider.dart:175`), missing +5 weak-cure.
- Streak multiplier + completion bonus (+20) computed only in `session_summary_screen` for display; `daily_stats.xpEarned` stores unmultiplied values (+30 goal bonus added by StreakEngine).
- `app_meta.xp_total` never written anywhere; level therefore derived from inconsistent sources. Summary XP ≠ stored XP ≠ profile XP.
- **Fix:** single write path — answer path calls XpEngine; session finish writes multiplier delta + completion bonus into daily_stats and `xp_total` meta; summary reads stored values only.
- 🔴 **Impact if unaddressed:** User XP values will be wildly inconsistent across the UI, leading to mistrust in the gamification system and confusion about level progress.

### [x] C3 — `reviewKind` hardcoded `'scheduled'` (Plan §13.13) -COMPLETED
- All modes (daily/weak/custom) log `reviewKind: 'scheduled'` (`session_state_provider.dart:198`).
- Poisons ST-3 retention metric (filters `review_kind='scheduled'`) — extra practice inflates/deflates retention stats.
- **Fix:** `'extra'` when item was not due at answer time or session mode ≠ daily.
- 🔴 **Impact if unaddressed:** Analytics and retention metrics will be inaccurate, making it impossible to evaluate true learning effectiveness.

### [x] C4 — Review overwrite loses state flags (root of C1) -COMPLETED
- `insertOnConflictUpdate(ReviewState(...))` rebuilds entire row; any column not recomputed silently resets. Fragile pattern — every future column addition re-creates this bug class.
- **Fix:** use `ReviewStatesCompanion` partial update for changed columns only, or copy old row values explicitly.
- 🔴 **Impact if unaddressed:** Any new columns added to the ReviewState will be silently erased upon answering, causing elusive data corruption bugs over time.

---

## 3. High findings

| ID | Finding | Plan ref | Fix |
|---|---|---|---|
| [x] H1 | Session resume unimplemented: `queueJson` written once at start, never per answer; no "Continue session" on Home; abandoned sessions stay `state='active'` forever; no `abandon()` method (D-01 flow absent).<br>🔴 **Impact:** Abandoned sessions clutter the active state, and users cannot resume interrupted sessions. | §13.10.6, §6.4 | update session row per answer in existing transaction; Home CTA "Continue"; 12 h auto-abandon |
| [x] H2 | In-session re-queue deviates: failed/stepped cards appended to queue END; Plan requires re-ask after ≥10 other cards; 10-min step cards appended with no delay honor.<br>🔴 **Impact:** Cards are re-asked too late or too early, harming the spaced repetition effect. | §13.6.2 | insert at `currentIndex + sameSessionGapCards` |
| [x] H3 | `Clock` abstraction exists but unused — 20+ raw `DateTime.now()` sites in providers/engines-adjacent code (`session_state_provider` ×7, `stats_repository` ×9).<br>🔴 **Impact:** Makes it nearly impossible to write deterministic tests for time-based features. | NFR-1 | inject Clock provider; forbid raw now() by convention |
| [x] H4 | Queue builder: weak-injection count wrong (counts whole queue, self-admitted comment `session_queue_builder.dart:33`); custom-practice fresh intake does not count against `dailyNewLimit`.<br>🔴 **Impact:** Users receive fewer weak cards than they should, and can unintentionally bypass daily learning limits. | §13.10.1, §13.13 | count actual weak items in queue; enforce new-limit in `buildCustomQueue` |
| [x] H5 | Settings: `dailyGoal` default **10** vs Plan **20**; LEARNING tunables (§6.10) not exposed; runtime `SrsConfig` never built from settings — user goal setting also ignored by StreakEngine (uses config const 20).<br>🔴 **Impact:** User preferences for daily goals are ignored, forcing them into a rigid 20-review configuration. | §6.10, §13.1 | default 20; `srsConfigProvider` from SettingsService |
| [x] H6 | ~~`dueFrom` 04:00-local rule not implemented (no hour logic in `srs_engine.dart`/`date_utils.dart`) — day-boundary reviews pop due at midnight mid-session~~<br>*(Resolved: `srs_engine.dart`'s `_dueFrom` now correctly schedules for 04:00 local time)* | §13.6.3 | schedule due at day+n 04:00 local |
| H7 | Test gaps: no widget tests for session/home/stats screens, no goldens, no integration tests, engine coverage gate absent in CI; §13.15 vectors not verifiably present.<br>🔴 **Impact:** Risk of shipping broken UI or core logic regressions without CI detecting it. | §21.2–21.5 | add before Phase 8 |

---

## 4. Medium findings

- M-a: `dateKey` formatted inline in provider + streak engine; `date_utils.dart` exists unused there. Deduplicate. 🔴 **Impact:** Code duplication and risk of subtle timezone bugs in date handling.
- M-b: Streak catch-up (`evaluateCatchup`): when freezes run out mid-loop it breaks without writing remaining missed-day `daily_stats` rows; heatmap/history holes. 🔴 **Impact:** Missing daily_stats rows will cause visual holes in the user's activity heatmap.
- M-c: Tracker says "17-achievement catalog"; code has 19 (matches Plan). Cosmetic. 🔴 **Impact:** Minor discrepancy between documentation and actual implementation, confusing developers.
- M-d: qtype compared via raw strings `'single'`/`'truefalse'` scattered in UI; use one enum/const. 🔴 **Impact:** Typo risks and harder refactoring for question types.
- M-e: Analyzer warnings remain in tests ~~(schema_test.dart invalid @override ×3, avoid_print ×2)~~ *(Resolved: schema_test is clean, but new warnings exist in other tests)* — violates guardrail 22 "fix ALL findings". 🔴 **Impact:** Unresolved warnings can obscure real bugs and cause CI failures.
- M-f: `question_card.dart` renders no image support and no reference field display (Plan §6.6 reveal shows reference) — reference exists in DB, dropped in UI. 🔴 **Impact:** Users miss out on rich media and helpful reference context for questions.
- M-g: ~~`main.dart` lacks S-90 fatal-error guard (`runZonedGuarded`) — Plan §10.6.~~ *(Resolved: main.dart now correctly wraps the app in runZonedGuarded)*
- M-h: Notification copy/eligibility logic lives in engine w/ 3 `DateTime.now()`; planner purity (§15, M20 spec) not separated; suppression rules (§15.2 dueCount=0) unverified by tests. 🔴 **Impact:** Hard-to-test notification logic and potential for inappropriate spamming.

---

## 5. What is genuinely good (keep)

- Folder structure, dependency rules, naming: match Plan §10 closely.
- `SrsConfig` constants: exact match to §13.1 table.
- SRS engine takes `now` as parameter (engine-level determinism preserved).
- Interleave pass implements §13.10.2 correctly incl. run-break semantics.
- CSV parser/validator + import wizard + conflict flow: strongest area; matches QE-CSV/1.
- Widget kit is faithful to qc_tools language (radius 5, qePanel tint, pressed states).
- Streak goal evaluation + freeze earn/consume logic close to §13.12 (minus M-b).
- Transactional answer write (states + stats + log in one transaction) — right shape, wrong contents (C1–C4).

---

## 6. Required actions (ordered)

1. [x] **A1 (C1/C4):** weak detector wired into answer transaction; partial-update companion; preserve suspend; cure XP. Then re-mark M15. -COMPLETED
2. [x] **A2 (C2):** unify XP write path through XpEngine; maintain `xp_total` meta; summary reads stored. -COMPLETED
3. [x] **A3 (C3):** correct `reviewKind` per mode/dueness. -COMPLETED
4. [x] **A4 (H1/H2):** resume + abandon + gap re-queue. -COMPLETED
5. [x] **A5 (H5/H6):** settings-driven SrsConfig + goal; 04:00 dueFrom. -COMPLETED
  - Hooked up `SrsConfig` to `settingsServiceProvider`.
  - Added `logicalDayStart` and `logicalDayEnd` logic enforcing the 04:00 AM local day boundary.
  - Streak engine and session queues now dynamically respect `dailyGoal` and the new 04:00 boundary.
6. [x] **A6 (H3/M-a):** Clock injection sweep; dateKey via date_utils. -COMPLETED
7. **A7 (H7/M-e):** test debt — session widget test, streak/XP fixture tests, engine coverage gate in CI; clean analyzer warnings.
8. Then proceed M22+.

Tracker corrected in plan doc: M15 unchecked, M13/M16 annotated partial. Phase 9 (future implementations) appended.

---

## 7. Traceability

Findings map to Plan guardrails violated: G24.9 (constants altered — goal default), G24.24 (tests from tables), G24.26 (reuse existing components — XpEngine, Clock, date_utils ignored), G24.29 (determinism), G24.30 (honest reporting — tracker over-claims M15).
