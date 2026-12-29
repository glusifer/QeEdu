# 13. Learning Engine — **QE-SR v1** (normative algorithm)

This chapter is the complete behavioral specification of scheduling, grading, weakness, mastery, queues, XP, and streaks. The implementation agent MUST implement these rules **exactly** — every constant, threshold, rounding rule, and tie-break is defined. Nothing here may be invented, tuned, or "improved". The engine lives in `features/learning/domain/` as pure Dart; its inputs are (ReviewState, Grade, SrsConfig, Clock) and its outputs are new state values (§10.5).

## 13.1 Configuration (`SrsConfig` — defaults; user-tunable items marked ⚙ per §6.10)

| Constant | Default | Range | Meaning |
|---|---|---|---|
| `learningStepsStandard` | `[sameSession, 10 min, 1 day]` | preset ⚙ | steps before graduation |
| `learningStepsGentle` | `[sameSession, 1 day]` | preset ⚙ | alternative preset |
| `graduatingIntervalDays` | 1 | fixed | interval on graduation |
| `easyGraduateIntervalDays` | 4 | fixed | graduation via easy |
| `startEase` | 2.50 | fixed | initial ease |
| `minEase` / `maxEase` | 1.30 / 2.80 | fixed | ease clamp |
| `easePenaltyAgain` | −0.20 | fixed | |
| `easePenaltyHard` | −0.15 | fixed | |
| `easeBonusEasy` | +0.15 | fixed | |
| `hardIntervalFactor` | 1.2 | fixed | |
| `easyBonus` | 1.3 | fixed | |
| `lapseIntervalFactor` | 0.5 | fixed | interval multiplier after relearning |
| `maxIntervalDays` | 365 ⚙ | 30–730 | cap |
| `hesitationThresholdMs` | 25,000 ⚙ | 10–60 s | correct-but-slow boundary |
| `fastThresholdMs` | 6,000 ⚙ | 3–15 s | easy-eligibility boundary |
| `readingFreeChars` / `readingCharsPerSecond` | 200 / 15 | fixed | reading time added for long questions (§13.5.2) |
| `dailyNewLimit` | 15 ⚙ | 0–50 | new questions/day |
| `sessionSize` | 20 ⚙ | 5–100 | default session length |
| `weakInjectionPct` | 20 ⚙ | 0–40 | % of session reserved for weak items |
| `weakLapseThreshold` | 3 | fixed | lapses → weak |
| `weakAccuracyWindow` | 5 | fixed | last-N reviews window |
| `weakAccuracyThreshold` | 0.60 | fixed | below → weak |
| `weakCureStreak` | 3 | fixed | consecutive correct → cured |
| `masteredMinIntervalDays` | 30 | fixed | mastery gate |
| `masteredMinConsecutive` | 4 | fixed | mastery gate |
| `sameSessionGapCards` | 10 | fixed | re-ask distance for failed cards |
| `fuzzPct` | 0.05 | fixed | deterministic interval fuzz |
| `dailyGoalReviews` | 20 ⚙ | 5–200 | streak goal |

**What a fresh install uses.** Three settings start from another value than the engine constant above, on purpose (FR-H3, resolution A): `maxIntervalDays` 36,500 (no one-year cap for lifelong learning), `dailyNewLimit` 10 (a manageable load for dense codebooks) and the Gentle steps (for working professionals).

## 13.2 Question lifecycle overview

```
            ┌────────────── again (lapse) ───────────────┐
            ▼                                            │
fresh ─▶ learning ─(steps done)─▶ review ──────────▶ review (longer interval)
            ▲                        │ again                ▲
            │                        ▼                      │
            └──(reset)          relearning ─(1 correct)─────┘
Derived flags on top of states: is_weak (§13.8), mastered (§13.9), is_suspended.
```

`srs_state` values: `fresh` (never answered), `learning` (initial acquisition), `review` (graduated, spaced), `relearning` (lapsed, re-acquiring). **Mastered and Weak are derived/flag conditions, not states** — decision: keeping the state machine at 4 states makes every transition below total and testable; UI "New/Learning/Review/Mastered" chips map as: New=fresh, Learning=learning∪relearning, Review=review∧¬mastered, Mastered=§13.9.

## 13.3 State data

Per-question persistent fields are exactly §11.4.4. Definitions: `interval_days` = current scheduled gap; `repetitions` = successful review-state answers since last lapse; `consecutive_correct` = correct answers in a row across all kinds; `due_at` = next scheduled moment (UTC ms).

## 13.4 Presentation rules

1. **13.4.1** A question presented from the queue shows stem + shuffled options (below); multi-answer shows a Confirm button; single/truefalse grade on tap.
2. **13.4.2** Response time = ms from full question render to answer commit, capped at 120,000 for storage.
3. **13.4.3** There is no "reveal without answering". Skip (available only via Close/abandon) does not grade.
4. **13.4.4 Deterministic shuffle:** option display order = Fisher-Yates seeded with `fnv1a32("${questionUid}|${sessionId}|${positionInSession}")`. Same question re-asked later in a session gets a new position hence new order. (Determinism serves tests, NFR-1.)
5. **13.4.5 Shuffle exemptions:** options matching, case-insensitively after trim, any of {"all of the above","none of the above","both a and b","a and b","true","false"} pin the question to **authored order entirely** (no partial pinning). `truefalse` never shuffles.

## 13.5 Grading — deriving the SRS grade from the answer

There are **no manual grade buttons** (§13.5.6). Grade is computed:

1. **13.5.1 Correctness:** `single`/`truefalse`: chosen index ∈ correct set. `multi`: chosen set == correct set exactly (all-or-nothing; partial credit **rejected** — certification exams grade all-or-nothing, and partial credit would need a fractional SM-2 nobody can verify).
2. **13.5.2 Grade mapping (normative):**

| Condition | Grade |
|---|---|
| incorrect | `again` |
| correct ∧ responseMs > hesitationThresholdMs + reading time | `hard` |
| correct ∧ responseMs ≤ fastThresholdMs ∧ consecutive_correct(before this answer) ≥ 2 | `easy` |
| correct otherwise | `good` |

   Reading time = 1 s per 15 characters of stem and options beyond the first 200, so a long question isn't graded `hard` for its length. Response time excludes the time the app is off screen.

3. **13.5.3** Multi-answer questions use the same table (commit moment = Confirm tap).
4. **13.5.4** The derived grade is shown subtly on the reveal ("Scheduled: 6 days") but never as judgment ("too slow!" is forbidden copy).
5. **13.5.5** `review_log` records grade + inputs (§11.4.6) so future algorithm work has ground truth.
6. **13.5.6 Decision — why auto-grading:** self-grading (Anki) is unreliable for MCQ (the act of choosing already externalizes recall) and adds a decision tax ×10,000 reviews. Response-time as hesitation proxy is coarse but honest, and both thresholds are user-tunable. Rejected: 4-button self grading; confidence sliders.

## 13.6 Transition rules (the algorithm core)

Let `S` = state before, `g` = grade, `today` = local date of `clock.now()`, `EF` = ease.

### 13.6.1 `fresh` → first answer
Create review_states row; `was_new=true` logged; then apply the `learning` rules below with `learning_step=0` counted as just-entered (i.e., the first answer processes step advancement from step 0).

### 13.6.2 `learning` (and `relearning`) on grade
- `again` → `learning_step = 0`; re-queue **same session** after ≥ `sameSessionGapCards` other cards (or at queue end if fewer remain); `consecutive_correct = 0`. In relearning: `lapses` already counted at the lapse moment — not again here.
- `hard` → repeat current step (re-queue same session per gap rule); EF unchanged (learning phase never mutates EF; decision: SM-2 ease should reflect review-phase performance only).
- `good` → `learning_step += 1`. If steps remain: schedule per step delay (`sameSession` → gap-rule re-queue; `10 min` → due_at = now+10 min, eligible for pickup in the same session if it's still running (§13.10.5); `1 day` → due_at = start of tomorrow +4 h local, i.e. 04:00). If no steps remain → **graduate**: `srs_state=review`, `interval_days=graduatingIntervalDays(1)` (from relearning: `interval_days = max(1, round(interval_before_lapse × lapseIntervalFactor))`), `due_at = dueFrom(today, interval_days)`, `repetitions=1`, `first_learned_at??=now`.
- `easy` → immediate graduation: `srs_state=review`, `interval_days = easyGraduateIntervalDays(4)` (from relearning: same formula as good-graduation but min 2 days), EF += easeBonusEasy (clamped), `due_at = dueFrom(...)`.

### 13.6.3 `review` on grade
Compute in this exact order — ① EF update, ② interval, ③ fuzz, ④ cap, ⑤ state/counters:

| g | ① EF' | ② rawInterval |
|---|---|---|
| `again` | EF − 0.20 | → enter `relearning`: `learning_step=0`, steps = preset minus any `1 day` step (relearning uses only sub-day steps; Standard→`[sameSession,10m]`, Gentle→`[sameSession]`); `lapses += 1`; `repetitions = 0`; `consecutive_correct = 0`; store `interval_before_lapse = interval_days`; `interval_days` untouched until re-graduation. |
| `hard` | EF − 0.15 | `max(interval_days + 1, round(interval_days × 1.2))` |
| `good` | EF | `max(interval_days + 1, round(interval_days × EF'))` |
| `easy` | EF + 0.15 | `max(interval_days + 2, round(interval_days × EF' × 1.3))` |

③ **Fuzz (deterministic):** `fuzzed = rawInterval + round(rawInterval × fuzzPct × f)` where `f ∈ [−1, 1]` = `((fnv1a32("${questionUid}|${rawInterval}") % 2001) − 1000)/1000`. Skip fuzz when rawInterval < 3.
④ `interval_days = clamp(fuzzed, 1, maxIntervalDays)`; ⑤ on success: `repetitions += 1`, `consecutive_correct += 1`, `due_at = dueFrom(today, interval_days)`. EF always clamped to [1.30, 2.80].
`dueFrom(day, n)` = local `day + n days` at 04:00 local, converted to UTC ms. (04:00 keeps "tonight's" reviews from popping due at midnight mid-session.)

### 13.6.4 Rounding
`round()` = half-away-from-zero on the double product. All interval math in whole days; learning steps in minutes.

### 13.6.5 Overdue answers
If answered `d` days late and correct, SM-2 credit for the extra elapsed time: effective interval used in ② = `interval_days + floor(d / 2)` (Anki-style partial credit for hard/good/easy; `again` ignores it). `d = max(0, daysBetween(dueDate, today))`.

## 13.7 Review cycles & the day boundary

- **13.7.0** A study day starts at **04:00 local** and is named by the calendar date it starts on (`date_key`). "Today", "tomorrow" and "per day" mean this day everywhere: queues, limits, streaks, statistics and reminders.
- **13.7.1** "Due today" = `due_at` falls before the next study day starts. Overdue items remain due until answered.
- **13.7.2** New-question intake counts against `dailyNewLimit` per local `date_key` (count of `was_new` logs today).
- **13.7.3** Nothing is ever auto-buried or auto-skipped; the queue never expires (rejected Anki's bury/leech-suspend automation — silent removal erodes trust). The learner can pause a whole pack; that is their own choice, and it is shown.
- **13.7.4** Clock changes/timezone travel: date_keys are computed from local time at the moment of the event; no retroactive rewrites (§15.6.3 for notifications).
- **13.7.5** Vacation catch-up: no special mode; overdue credit (§13.6.5) plus queue ordering (§13.10.3) handle backlogs. Rejected "vacation rescheduling" tools for v1.
- **13.7.6 Paused packs** (`packs.is_paused`): a paused pack gives nothing to the daily session (§13.10.1, all of its steps), nor to practice across all packs (§13.13), and isn't counted on Home, in the daily reminder, in the daily goal (§13.12.1) or in the review forecast. Its schedule doesn't move: when it comes back its reviews are overdue, and §13.6.5 and §13.10.3 handle them. Practice of that pack, of one of its chapters or of a collection works as before. A session that has already started keeps its cards. A pause doesn't protect the streak.

## 13.8 Weak questions

- **13.8.1 Detection — set `is_weak=1` when**, evaluated after every graded answer: `lapses ≥ 3` **or** (last `5` review_log entries for the question exist ∧ correct-count/5 < 0.60). 
- **13.8.2 Cure — set `is_weak=0` when** `consecutive_correct ≥ 3` (evaluated after every graded answer; `weak_set_at` cleared; log kind unaffected).
- **13.8.3** Weak flag never changes scheduling math; it changes *selection* (queue priority §13.10.3, Weak Practice) and *visibility* (badges).
- **13.8.4 Weak Practice ordering:** all `is_weak=1 ∧ ¬suspended` questions ordered by (accuracy over last 5 ascending, lapses descending, last_reviewed_at ascending), take sessionSize.
- **13.8.5 Manual flag:** the session-footer flag toggles `is_weak` directly (user intent overrides detector until the next automatic cure/set event — no separate "manual" bit; decision: simplest honest behavior).

## 13.9 Mastery

`mastered(q)` ≡ `srs_state=review ∧ interval_days ≥ 30 ∧ consecutive_correct ≥ 4 ∧ ¬is_weak`. Derived on read (SQL predicate; no stored column — cannot desync). Losing it (lapse) is automatic by definition. "Pack completed" ≡ all active, non-suspended questions mastered (achievement trigger, §14.8).

## 13.10 Queues

### 13.10.1 Daily Session queue (built at session start, one DB pass)
1. **Learning due:** `srs_state ∈ (learning,relearning) ∧ due_at ≤ now` — ordered due_at asc.
2. **Review due:** `srs_state=review ∧ due today (§13.7.1)` — ordered: overdue-days desc, then is_weak desc, then due_at asc.
3. **Weak injection:** if weak items not already included < `floor(sessionSize × weakInjectionPct%)`, add top-up from Weak-Practice ordering (§13.8.4) — these are `extra` kind and don't move their schedule when answered correctly (§13.13).
4. **New:** `fresh` questions up to `min(remaining capacity, dailyNewLimit − newSeenToday)`; words the learner added by hand first (else they would wait behind the whole pack), then one card from each pack in turn. The pack whose last new card was answered the longest ago has the first turn, packs that never gave one before all others, ties by imported_at, so the turn goes on in the next session and on the next day. Within a pack: (topic sort_order, question id) — authored order respected (decision: authors sequence pedagogically; random new-intake rejected). Decision: strict import order rejected, because at 10 new cards a day a pack of 1,000 held back every later pack for 100 days.
Total truncated to `sessionSize` in the priority order 1→4 (learning/review never displaced by weak/new).

### 13.10.2 Interleaving
The built list is then interleaved: consecutive same-topic runs longer than 3 are broken by swapping with the next different-topic item (single stable pass). Rationale: interleaving effect; deterministic (no RNG).

### 13.10.3 Priority rationale
Overdue-first protects retention; weak-desc puts fragile items where attention is freshest; new-last means a heavy backlog day naturally pauses intake.

### 13.10.4 Daily Session availability
Home CTA enabled when queue size ≥ 1. "All caught up" state otherwise (§6.4).

### 13.10.5 In-session dynamics
Failed/stepped cards re-enter the live queue per §13.6.2 (gap rule). Cards becoming due mid-session (10-min steps) are appended when eligible. Planned count shown = initial queue size; the progress bar denominator grows with re-asks (counter shows `answered/total-current`).

### 13.10.6 Persistence/resume
After every graded answer the session row (`queue_json`, counters) is updated in the same transaction as the review write. App relaunch with `state=active` session < 12 h old → Home shows "Continue"; ≥ 12 h → auto-mark `abandoned` (remaining items were never removed from their schedules; nothing to restore).

### 13.10.7 Counting
Every graded answer (including same-session re-asks) = 1 review for goal/stats/XP. Decision: effort is effort; also matches log granularity.

## 13.11 XP

### 13.11.1 Per answer
| Event | XP |
|---|---|
| correct (good/easy) | 10 |
| correct (hard) | 10 |
| incorrect (again) | 2 |
| bonus: `was_new` first-ever correct | +2 |
| bonus: answer that cures a weak flag (§13.8.2) | +5 |

### 13.11.2 Per session (on finish, not abandon)
Completion bonus +20 (only if planned queue exhausted); daily-goal-crossed bonus +30 (once/day, at the answer that crosses it, even mid-session).

### 13.11.3 Streak multiplier
Applied to the **session total** (per-answer sums + bonuses), rounded down: streak 0–6 ×1.0; 7–29 ×1.1; ≥ 30 ×1.2. Multiplier uses the streak value at session start.

### 13.11.4 Levels
`level(xp)` = largest L ≥ 1 with `cumulativeXp ≥ 250 × L × (L−1)`. (L1=0, L2=500, L3=1,500, L4=3,000, L5=5,000 … quadratic — early levels fast, later levels steady.) Level-up detection compares before/after session totals → B-04. The sum of `daily_stats.xp_earned` is the only record of all XP; a session bonus goes to the day of its last answer. XP never decreases; no XP for suspended-question operations, imports, or app usage (XP = retrieval work only, §4.6).

## 13.12 Streaks & daily goal

1. **13.12.1** A day is **complete** when `reviews_done(date_key) ≥ dailyGoalReviews` **or** (`reviews_done ≥ 1` ∧ no review/learning items remain due that day ∧ new intake exhausted `min(dailyNewLimit, fresh available)`; both without paused packs, §13.7.6) — the "small backlog day" clause so users with 3 due items can keep streaks by clearing them.
2. **13.12.2** Day = local date_key, which starts at 04:00 (§13.7.0). Goal changes apply from the current day forward.
3. **13.12.3** Evaluation is transactional with each review write; `streak_current`/`streak_best`/`daily_stats.goal_met` updated immediately (no end-of-day job needed for *completing*).
4. **13.12.4 Freezes:** earn 1 per 7 consecutive completed days (at day 7, 14, …), stored max 2. Consumption check runs at first app open of a new day (§13.12.5): for each missed calendar day since `last_open_date_key` (exclusive) that broke completion, consume one freeze and write a `daily_stats` row (`goal_met=0, freeze_consumed=1`, streak preserved); if none left → `streak_current=0`. Multiple missed days consume multiple freezes in date order.
5. **13.12.5** Trigger points for the catch-up evaluation: app bootstrap, app resume from background, and before any Home render where `last_open_date_key ≠ today`. Idempotent by design (keyed on date rows).
6. **13.12.6** Streak repair by backdating is impossible (no manual editing; decision: integrity over mercy — freezes are the mercy).

## 13.13 Custom & Weak practice scheduling

Practice sessions (mode `custom`/`weak`) may serve items that are not due. An item is due when `due_at` is null or falls before the next logical day starts (04:00).

1. **13.13.1 Not due, correct:** state, `learning_step`, `interval_days`, `due_at`, ease and `repetitions` stay as they are; only `consecutive_correct` grows, so practice can still cure a weak flag (§13.8.2). The scheduled gap hasn't passed, so the answer is no evidence that a longer one would work: without this rule, five rounds in one evening moved a card from 1 day to about 130.
2. **13.13.2 Not due, incorrect:** the normal rules apply (lapse, relearning). Forgetting early is real evidence.
3. **13.13.3 Due:** the normal rules apply, whatever the session mode.
4. **13.13.4** `review_kind` = `extra` when the item was not due. Practice serves due→weak→**already-seen** items ordered by longest-un-reviewed. Fresh items fill what is left only when the learner switched on "Include new questions"; that explicit choice isn't held to dailyNewLimit, but it counts against it.

## 13.14 Reserved for future (not built)

Mock-exam mode will bypass QE-SR (no schedule mutation, `review_kind='exam'` reserved value) — noted so the log enum is TEXT (§11.2) and nothing else assumes 3 kinds.

## 13.15 Worked examples (normative test vectors — must appear in unit tests verbatim)

1. Fresh q, Standard steps, answers good(12 s) → learning step1 (10 min). good again after 11 min → step2 (due tomorrow 04:00). Next day good → graduate: state=review, interval=1, EF=2.5, due=+1 d.
2. Review q: interval 10, EF 2.5, answered good in 9 s → EF 2.5, raw=25, fuzz±5% deterministic, cap ok → interval 25±1.
3. Review q: interval 25, EF 2.5, wrong → relearning, lapses+1, EF 2.3, steps=[sameSession,10m]; later good→good → re-graduate interval = max(1, round(25×0.5)) = 13 (fuzz skipped? no: ≥3 → fuzzed), due +13 d.
4. Review q: interval 4, EF 1.9, correct in 30 s (hard) → EF 1.75, interval = max(5, round(4×1.2)=5) = 5.
5. Weak detection: q lapses reach 3 → is_weak=1 even at 80% recent accuracy.
6. Weak cure: weak q answered correct ×3 consecutively (any kinds) → is_weak=0, +5 XP on the third.
7. Overdue: interval 20, due 10 days ago, good → effective interval 25 → raw = round(25×EF).
8. Easy path: fresh q answered easy (4 s, consecutive≥2 impossible on first sight → grade=good not easy). **Note:** first-ever answers can never be `easy` (consecutive_correct starts at 0) — intended.
9. Multi q, correct set {A,C}, user picks {A} → incorrect → again, XP 2.
10. Session: goal 20, 18 answered at open, finishing 21st mid-session → +30 crossing bonus at answer 20? **at the answer that makes reviews_done==20**, then completion +20 at finish; multiplier per streak at start.

---

