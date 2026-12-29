# qeEdu — Task Tracker
https://github.com/glusifer/QeEdu.git
> **Legend:** `[x]` Done · `[ ]` Not done · Update this tracker as milestones are completed.
> **Governing Documents:** This initial plan, [qeEdu_fable_final_review.md](file:///F:/2.MySoft/2.qe_edu/docs/qeEdu_fable_final_review.md), and [qeEdu_fable_implementation_plan.md](file:///F:/2.MySoft/2.qe_edu/docs/qeEdu_fable_implementation_plan.md) are the governing specification documents for qeEdu.
> **▶ Active execution tracker:** [`docs/qeEdu_fable_implementation_plan.md`](file:///F:/2.MySoft/2.qe_edu/docs/qeEdu_fable_implementation_plan.md) — day-to-day task check-off happens **there**. This file remains the milestone-level roadmap and the normative architecture contract (Chapters 1–24 below); update it when a *milestone* completes or the spec changes, not per task.

---

## 📜 Plan Changelog & Amendments

### v1.5.0 Roadmap Alignment — Phases 10–12 inserted, Phase 9 re-ordered (final_review §5)
Amendment recorded per §22.6. Source: `qeEdu_fable_final_review.md` §5 (roadmap review); execution detail lives in `qeEdu_fable_implementation_plan.md`.
- **Phase 10 — Stabilization & Regression Hardening (M39–M43), inserted before any Phase 9 item.** The roadmap had no milestone owning "keep the fixed things fixed" — which is precisely how FR-C1 (inverted grading thresholds) and FR-C2 (dropped SM-2 lapse penalty) *recurred* after an earlier audit had fixed them. Root cause: CI had never executed a single run (workflows filtered on branch `main`; the repository is `master`), so nothing caught the regressions. M40 arms CI; M43 adds the plan-derived invariant test pack.
- **Phase 11 — Import Pipeline v2 (M44–M49), inserted.** Phase 9's F9-2/F9-3/F9-5/F9-6 assumed media, editing, sync and registry capabilities that no milestone's architecture supported. The database-first staging pipeline (final_review §3, Option 1) supplies them; M49 lands the dormant `attachments`/`question_revisions`/tombstone schema those items depend on.
- **Phase 12 — Feature Wave A (M50–M54), inserted.** The five highest value-per-effort items from the audit's 50-feature catalog. Certification profiles (#17) was promoted to milestone status (M54) because it reshapes information architecture rather than adding a leaf feature.
- **Phase 9 re-ordered value-first** and gated behind Phases 10–12: F9-1 → F9-2 → F9-3 → F9-12 → F9-4 → F9-6 → F9-5 → F9-7 → remainder. Item IDs are unchanged and stable; only sequence moved. Dependency annotations added (F9-2/F9-5/F9-6 blocked-by Phase 11). F9-8 (Anki converter) annotated **explicitly out-of-app** to protect scope. F9-9 (audio/TTS) linked to voice mode (#15). F9-13 marked **superseded** — 5 locales already shipped.
- **§23.0 interaction (declared, not silently overridden):** the ground rule "milestones MUST be executed in numeric order; none may be skipped, merged, or reordered" continues to bind **M-numbered milestones** — M39–M54 are appended in order and none were renumbered. The re-ordering above applies only to the **F9-\* future candidates**, which §23.0 never covered and which each still require their own §22.6 amendment before any code is written.
- **Tracker corrections verified against code (not against prior status):** M15 closed — `isWeak`/`weakSetAt` are written via `AnswerOutcome.newWeak` in `session_writer.dart` and the custom-practice new-limit policy is explicit in `learning_dao.getCustomPracticeCards`. M16's "partial" annotation retired. The v1.4.0 locale list was corrected from `(en, es, fr, de, ar)` to `(en, ru, es, de, ar)` — no French ARB exists; `lib/l10n/` carries `app_ru.arb`.
- **Active execution tracker pointer** added at the top of this file: day-to-day check-off happens in `qeEdu_fable_implementation_plan.md`; this document stays the milestone-level roadmap and the normative architecture contract.

### v1.4.0 Retro-Amendment — Shipped Features & Policy Decisions (FR-M7, FR-H3, FR-M1)
- **Single-run Mode (`disableSrsRepeats`):** Added setting to suppress in-session re-queuing of failed cards while preserving standard SRS grading.
- **Q&A Review Summary:** Extended S-31 summary with full Q&A list filters (All / Correct / Incorrect) and detailed option responses.
- **Per-Answer Response Capture (`QuestionReviewItem`):** Structured capture of user's selected indices and answer correctness during session execution.
- **Session Metric Chips:** Integrated header chips displaying Total, Learned, and To Repeat metrics during study sessions.
- **Real-Time Chapter Stats:** Added dynamic chapter and topic performance statistics in pack details.
- **5 UI Locales:** Implemented support for 5 UI languages (en, ru, es, de, ar) with localized strings — verified against `lib/l10n/app_*.arb` (supersedes L10N-1 "en only" and F9-13).
- **Logical-Day Model:** Unified 04:00 AM cutoff standard across all streak/due calculations via `logicalDayStart` (supersedes §13.6.3 note).
- **Custom-Practice New-Limit Policy (FR-M1):** Explicit chapter/pack practice is exempt from `dailyNewLimit` ONLY when `includeNew: true` is user-selected; fallback practice caps fresh cards at `remainingNew`.

---

## Phase 1: Foundation
- [x] M0 — Repository scaffold & CI (Flutter project, lints, CI/CD, LICENSE, folder skeleton)
- [x] M1 — Design system core (QE tokens, themes dark/light, widget kit, dev gallery)
- [x] M2 — App shell & navigation (go_router tree, 4-tab shell, NavigationBar/Rail, redirects)
- [x] M3 — Settings service & Appearance (SharedPreferences facade, theme/reduce-motion controls)
- [x] M4 — Database layer Drift (full schema v1, all tables §11.4, DAOs, Clock abstraction)

## Phase 2: Content Pipeline
- [x] M5 — CSV parser & validator pure Dart (QE-CSV/1 parser, all E/W error codes, content hashing)
- [x] M6 — Import wizard UI happy path (S-25 wizard, file picker, atomic write, isolate parse)
- [x] M7 — Import conflicts, updates & large files (re-import delta, update-keep-progress, 10k rows, cancel)

## Phase 3: Library & Browsing
- [x] M8 — Pack list & detail S-20 S-21 (pack cards, topic list, archive/delete/reset actions)
- [x] M9 — Question browser, preview, suspend (S-22 paged browser, B-01 filters, B-02 preview sheet)

## Phase 4: Learning Core
- [x] M10 — QE-SR v1 engine pure Dart (SRS scheduler, grade derivation, weak/mastery detection)
- [x] M11 — Queue builder & session runtime (queue construction, session state machine, review write-path)
- [x] M12 — Session UI S-30 (question card, QeOptionTile, reveal, progress, close flow)
- [x] M13 — Session summary & XP (S-31 summary, XP engine, levels, level-up celebration)

## Phase 5: Daily Loop & Motivation
- [x] M14 — Home/Today dashboard S-10 (daily goal card, due tiles, weak card, CTA states)
- [x] M15 — Weak practice & custom practice — *reopened by audit 2026-07-18 (C1/H4), **closed 2026-07-28**: `isWeak`/`weakSetAt` now written from `AnswerOutcome.newWeak` (`session_writer.dart`), cure precedence in `answer_processor.dart`, custom-practice new-limit policy explicit in `learning_dao.getCustomPracticeCards` (see v1.4.0 amendment FR-M1).*
- [x] M16 — Streaks, daily goal & freezes (streak engine, freeze earn/consume, goal evaluation) — *audit gaps closed: goal default now 20 and Home reads it (FR-H2), `SrsConfig` settings-driven via `srsConfigProvider` (H5), catch-up writes zero-activity `daily_stats` rows (M-b).*

## Phase 5a: Audit Corrections (Mandatory before M22)
- [x] A1 — Wire weak detector into answer transaction; partial-update ReviewStates companion; preserve isSuspended; cure +5 XP (C1/C4)
- [x] A2 — Unify XP through XpEngine; maintain `xp_total` app_meta; summary reads stored values (C2)
- [x] A3 — Correct `reviewKind` 'extra' for non-due/weak/custom reviews (C3)
- [x] A4 — Session resume + abandon() + gap-10 in-session re-queue (H1/H2)
- [x] A5 — Settings-driven SrsConfig + dailyGoal default 20; dueFrom 04:00 rule (H5/H6)
- [x] A6 — Clock injection sweep; dateKey via date_utils (H3/M-a)
- [x] A7 — Test debt: session widget test, XP/streak fixture tests, engine coverage gate in CI, zero analyzer warnings (H7/M-e)

## Phase 6: Statistics & Achievements
- [x] M17 — Stats rollups & core dashboard (activity chart ST-8, forecast ST-9, metric tiles)
- [x] M18 — Stats detail screens (retention, topics, time/velocity, heatmap P2)
- [x] M19 — Achievements (17-achievement catalog, engine, gallery S-51, celebrations)

## Phase 7: System Features
- [x] M20 — Notification engine (N-1/2/3 local notifications, permission flows, deep links)
- [x] M21 — Profile & About (S-50 profile, S-70 About qc_tools parity, LicensePage)
- [x] M22 — Search FTS5 (FTS5 migration, ranked search, S-24 UI, highlights)
- [x] M23 — Backup/restore & pack export (.qebackup create/restore, CSV export, atomic safety)

## Phase 8: Polish & Release
- [x] M24 — Onboarding & first-run (S-01 3 pages + setup, redirect gate, sample pack)
- [x] M25 — Desktop adaptation (NavigationRail, keyboard shortcuts §20.4, window management)
- [x] M26 — Accessibility pass (WCAG 2.1 AA audit, TalkBack/Narrator, 200% font scale)
- [x] M27 — Localization scaffolding (gen_l10n ARB extraction, intl formatting, RTL-safe insets)
- [x] M28 — Performance hardening & 50k QA (budget verification PERF-1–8, 50k corpus generator)
- [x] M29 — Release engineering (icons, splash, signing, MSIX, deep-link registration, v1.0.0)
- [x] M30 — OSS docs & community launch (README, CONTRIBUTING, pack_format.md, algorithm.md, tag)

## Phase 8.5: Modification of Library (post-M30 enhancement — full design in Appendix D)
Goal: turn the library into a two-level **book → chapter** experience. A pack carries a book-level overview; each chapter (= existing `topics` row) carries its own intro (summary, key points, why-essential, question count) and its own statistics. Adds pack rename, a pack-name filter, and an in-app copy-paste AI prompt that turns a PDF/book into a QE-CSV/2 pack. Reuses the existing packs→topics→questions model; no new hierarchy. See **Appendix D** for the normative design, QE-CSV/2 spec, and the canonical AI prompt.
- [x] M31 — DB migration v3→v4: add `packs.overview`, `topics.summary`, `topics.key_points`, `topics.why_essential`, `topics.intro_seen` (Appendix D.4). Additive, backward-compatible; drift schema test updated.
- [x] M32 — QE-CSV/2 parser & spec: `# overview:` metadata + per-chapter intro columns (`chapter_summary`, `chapter_key_points`, `chapter_why`), read from first row of each chapter; `schema: qe-csv/2`; QE-CSV/1 files still import unchanged (Appendix D.5). Parser tests per new code path.
- [x] M33 — Library pack list: name filter/search field + per-pack **Rename** action (D-12 dialog), writing `packs.title` (Appendix D.6). Reuses existing overflow menu.
- [x] M34 — Pack detail redesign (S-21): book-overview header (title, cert, author, `overview`) + chapter-section list; each chapter row shows name, question count, mastery %, weak count → tap opens Chapter detail (Appendix D.7).
- [x] M35 — Chapter detail screen (S-26, new): chapter intro card (summary / key points / why-essential / total questions), chapter statistics (accuracy, mastered, weak, due — stats scoped to `topicId`), and **Practice this chapter** CTA → topic-scoped custom session. Intro shown once then collapsible (`topics.intro_seen`) (Appendix D.7–D.8).
- [x] M36 — Chapter-scoped practice & stats wiring: reuse `buildCustomQueue(topicId:)` and a topic-scoped variant of the stats repository queries; no new engine (Appendix D.8).
- [x] M37 — "Generate a pack with AI" screen (S-27, new): renders the canonical Appendix D.9 prompt with a Copy button + step-by-step instructions (paste into any AI model, export CSV, import here). Static content; no network.
- [x] M38 — Wrong-answer explanation emphasis: ensure the explanation is shown prominently on an incorrect answer in the session reveal (already stored; §6.6). Small UI polish + widget test.

## Phase 10: Stabilization & Regression Hardening (inserted by final audit 2026-07-28 — final_review §5)
Goal: own the "keep the fixed things fixed" problem. The final audit found FR-C1/FR-C2 had *recurred* after an earlier audit fixed them, because CI never ran (wrong branch filter) and no test derived its expectations from the plan. This phase closes the audit findings **and** installs the machinery that prevents recurrence. Execution detail: `qeEdu_fable_implementation_plan.md` Phases 1–3 and 5.
- [x] M39 — Critical SRS correctness (impl-plan Phase 1): grading-threshold defaults un-inverted (FR-C1), SM-2 lapse ease-penalty restored (FR-C2), weak cure/manual-flag precedence (FR-C3), `abandoned` split from `finished` (FR-H4), goal +30 awarded at the crossing answer (FR-H5)
- [x] M40 — Delivery pipeline & gamification wiring (impl-plan Phase 2): **CI armed** — branch filter `main`→`master`, so the pipeline executes for the first time (FR-H1); Home reads the real daily goal (FR-H2); all 19 achievements reachable (FR-H6); gentle-steps setting wired (FR-M2); analyzer zero-warning burn-down (FR-M4)
- [x] M41 — Robustness & hygiene (impl-plan Phase 3): JSON-safe queue persistence (FR-M5), relearning counted as due (FR-L3), weak-ordering secondary key (FR-M6), custom-practice new-limit policy (FR-M1), guarded auto-heal (FR-M8), logging facade + fatal screen (FR-M9), token-based metric chips (FR-L6), `learning` review-kind emission (FR-L2)
- [x] M42 — Structural refactor & scale hardening (impl-plan Phase 5.1–5.2): `AnswerProcessor` + `SessionWriter` extracted from the session provider (FR-M3); statistics aggregated SQL-side (FR-M11)
- [x] M43 — **Plan-derived invariant test pack** (impl-plan Phase 5.3): `test/invariants/invariants_test.dart` — six groups asserting (a) the `SrsConfig` defaults table, (b) the grading boundary matrix at the 6 s/25 s edges, (c) the §13.11.1 XP value table, (d) the achievement trigger map, (e) the `fast < hesitation` invariant, (f) the review-kind emission matrix. Headed by the mandated "Derived from qeEdu_initial_plan.md §… — change the plan first" contract. *This is the anti-recurrence guarantee: expectations are transcribed from the plan's normative tables, never from observed output. Do not delete or relax these tests to make a change pass.*

## Phase 11: Import Pipeline v2 — Database-first (inserted by final audit — final_review §3)
Goal: convert import from a file-shaped one-shot into a staged, resumable, undoable, adapter-based pipeline. This is the **prerequisite for F9-2 (media), F9-3 (editor), F9-5 (sync) and F9-6 (registry)** — those were previously listed with no milestone owning the architecture they assume. The existing parser/validator survive as the CSV adapter + validation service (extension, not rewrite). Execution detail: `qeEdu_fable_implementation_plan.md` Phase 4.
- [x] M44 — IMP-1 Staging schema (migration v5): `import_batches` + `staged_questions` with batch state machine (staged→validated→previewed→committing→committed/failed/cancelled)
- [x] M45 — IMP-2 Stage-then-read wizard: parse writes to staging; wizard reads batch state instead of an in-memory `ParsedPack`
- [x] M46 — IMP-3 Diff, chunked commit, resume: hash-join staged↔live to set per-row action; 500-row commit chunks; **Resume import** after a mid-commit kill; 24 h janitor
- [x] M47 — IMP-4 Undo last import: reverse-delta per batch; learning state preserved by `question_uid` linkage
- [x] M48 — IMP-5 Adapter seam: `ImportSourceAdapter` — CSV-file, CSV-paste and AI-paste ported; new source types require only a new adapter class
- [x] M49 — IMP-6 Dormant schema for media, revisions, sync (migration v6): `attachments`, `question_revisions`, plus `updatedAt`/`deletedAt` tombstones on packs/topics/questions. **Unblocks F9-2, F9-3, F9-5 at the schema level.**

## Phase 12: Feature Wave A (inserted by final audit — final_review §4)
Goal: the five highest value-per-effort features from the audit's 50-feature catalog. All reuse existing data; none require new architecture. Execution detail: `qeEdu_fable_implementation_plan.md` Phase 6.
- [x] M50 — Session history browser (#37): Stats → Sessions list → historical `SessionSummaryScreen` reconstructed from `review_log`
- [x] M51 — Per-question notes (#23): `question_notes` + editor sheet + row indicator + FTS over note bodies
- [x] M52 — Bookmarks & collections (#24): `collections`/`collection_items`, star action, Library "Collections" segment, practice-a-collection via `SessionArgs.questionIds`
- [x] M53 — Auto-backup rotation (#42): on/off + folder + keep-N, 24 h gate on app pause, prune-oldest, folder restore picker
- [x] M54 — Certification profiles foundation (#17): `certifications`/`certification_packs`, Library grouping by certification, Home nearest-exam countdown chip. *Forecast (#2), taper (#18 full) and renewal (#19) deferred to Wave B — schema anticipates them.*

## Phase 9: Future Implementations (post-1.0 — **gated behind Phases 10–12**; NOT for current development; each item requires a plan amendment §22.6 before any code)
> **Order below is the adopted execution order** (final_review §5 "suggested reordering"), value-first, not the original numbering. Item IDs are stable — only their sequence changed.
- [ ] F9-1 — **[next up]** Mock Exam mode: timed, exam-blueprint-weighted sessions; no schedule mutation; `review_kind='exam'` (reserved §13.14); pass-score simulation & exam-readiness report. *Builds on the shipped single-run foundation (`disableSrsRepeats`); lowest risk, highest user demand.*
- [ ] F9-2 — `.qepack` media bundles: ZIP(pack.csv + media/), image rendering in questions (QE-CSV/1 `image` column already parsed & stored, §12.8). **Depends: Phase 11 / M49 (IMP-6 `attachments`).**
- [ ] F9-3 — In-app pack editor: create/edit/delete questions & topics, round-trip export to QE-CSV/1 (lifts NG3). *Cheap now — the staging tables and `question_revisions` from Phase 11 supply the edit/preview/commit substrate.*
- [x] F9-12 — Android home-screen widget + Windows tray badge: streak, due count, one-tap Daily Session
- [ ] F9-4 — FSRS scheduler as opt-in alternative to QE-SR v1; per-pack algorithm choice; migration of review_log into FSRS parameters (§4.2 rejected-for-v1 candidate). *`review_log` already carries the ground truth needed to fit parameters.*
- [ ] F9-6 — Community pack registry: in-app browse/download of curated packs with license metadata; signature/hash verification on install. **Depends: Phase 11 (adapter seam M48 + batch provenance).**
- [ ] F9-5 — Optional encrypted sync: self-hostable backend, end-to-end encrypted, device pairing; offline-first preserved (lifts NG1 partially). **Depends: Phase 11 / M49 (tombstones + `updatedAt` groundwork).**
- [ ] F9-7 — Web build (PWA): drift WASM backend, notification degradation strategy, file-system access shims (lifts NG2). *Sequence after F9-5 — a web client without sync has no data story.*
- [ ] F9-9 — Audio playback in questions (`audio` column §12.5); TTS read-aloud for accessibility. *Value rises materially if voice mode (catalog #15) is pursued — evaluate the two together.*
- [ ] F9-10 — Multi-profile support on one device: per-profile DB files, profile switcher on splash (lifts NG12)
- [ ] F9-11 — Trainer/org dashboard: shareable progress export (opt-in file-based first, sync-based later); class-level weak-topic aggregation
- [ ] F9-14 — Semantic search: on-device embeddings over stems/explanations, hybrid rank with FTS5 (lifts NG11)
- [ ] F9-8 — Anki `.apkg` import converter. **Deliberately out-of-app**: a separate CLI/repo tool that emits QE-CSV/1 and imports through the normal adapter (NG7 — kept out of the app core to protect scope). Do not fold this into the app.
- [x] F9-13 — ~~Additional UI locales (ru, es, de) + RTL (ar) validation~~ — **superseded: shipped in v1.4.0.** 5 locales live (en, ru, es, de, ar); see the v1.4.0 amendment above.

### Wave B–D candidates (from final_review §4 — catalogued, not scheduled)
- **Wave B:** readiness forecast (#2), weak-topic prediction (#1), study planner (#20), vacation mode (#21), quests (#31), response-time analytics (#39), learning-debt indicator (#40), certification taper (#18 full), renewal tracking (#19)
- **Wave C/D:** OCR intake (#13), PDF extractor (#14), AI validator on staging (#10), QR pack distribution (#45), voice mode (#15), kiosk mode (#48), reference library (#27), engineering calculators (#30)

---

# qeEdu — Initial Implementation Plan & Architecture Contract

**Project:** qeEdu (QualityEdify Education)
**Document:** `docs/qeEdu_initial_plan.md`
**Status:** Approved baseline — Single Source of Truth
**Version:** 1.5.0 (roadmap alignment: Phases 10–12 inserted, Phase 9 re-ordered — see Plan Changelog above)
**Date:** 2026-07-28
**Authors:** Principal Architecture Team (QualityEdify)
**Audience:** AI implementation agent (Google Gemini Antigravity) and human contributors

---

## Document Control

| Field | Value |
|---|---|
| Document version | 1.3.0 |
| Supersedes | 1.2.0 |
| Change policy | **Plan-first.** No code change may contradict this document. If a change is needed, this document is updated and version-bumped FIRST, then code follows. |
| Normative language | RFC 2119: **MUST**, **MUST NOT**, **SHOULD**, **MAY** are used with their standard meanings. |
| Implementation agent | Google Gemini Antigravity (or any coding AI). The agent executes; it does not design. |

### How to use this document (read this first)

1. **This document is a contract, not a suggestion.** Every architectural, product, UX, data, and algorithmic decision required to build qeEdu v1.0 is already made here. The implementation agent MUST NOT make design decisions.
2. **Implement strictly milestone-by-milestone** per Chapter 23. Milestones MUST be executed in order. A milestone is finished only when its Definition of Done is satisfied.
3. **When something is ambiguous** (it should not be), the agent MUST stop and ask the human maintainer. Guessing is prohibited (Chapter 24).
4. **Cross-references** are given as `§chapter.section`. Where a chapter defines a table of values (colors, intervals, XP, routes, error codes), those values are normative constants — copy them exactly.
5. **Only pseudocode/DDL where unavoidable.** Algorithms in Chapter 13 and the schema in Chapter 11 are specified as precise rules and tables; they are part of the contract.

### Glossary

| Term | Definition |
|---|---|
| **Pack** | A learning content unit imported from a CSV file: a set of questions for one certification/subject (e.g., "CSWIP 3.1 — Welding Inspection"). |
| **Question** | A single multiple-choice item: stem, 2–6 options, one or more correct options, explanation, metadata. |
| **Topic / Subtopic** | Hierarchical grouping of questions inside a pack (e.g., Topic "NDT Methods" → Subtopic "Radiography"). |
| **Review** | One answering event for one question, graded by the SRS engine. |
| **SRS** | Spaced Repetition System. qeEdu uses **QE-SR v1** (Chapter 13), a deterministic modified SM-2. |
| **Grade** | The SRS input derived from the user's answer: `again`, `hard`, `good`, `easy` (§13.5). |
| **Due** | A question whose scheduled review date ≤ today. |
| **Weak question** | A question flagged by the weakness detector (§13.8) needing reinforcement. |
| **Mastered** | A question whose retention is proven per §13.9. |
| **Daily Goal** | User-configurable number of reviews per day (default 20) that completes a streak day. |
| **Streak** | Count of consecutive days the Daily Goal was met (§13.12). |
| **XP** | Experience points, the gamification currency (§13.11). |
| **Session** | One continuous learning run built from the queue builder (§13.10). |
| **Leech** | Synonym for a heavily-lapsed weak question (borrowed from Anki terminology). |
| **qc_tools** | The existing QualityEdify Flutter app whose design language qeEdu inherits (Chapter 8). |
| **QE-CSV/1** | The qeEdu CSV pack format, version 1 (Chapter 12). |
| **FTS** | Full-Text Search (SQLite FTS5). |

### Source-analysis note on qc_tools (normative context)

The design system in Chapter 8 was extracted by direct code analysis of
`I:\OneDrive\1. My Soft\flutter_projects\qc_tools` on 2026-07-17. Findings the implementer must know:

- The analyzed working copy contains **no `main.dart`, no `pubspec.yaml`, and no dedicated theme file**; the theme is expressed *implicitly* through widget code (`Theme.of(context).colorScheme.primary`, hard-coded `Colors.deepPurple`, `BorderRadius.circular(5.0)`, panel backgrounds at `primary.withOpacity(0.3)`, dark-surface assumptions such as `Colors.white70` image tinting and white foregrounds).
- There is **no dedicated Profile or Settings screen** in the copy; the closest analogue is `bottomTab_info.dart` (the About/Info page), whose layout conventions (circular logo avatar, ALL-CAPS section headers, radius-5 primary-tinted content blocks, disclaimer block, Telegram contact row) are inherited in §8.13.
- Direct dependencies observed in `pubspec.lock`: `sqflite`, `sqlite3`, `path`, `fl_chart`, `url_launcher`, `cupertino_icons`, `equatable`, `flutter_lints`.
- Consequently, **this document formalizes the implicit qc_tools design language into an explicit token system** (Chapter 8). Where qc_tools is silent (e.g., light theme, elevation scale), this document decides; those decisions are marked "formalized" and are final.

---

# 1. Executive Summary

## 1.1 Purpose

qeEdu is an **open-source, offline-first, cross-platform Flutter application for engineering-certification exam preparation**. It teaches and retains large bodies of factual and procedural knowledge — weld defect acceptance criteria, NDT physics, coating inspection parameters, code clauses — using active recall and spaced repetition, wrapped in a motivating daily-practice loop.

It is the second product in the **QualityEdify (QE) ecosystem**, following qc_tools (an engineering calculator suite). qeEdu must look, feel, and behave like a sibling of qc_tools: same color language, same component shapes, same motion, same tone.

## 1.2 Goals

1. **G1 — Retention, not exposure.** The product's core promise is that a candidate who follows the daily loop retains material until exam day. Every feature must serve long-term retention (Chapter 4).
2. **G2 — Any certification, zero code changes.** All learning content arrives as data (QE-CSV/1 packs, Chapter 12). Adding NACE CIP after CSWIP 3.1 requires authoring a CSV, not touching Dart.
3. **G3 — Offline-first, privacy-first.** 100% of learning functionality works with no network, no account, no telemetry. The user's data never leaves the device unless the user explicitly exports it.
4. **G4 — Ecosystem coherence.** ~~A qc_tools user opening qeEdu should feel instantly at home~~ — **superseded 2026-07-19 (v1.3.0):** the maintainer adopted the v2 "Deep Titanium" redesign (Chapter 8) as a deliberate, from-scratch visual identity; qc_tools visual kinship is no longer a design goal. See Chapter 8 preamble.
5. **G5 — Sustainable open source.** Architecture, docs, and contribution workflows that let strangers add packs, translations, and features safely (Chapter 22).
6. **G6 — Runs everywhere engineers are.** Android and Windows desktop are first-class at v1.0; iOS/macOS/Linux compile-clean and are supported at best-effort; web is deferred (§1.7).

## 1.3 Target audience

Welding inspectors, coating inspectors, NDT technicians, QA/QC engineers, and engineering students preparing for industrial certifications: **CSWIP** (3.0/3.1/3.2), **AWS** (CWI), **API** (510/570/653/1169), **AMPP/NACE** (CIP 1/2, senior corrosion), **ISO** auditor schemes, **ASME** code knowledge, and future schemes. Detailed personas in Chapter 3.

## 1.4 Problem statement

Certification candidates today face:

- **Fragmented material:** question banks live in PDFs, WhatsApp forwards, photocopied dumps. No structure, no scheduling, no feedback.
- **Cramming decay:** candidates binge-read weeks before the exam and forget 70%+ within days (Ebbinghaus forgetting curve). Passing scores demand durable recall of thousands of discrete facts.
- **Generic tools mismatch:** Anki is powerful but hostile to non-technical users, its card model doesn't natively fit 4-option MCQ exam drilling with explanations, and shared decks are of wildly uneven quality. Duolingo-style apps are engaging but closed, non-extensible, and don't cover industrial certifications. Memrise-style mnemonics don't map to code-clause knowledge.
- **Field constraints:** inspectors work on sites and vessels with poor connectivity; a cloud-dependent app is unusable there.

qeEdu solves this with a purpose-built MCQ spaced-repetition engine, an open CSV content standard anyone can author, and a fully offline app.

## 1.5 Business value

qeEdu is free and open source. Its value to QualityEdify:

- **Ecosystem growth:** qeEdu funnels the certification-prep audience toward the QE brand and qc_tools, and vice versa.
- **Community content moat:** an open CSV standard invites trainers and training centers to publish packs; the ecosystem's value compounds with each pack.
- **Reputation:** a polished OSS app is a durable portfolio and trust asset for the QE brand in the inspection industry.
- **Future optionality (explicit non-commitments for v1):** paid curated packs, org dashboards, or sync services could be built later *on top of* the open core without changing it. None of these are designed or provisioned in v1 beyond keeping data structures export-friendly.

## 1.6 Open source philosophy

- **License:** MIT (decision + rationale in §22.1).
- **Open core, open content standard:** the app and the QE-CSV/1 spec are public; anyone may create packs.
- **No dark patterns:** streaks and reminders motivate; they never guilt-trip, paywall, or manipulate. Notifications are opt-in and quiet by default.
- **No telemetry:** zero analytics/tracking SDKs in v1 (§2.6). Crash text is shown to the user for manual reporting, never auto-uploaded.
- **Data freedom:** one-tap full export (backup zip) and full import; CSV in, CSV out.
- **Contribution-friendly:** small files, strict conventions, exhaustive docs (Chapters 22, 24) so drive-by contributors can succeed.

## 1.7 Non-goals (v1.0)

These are explicitly **out of scope**. The implementation agent MUST NOT build, scaffold, stub, or "prepare abstractions for" any of them:

| # | Non-goal | Why excluded |
|---|---|---|
| NG1 | User accounts, login, cloud sync | Offline/privacy-first; huge scope; no backend exists. |
| NG2 | Web deployment | FTS5/notifications/file-system differences; deferred until post-1.0 (§2.10). Codebase must merely avoid *gratuitous* web-incompatibility. |
| NG3 | In-app content authoring/editing of questions | Content is authored in spreadsheets; an in-app editor is a v2 candidate. |
| NG4 | Social features (leaderboards, friends, sharing scores) | Requires backend; conflicts with privacy-first. |
| NG5 | AI-generated questions or AI tutoring | Quality/liability risk in safety-relevant certification domains. |
| NG6 | Payments, subscriptions, ads | Free OSS product. |
| NG7 | Anki `.apkg` import | Different data model; conversion belongs in an external tool. |
| NG8 | Audio/video playback in questions | Reserved CSV columns exist (Chapter 12) but v1 renders text + images only. |
| NG9 | Handwriting/typed free-answer grading | MCQ + true/false only in v1. |
| NG10 | Real-exam simulation timing/proctoring modes | Valuable v2 feature ("Mock Exam mode"); the session engine keeps it possible (§13.14) but no UI/logic is built in v1. |
| NG11 | Semantic/embedding search | FTS5 keyword search only (Chapter 17). |
| NG12 | Multi-user profiles on one device | One local profile in v1. |

## 1.8 Success criteria (v1.0 release gate)

Release 1.0 ships only when ALL of the following are objectively true:

1. **Functional:** every milestone M0–M30 (Chapter 23) is Done per its DoD.
2. **Retention loop complete:** a user can import the bundled sample pack, learn 20 new questions, return next day, and be served the correct SRS queue with correct intervals (verified by the integration test suite of §21.6).
3. **Scale:** the app remains responsive (§19 budgets) with 50,000 imported questions on a mid-range Android phone (4 GB RAM class) and on Windows.
4. **Quality bars:** `flutter analyze` zero warnings; test coverage ≥ 70% lines overall and 100% of the SRS engine decision table (§21.2); zero known P0/P1 bugs.
5. **Accessibility:** Chapter 20 checklist passes (TalkBack walkthrough, keyboard-only desktop walkthrough, 200% font scale, WCAG AA contrast).
6. **Docs:** README, CONTRIBUTING, pack-authoring guide, and this plan are current.
7. **Artifacts:** signed Android APK/AAB and Windows installer (MSIX) produced by CI.

## 1.9 Future vision (post-1.0, informative only)

Ordered candidates — recorded so v1 decisions don't foreclose them, NOT commitments: Mock Exam mode (timed, exam-blueprint weighted); `.qepack` media bundles with audio; in-app pack editor; optional encrypted sync (self-hostable); pack marketplace/registry; web build; Anki-import converter tool (separate repo); org/trainer dashboards. Each requires a plan-document update before any code.

---

# 2. Product Requirements

Requirement IDs are stable and referenced by milestones (Chapter 23) and tests (Chapter 21). Priority: **P0** = v1.0 blocker, **P1** = v1.0 required unless explicitly de-scoped by maintainer, **P2** = v1.0 nice-to-have (only if its milestone exists in Chapter 23).

## 2.1 Functional requirements

### FR-1 Content & Import

| ID | Requirement | Priority |
|---|---|---|
| FR-1.1 | The app SHALL import learning packs from QE-CSV/1 files (Chapter 12) selected via the OS file picker. | P0 |
| FR-1.2 | Import SHALL be wizard-based: pick → validate → report → preview → conflict resolution → progress → summary (Chapter 16). | P0 |
| FR-1.3 | Import SHALL validate every row against §12.6 and present errors/warnings with row numbers and error codes before anything is written. | P0 |
| FR-1.4 | Import SHALL be atomic: either the whole pack imports (minus explicitly skipped rows) or the database is unchanged. | P0 |
| FR-1.5 | Re-importing an updated pack SHALL detect duplicates and default to updating content while preserving learning progress (§16.5). | P0 |
| FR-1.6 | The app SHALL ship with one bundled sample pack (≥ 60 questions, welding-inspection themed) importable in one tap from the empty Library state. | P0 |
| FR-1.7 | Packs SHALL be archivable (hidden from daily queue, data retained) and deletable (with typed confirmation; progress destroyed). | P1 |
| FR-1.8 | The app SHALL export any pack back to QE-CSV/1 (content only, not progress). | P1 |

### FR-2 Learning & Review

| ID | Requirement | Priority |
|---|---|---|
| FR-2.1 | The app SHALL present questions as single-answer MCQ, multiple-answer MCQ, and true/false, per the pack data. | P0 |
| FR-2.2 | Every answer SHALL produce immediate feedback: correct/incorrect marking per option, the explanation text, and the reference field if present. | P0 |
| FR-2.3 | Scheduling SHALL follow QE-SR v1 exactly (Chapter 13). No other algorithm, no tweaks. | P0 |
| FR-2.4 | A Daily Session SHALL be constructible in one tap from Home, containing due reviews + new questions per §13.10. | P0 |
| FR-2.5 | Weak questions SHALL be automatically detected (§13.8), visibly flagged, and drillable in a dedicated Weak Practice mode. | P0 |
| FR-2.6 | Sessions SHALL be abandonable at any time; already-graded answers persist, ungraded questions return to the queue unchanged. | P0 |
| FR-2.7 | The user SHALL be able to practice a chosen pack or topic on demand ("Custom Practice"); such practice grades and schedules normally per §13.13. | P1 |
| FR-2.8 | The user SHALL be able to suspend/unsuspend individual questions (removed from all queues, stats retained). | P1 |
| FR-2.9 | Multiple-answer questions SHALL be graded all-or-nothing (§13.5.3). | P0 |
| FR-2.10 | Option order SHALL be shuffled per presentation with a deterministic seed (§13.4.4), except options like "All of the above" (§13.4.5). | P0 |

### FR-3 Gamification & Motivation

| ID | Requirement | Priority |
|---|---|---|
| FR-3.1 | XP SHALL be awarded per §13.11 (exact values, no invention). | P0 |
| FR-3.2 | Levels SHALL derive from cumulative XP per the §13.11.4 formula. | P0 |
| FR-3.3 | Streaks SHALL be tracked per §13.12, including streak-freeze tokens. | P0 |
| FR-3.4 | Achievements SHALL unlock per the catalog in §14.8 with a celebration bottom sheet. | P1 |
| FR-3.5 | The Home screen SHALL show today's goal progress, streak, due counts, and weak count at a glance. | P0 |

### FR-4 Statistics

| ID | Requirement | Priority |
|---|---|---|
| FR-4.1 | The app SHALL record every review event immutably (review log, §11.4.6). | P0 |
| FR-4.2 | The Stats screen SHALL show the metrics of §14.3–§14.7: activity chart, retention rate, due forecast, topic accuracy, mastery progress, time spent, heatmap. | P1 (heatmap P2) |
| FR-4.3 | All statistics SHALL be computed locally from the review log and daily rollups; no metric may be approximated when exact computation is specified. | P0 |

### FR-5 Notifications

| ID | Requirement | Priority |
|---|---|---|
| FR-5.1 | The app SHALL offer a daily study reminder (local notification) at a user-chosen time, default 19:00, **off until onboarding opt-in**. | P0 |
| FR-5.2 | A streak-at-risk reminder SHALL fire at 21:30 local if streak ≥ 3 and today's goal unmet (§15.4). | P1 |
| FR-5.3 | All notifications SHALL be individually toggleable and respect OS permission state gracefully. | P0 |
| FR-5.4 | Tapping a notification SHALL deep-link to the relevant screen (§9.6). | P1 |

### FR-6 Search & Browse

| ID | Requirement | Priority |
|---|---|---|
| FR-6.1 | The user SHALL browse all questions of a pack, filtered by topic, state, difficulty, weak flag, suspended flag. | P1 |
| FR-6.2 | Full-text search across stems, options, explanations, and tags SHALL return results in < 200 ms for 50k questions (Chapter 17). | P1 |

### FR-7 Data Management

| ID | Requirement | Priority |
|---|---|---|
| FR-7.1 | Full backup: one file (`.qebackup` zip) containing DB export + settings, saved via OS save dialog / share sheet (§16.8). | P0 |
| FR-7.2 | Full restore from `.qebackup`, with explicit destructive-overwrite confirmation. | P0 |
| FR-7.3 | "Reset progress" per pack (typed confirmation), preserving content. | P1 |

### FR-8 Settings, Profile, About

| ID | Requirement | Priority |
|---|---|---|
| FR-8.1 | Settings SHALL expose exactly the options enumerated in §6.10 (no more, no fewer). | P0 |
| FR-8.2 | Profile SHALL show level, XP, streak, freezes, achievements summary, lifetime counters (§6.9). | P1 |
| FR-8.3 | About SHALL replicate the qc_tools InfoPage structure (§8.13): logo, app name, version (from package info), copyright "QualityEdify (QE)", contact block (Telegram + GitHub), disclaimer block, open-source licenses page link. | P0 |

## 2.2 Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-1 | **Determinism.** Given identical DB state, settings, and clock, every engine (SRS, queue, XP, stats, validation) produces identical output. All "randomness" is seeded per §13.4.4. This is what makes the app testable and the AI-built code verifiable. |
| NFR-2 | **Crash-free sessions.** Any single subsystem failure (import, notification, chart) degrades gracefully (Chapter 18); the learning loop must never be blocked by a non-learning feature. |
| NFR-3 | **Data integrity.** All multi-row writes are transactional. A power-loss during import or review must never corrupt the DB (SQLite WAL + transactions). |
| NFR-4 | **Code quality.** `flutter analyze` clean at every milestone; lints per §10.13; file/function size caps per §24. |
| NFR-5 | **Documentation parity.** Public APIs of `core/` and all engines carry dartdoc comments; behavior matches this plan. |

## 2.3 Performance requirements

Normative budgets (verified in M28, see also Chapter 19):

| ID | Budget |
|---|---|
| PERF-1 | Cold start to interactive Home: ≤ 2.0 s on a 2022 mid-range Android (e.g., Snapdragon 680 class); ≤ 1.5 s on Windows. |
| PERF-2 | Tap answer → visual feedback: ≤ 100 ms. |
| PERF-3 | Question → next question transition: ≤ 250 ms including animation. |
| PERF-4 | Import of 10,000-row CSV: ≤ 30 s, UI thread never janks (parse/validate off the main isolate). |
| PERF-5 | Search keystroke → results (50k questions): ≤ 200 ms after 300 ms debounce. |
| PERF-6 | Stats dashboard render (1 year of history): ≤ 500 ms. |
| PERF-7 | Peak RAM: ≤ 400 MB with 50k questions imported (questions are paged, never fully loaded). |
| PERF-8 | Database size: ≤ ~1 KB/question ex-media (soft target; verified informationally). |

## 2.4 Accessibility requirements

Summary (full spec Chapter 20): WCAG 2.1 AA contrast in both themes; full TalkBack/Narrator operability of the learning loop; complete keyboard operation on desktop with the shortcut map of §20.4; minimum 48×48 dp touch targets; text scaling to 200% without loss of function; reduced-motion setting disables staggered/celebration animations.

## 2.5 Offline requirements

| ID | Requirement |
|---|---|
| OFF-1 | Every v1 feature works with radios off. The app makes **zero** network calls except when the user explicitly taps an outbound link (Telegram/GitHub) which opens the OS browser. |
| OFF-2 | No feature may degrade because of airplane mode — no timeouts, no cached-state warnings. |
| OFF-3 | The `INTERNET` permission is not requested on Android (url_launcher hands off to the browser; verify manifest in M29). |

## 2.6 Security & privacy requirements

| ID | Requirement |
|---|---|
| SEC-1 | No analytics, tracking, ads, or crash-reporting SDKs. |
| SEC-2 | All data in app-private storage; backups are written where the user chooses, or to Download/QeEdu when the phone gives the app no storage folder of its own. |
| SEC-3 | CSV import treats content as untrusted data: no formula evaluation, no HTML rendering, size caps (§16.7), path traversal impossible (no archive extraction in v1). |
| SEC-4 | No dynamic code loading; no eval of pack content. |
| SEC-5 | Dependencies restricted to the approved list (§10.4); adding any dependency requires a plan update first. |

## 2.7 Scalability requirements

50,000 questions / 100 packs / 500,000 review-log rows / 3 years of daily stats must stay within all §2.3 budgets. Scaling is achieved via indexes (§11.6), paged queries (§19.3), and rollup tables (§14.2) — not via caching layers invented ad hoc.

## 2.8 Localization requirements

| ID | Requirement |
|---|---|
| L10N-1 | All user-facing strings via Flutter gen_l10n ARB files from M27 onward; English (`en`) is the only shipped locale in v1. |
| L10N-2 | Layouts must not assume string lengths (no fixed-width text containers). |
| L10N-3 | Pack content language is independent of UI language; the pack `language` metadata is stored and displayed but does not switch the UI. |
| L10N-4 | Dates/numbers formatted via `intl` with the device locale. |
| L10N-5 | RTL: no hardcoded left/right — use `EdgeInsetsDirectional`/`start`/`end` so future RTL locales work. |

## 2.9 Platform requirements — Mobile / Desktop / Web

**Android (P0):** minSdk 26 (Android 8.0), target latest stable SDK; portrait-primary phone UI; tablet uses ≥ 600 dp adaptive rules (§8.13); exact-alarm and notification permissions handled per §15.6.

**Windows (P0):** resizable window, default 1100×750, minimum 800×600; NavigationRail replaces bottom bar ≥ 840 dp (§8.12); full keyboard map (§20.4); MSIX packaging.

**iOS / macOS / Linux (P1, best-effort):** must compile and pass tests in CI where runners allow; no platform-specific UI work in v1 beyond what Flutter provides; notification setup guarded by capability checks.

**Web (deferred, NG2):** do not add web-specific code; avoid gratuitous incompatibilities (`dart:io` usage is confined to the data layer and platform services, never in widgets).

---

# 3. User Personas

Each persona defines: context, goals, frustrations, and — normatively — **which flows they exercise**, so milestones can name their QA walkthroughs after personas.

## 3.1 P-ENG "Sanjar" — Practicing QA/QC Engineer

Mid-career QA/QC engineer at an oil & gas fabrication yard. Android phone, 15–30 min/day in fragmented breaks. Preparing for CSWIP 3.1 renewal while working full-time.
**Goals:** pass on the first attempt; study without planning overhead. **Frustrations:** PDF dumps with no feedback; forgetting what he studied two weeks ago; site has no signal.
**Primary flows:** onboarding → import pack from a colleague's file → Daily Session every day → streak maintenance → weak-question drills the last two weeks before the exam.
**Design consequences:** one-tap Daily Session from Home (FR-2.4); aggressive offline (OFF-1); short-session friendliness (session resumable/abandonable, FR-2.6).

## 3.2 P-STU "Aigerim" — Engineering Student

Final-year materials-science student, first certification (AWS CWI fundamentals). Highly motivated by gamification; heavy Duolingo user. Mid-range Android phone.
**Goals:** structure and motivation over months. **Frustrations:** doesn't know *what* to study each day; loses momentum.
**Primary flows:** onboarding with goal setup → daily reminders → XP/levels/achievements → stats review weekly.
**Design consequences:** goal setup in onboarding (§7.2); visible XP/level/streak on Home; achievement celebrations (FR-3.4); friendly empty states.

## 3.3 P-INS "Viktor" — Senior Inspector, Reluctant Tech User

25-year piping inspector adding API 570. Large fonts, dislikes clutter, will not read manuals.
**Goals:** open app → practice → close app. **Frustrations:** tiny text, hidden gestures, nag screens.
**Primary flows:** Daily Session only; Settings → larger text; ignores stats.
**Design consequences:** 200% font-scale support (Chapter 20); no gesture-only affordances (every action has a visible button); reminders easy to disable; About/disclaimer identical in spirit to qc_tools (trust carryover).

## 3.4 P-TRA "Elena" — Trainer / Training-Center Instructor

Runs CSWIP prep courses; authors question banks in Excel.
**Goals:** distribute her question bank to students as a file; update it mid-course without destroying student progress. **Frustrations:** proprietary formats; students on mixed devices.
**Primary flows:** authors QE-CSV/1 in Excel (spec §12) → exports CSV → sends via messenger → students import; ships v2 of the pack (FR-1.5 progress-preserving update).
**Design consequences:** forgiving CSV validation with precise row-level errors (§12.6); pack `version` semantics (§12.4); pack-authoring guide doc (M30).

## 3.5 P-CAN "Dmitry" — Full-Time Certification Candidate

Between jobs, studying NACE CIP 1 full-time for 6 weeks, 3–4 h/day. Uses Windows laptop at home, phone outside.
**Goals:** high daily volume; deep stats; exam-readiness signal. **Frustrations:** apps that cap daily study or hide their scheduling logic.
**Primary flows:** desktop-heavy custom practice + daily sessions on both devices (manual backup/restore to move data, FR-7.1/7.2); watches retention & mastery stats; raises daily new-question limit in Settings.
**Design consequences:** desktop keyboard flow (§20.4); configurable limits (§6.10); manual backup/restore prominent; due-forecast chart (§14.5).

## 3.6 P-PWR "Timur" — Power User / Anki Refugee

Knows SM-2 by heart. Will inspect the algorithm and files.
**Goals:** verify the scheduler is sane; tune it; bulk-manage questions. **Frustrations:** black-box algorithms; data lock-in.
**Primary flows:** reads QE-SR v1 spec in repo docs; tunes learning settings (§6.10.2); browses/suspends questions; exports CSV; inspects backup contents.
**Design consequences:** algorithm documented publicly (Chapter 13 mirrored into repo docs at M30); settings expose the §13 tunables ONLY (no hidden knobs, no extra knobs); clean export formats.

## 3.7 P-OSS "Marta" — Open-Source Contributor

Flutter developer, no inspection background, wants a good-first-issue.
**Goals:** clone, run, test, contribute a small fix within an evening. **Frustrations:** repos with tribal knowledge, broken tests, giant files.
**Primary flows:** README quickstart → `flutter test` → picks a labeled issue → PR gated by CI.
**Design consequences:** everything in Chapters 10, 21, 22, 24: strict structure, small files, deterministic tests, templates, CI.

### 3.8 Persona → feature traceability

| Feature area | ENG | STU | INS | TRA | CAN | PWR | OSS |
|---|---|---|---|---|---|---|---|
| Daily Session | ●●● | ●●● | ●●● | ● | ●●● | ●● | — |
| Import wizard | ●● | ● | ● | ●●● | ●● | ●● | ● |
| Gamification | ● | ●●● | — | — | ● | — | — |
| Statistics | ● | ●● | — | ● | ●●● | ●●● | — |
| Weak practice | ●●● | ● | ●● | — | ●●● | ●● | — |
| Backup/restore | ● | — | — | — | ●●● | ●● | — |
| Settings depth | ● | ● | ●(font) | — | ●● | ●●● | — |
| Desktop | — | — | — | ● | ●●● | ●● | ●● |

(●●● primary, ●● regular, ● occasional, — unused.)

---

# 4. Learning Philosophy

This chapter is the *why* behind Chapter 13's *how*. The implementation agent must not re-derive or "improve" pedagogy; it is settled here.

## 4.1 Why Active Recall

Passively re-reading material produces recognition, not recall; exams demand recall. Retrieval practice (the "testing effect", Roediger & Karpicke 2006) is among the most robust findings in learning science: attempting to retrieve an answer strengthens the memory trace far more than restudying. Therefore qeEdu's *only* study mode is answering questions. There is deliberately no "flashcard flip" passive mode, no document reader, no highlight feature. Every interaction is a retrieval attempt followed by feedback (the explanation), which converts errors into corrective encoding.

**Consequences:** the question card UI (§6.7) always requires a committed answer before revealing anything; there is no "show answer" button that skips answering (unlike Anki). Skipping a question is possible but is not graded and confers no XP.

## 4.2 Why Spaced Repetition

Memories decay exponentially (Ebbinghaus). Reviewing just before forgetting resets the curve with a longer half-life each time (spacing effect; expanding-interval rehearsal). A scheduler that spaces reviews per-item outperforms any fixed revision timetable, and it converts an impossible task ("re-read 3,000 questions weekly") into a bounded daily queue. qeEdu uses QE-SR v1, a deterministic modified SM-2 (Chapter 13), because SM-2:

- is proven at scale (Anki's core),
- is simple enough to implement exactly and test exhaustively (NFR-1),
- degrades gracefully when users take days off (overdue handling §13.7.5).

Rejected: FSRS (superior retention modeling but a trained-parameter model — heavier, harder to make deterministic and explain; a v2 candidate), Leitner boxes alone (too coarse for multi-month horizons), fixed-interval drilling (ignores item difficulty).

## 4.3 Why weak-question reinforcement

In SM-2, a chronically failed item ("leech") silently consumes reviews forever. For exam prep this is exactly backwards: the weakest 10% of items are where marks are lost. qeEdu therefore *promotes* struggling items into a visible **Weak** set (§13.8) with: a badge on Home, a dedicated Weak Practice mode, priority injection into daily sessions, and a targeted reminder (§15.4). The user always knows what to fix, and fixing it (3 consecutive correct) visibly clears the flag — a deliberate mastery-restoration loop.

## 4.4 Why streaks

Retention depends on *daily* engagement more than session length; a 15-minute daily habit beats a 3-hour weekly binge (spacing again). Streaks convert the abstract "study daily" into a concrete, loss-avers e token. qeEdu's streak design is deliberately humane: the goal is configurable and small by default (20 reviews); **streak freezes** (§13.12.4) forgive the occasional missed day, because punishing a sick day destroys motivation and trust; the reminder tone is factual, never guilt-tripping (§15.8 copy rules).

## 4.5 Why daily learning (the Daily Session)

Choice paralysis kills study time ("what should I do today?"). The Daily Session answers it in one tap: the queue builder (§13.10) mixes due reviews (highest retention value), weak reinforcement, and a capped trickle of new questions (sustainable growth). The cap on new questions (default 15/day) is pedagogy, not a limitation: uncapped intake creates a review avalanche 1–6 days later that causes churn.

## 4.6 Why XP

XP makes invisible progress visible. Retention gains are imperceptible day-to-day; XP is the immediate, honest proxy ("you did the work"). qeEdu's XP (§13.11) rewards *correct retrieval* most, participation slightly (an incorrect answer with a read explanation still has learning value), and consistency via streak multipliers — never speed alone (speed pressure induces guessing, which poisons SRS grading).

## 4.7 Why achievements

Achievements (catalog §14.8) mark milestones XP can't: first pack imported, first weak question cured, 30-day streak, a topic mastered. They provide narrative structure over months of study and celebrate *behaviors we want repeated* (curing weaknesses, consistency, finishing packs). They are strictly local, non-comparative (no leaderboards, NG4).

## 4.8 Why reminders

Habit formation needs a trigger. An opt-in daily reminder at a self-chosen time (implementation §15) is the trigger; the streak-at-risk evening reminder is the safety net. Rules: opt-in only, quiet, max 2 notifications/day (§15.7), one-tap deep link into the Daily Session — from intention to first question in < 3 seconds.

## 4.9 How every feature maps to retention

| Feature | Retention mechanism |
|---|---|
| MCQ answering | Retrieval practice (testing effect) |
| Explanations after answer | Immediate corrective feedback / elaborative encoding |
| QE-SR scheduling | Spacing effect, expanding intervals |
| New-question cap | Sustainable load → habit survival |
| Weak set + drills | Deliberate practice on the hardest items |
| Option shuffling | Prevents position memorization, forces semantic recall |
| Streak + freezes | Daily habit with humane failure tolerance |
| XP/levels | Immediate progress signal → session completion |
| Achievements | Long-horizon narrative motivation |
| Reminders | Habit trigger |
| Stats (retention, mastery) | Metacognition: users trust and continue what they can see working |
| Mock-exam (future NG10) | Transfer-appropriate processing (deferred) |

---

# 5. Complete Feature Inventory

Every v1 feature. Columns: Priority (P0/P1/P2 as §2), Complexity (S < ½ day, M ≈ 1 day, L ≈ 2–3 days, XL > 3 days — one AI session ≈ one M unit), Dependencies (feature IDs), Milestone (Chapter 23).

## 5.1 Foundation

| ID | Feature | Purpose | Pri | Cx | Deps | MS |
|---|---|---|---|---|---|---|
| F-01 | Project scaffold + CI | Repo, lints, CI gates — everything else hangs on this | P0 | M | — | M0 |
| F-02 | Design system core (theme, tokens, base widgets) | qc_tools visual language as reusable code | P0 | L | F-01 | M1 |
| F-03 | App shell + navigation (tabs, router) | Skeleton every feature plugs into | P0 | M | F-02 | M2 |
| F-04 | Settings service + Appearance settings | Persisted preferences; theme switching proves the pipe | P0 | M | F-03 | M3 |
| F-05 | Database layer (Drift schema v1 + DAOs) | All persistence | P0 | L | F-01 | M4 |

Risks: F-02 drift from qc_tools look (mitigate: §8 tokens are exact); F-05 schema churn (mitigate: schema frozen in §11, changes need plan update). Future: F-02 grows tokens only via plan updates.

## 5.2 Content pipeline

| ID | Feature | Purpose | Pri | Cx | Deps | MS |
|---|---|---|---|---|---|---|
| F-10 | CSV parser + validator (pure Dart) | QE-CSV/1 ingestion, exhaustive validation | P0 | L | F-01 | M5 |
| F-11 | Import wizard UI | Guided, safe import | P0 | L | F-10, F-05, F-03 | M6 |
| F-12 | Conflict resolution + re-import updates | Trainer workflow (P-TRA) | P0 | M | F-11 | M7 |
| F-13 | Large-file import (isolate, chunked, progress) | 10k+ rows without jank | P1 | M | F-11 | M7 |
| F-14 | Pack export to CSV | Data freedom | P1 | S | F-05 | M23 |
| F-15 | Bundled sample pack + one-tap install | First-run success | P0 | S | F-11 | M24 |

Risks: malformed real-world CSVs (mitigate: §12.6 error codes + forgiving warnings); Excel encoding quirks (mitigate: BOM handling §12.2). Future: `.qepack` media bundles (v1.1, spec reserved §12.9).

## 5.3 Library & browsing

| ID | Feature | Purpose | Pri | Cx | Deps | MS |
|---|---|---|---|---|---|---|
| F-20 | Pack library list | Manage packs, entry to learning | P0 | M | F-05 | M8 |
| F-21 | Pack detail (topics, progress, actions) | Per-pack hub | P0 | M | F-20 | M8 |
| F-22 | Question browser (filters, paging) | Power-user inspection | P1 | M | F-21 | M9 |
| F-23 | Question preview sheet | Inspect one question incl. state | P1 | S | F-22 | M9 |
| F-24 | Full-text search | Find any question fast | P1 | M | F-22 | M22 |
| F-25 | Archive / delete / reset-progress pack actions | Lifecycle management | P1 | S | F-21 | M8 |

## 5.4 Learning core

| ID | Feature | Purpose | Pri | Cx | Deps | MS |
|---|---|---|---|---|---|---|
| F-30 | QE-SR v1 engine (pure Dart) | The scheduler — heart of the app | P0 | L | F-01 | M10 |
| F-31 | Queue builder + session runtime state machine | Deterministic session construction/flow | P0 | L | F-30, F-05 | M11 |
| F-32 | Session UI (question card, options, reveal, progress) | The screen users live in | P0 | XL | F-31, F-02 | M12 |
| F-33 | Session summary screen | Closure + XP celebration | P0 | M | F-32 | M13 |
| F-34 | Weak-question engine + Weak Practice mode | §4.3 reinforcement loop | P0 | M | F-31 | M15 |
| F-35 | Custom Practice (pack/topic scoped) | On-demand drilling | P1 | M | F-32 | M15 |
| F-36 | Suspend/unsuspend question | Noise control | P1 | S | F-22 | M9 |

Risks: F-32 is the largest UI surface — split strictly per M12's file list; F-30 correctness (mitigate: 100% decision-table coverage §21.2).

## 5.5 Motivation layer

| ID | Feature | Purpose | Pri | Cx | Deps | MS |
|---|---|---|---|---|---|---|
| F-40 | XP + levels | §4.6 | P0 | M | F-31 | M13 |
| F-41 | Streaks + daily goal + freezes | §4.4 | P0 | M | F-31 | M16 |
| F-42 | Home/Today dashboard | One-tap daily loop | P0 | L | F-40, F-41 | M14 |
| F-43 | Achievements engine + gallery + celebration sheet | §4.7 | P1 | M | F-40 | M19 |
| F-44 | Level-up / achievement celebration effects | Delight (reduced-motion aware) | P2 | S | F-43 | M19 |

## 5.6 Statistics

| ID | Feature | Purpose | Pri | Cx | Deps | MS |
|---|---|---|---|---|---|---|
| F-50 | Review log + daily rollups | Ground truth for all stats | P0 | M | F-31 | M17 |
| F-51 | Stats dashboard (core tiles + activity chart) | Metacognition | P1 | M | F-50 | M17 |
| F-52 | Detail charts (retention, forecast, topics, time) | Deep insight | P1 | L | F-51 | M18 |
| F-53 | Activity heatmap (year grid) | Habit visualization | P2 | M | F-51 | M18 |

## 5.7 System features

| ID | Feature | Purpose | Pri | Cx | Deps | MS |
|---|---|---|---|---|---|---|
| F-60 | Notification engine (schedule/cancel/reschedule) | §4.8 triggers | P0 | L | F-04 | M20 |
| F-61 | Profile page | Identity & progress hub | P1 | M | F-40, F-43 | M21 |
| F-62 | Backup/restore (.qebackup) | Data safety & device moves | P0 | L | F-05 | M23 |
| F-63 | Onboarding (3 screens + goal + reminder opt-in) | First-run activation | P0 | M | F-42 | M24 |
| F-64 | About page + OSS licenses | §8.13 parity, legal | P0 | S | F-02 | M21 |
| F-65 | Desktop adaptation (rail, shortcuts, window) | P-CAN desktop flow | P1 | L | F-42 | M25 |
| F-66 | Accessibility pass | Chapter 20 | P0 | L | all UI | M26 |
| F-67 | Localization scaffolding (ARB extraction) | §2.8 | P1 | M | all UI | M27 |
| F-68 | Performance hardening + 50k QA | §2.3 budgets | P0 | M | all | M28 |
| F-69 | Release engineering (icons, splash, signing, MSIX) | Shippability | P0 | M | all | M29 |
| F-70 | OSS docs & community files | Chapter 22 | P0 | M | — | M30 |

## 5.8 Explicitly rejected features (do not build)

In addition to §1.7 non-goals: custom fonts download, in-app update checker, "rate this app" prompts, A/B testing hooks, feature flags service, plugin system, generic "sync adapter" interfaces, abstract "gamification framework" (XP/streak/achievements are three concrete modules), theming beyond light/dark (no custom accent picker in v1).

---

# 6. Information Architecture

This chapter enumerates **every** screen, dialog, bottom sheet, menu, and state in v1.0. If a surface is not listed here, it does not exist and MUST NOT be built. Route paths are defined in §9.3; visual specs in Chapter 8. Screen IDs (`S-xx`), dialog IDs (`D-xx`), and sheet IDs (`B-xx`) are referenced throughout the plan.

## 6.1 Top-level structure

Root shell with 4 destinations (bottom `NavigationBar` on < 840 dp; `NavigationRail` ≥ 840 dp, §8.12):

1. **Home** (S-10) — today's loop.
2. **Library** (S-20) — packs & content.
3. **Stats** (S-40) — statistics.
4. **Profile** (S-50) — identity, achievements, settings entry.

Full-screen flows pushed **above** the shell (no tabs visible): Session (S-30), Session Summary (S-31), Import Wizard (S-25), Onboarding (S-01).

## 6.2 S-00 Splash / bootstrap

- Native splash (flutter_native_splash, deep-purple background + logo) while the engine initializes (DB open + migrate, settings load, notification reschedule).
- On error: S-90 fatal error screen (§6.13). On success: S-01 if `onboardingCompleted == false`, else S-10.
- No artificial delay; no animation beyond the native splash.

## 6.3 S-01 Onboarding (3 pages + setup, full-screen, skippable)

- **Page 1 "Learn":** illustration + value proposition (retention promise). Button: Next.
- **Page 2 "Remember":** how spaced repetition works in one paragraph + interval graphic.
- **Page 3 "Setup":** two controls only — Daily Goal selector (10/20/30/50 reviews, default 20) and reminder opt-in (time picker, default 19:00, initially off). Button: "Start learning".
- "Skip" (top-right) on every page → applies defaults, marks complete, → S-10.
- Completing → sets `onboardingCompleted`, schedules reminder if opted in, → S-10.
- Re-entry: Settings → "Replay onboarding" (does not reset settings).
- States: none (static content). Back button: page-back; on page 1, exits app (Android) — never returns to splash.

## 6.4 S-10 Home ("Today")

Layout top→bottom (phone):

1. **Greeting header:** "Good morning/afternoon/evening" + streak chip (flame icon + count; grey if 0; shows freeze icon when a freeze is armed and today unmet).
2. **Daily Goal card** (hero, QePanel): circular progress ring (reviews done today / goal), XP earned today, primary CTA button — states: "Start daily session" (queue non-empty) / "Continue session" (paused session exists) / "Goal complete — practice more?" (goal met) / "All caught up" (nothing due, no new available; shows tomorrow's forecast count).
3. **Due summary row:** three stat tiles — Due now / New available / Weak. Tapping Weak → S-33 setup scoped to weak.
4. **Weak questions card:** shown only if weakCount > 0. "N weak questions need attention" + "Practice weak" button → Weak Practice session.
5. **Continue-learning list:** up to 3 in-progress packs (progress bar, due count each) → S-21.
6. **Achievement teaser:** nearest incomplete achievement with progress (e.g., "Streak 7: 5/7 days") → S-51.

States: **loading** (skeleton tiles, §8.10); **empty** (no packs: illustration + "Import your first pack" → S-25, + "Try the sample pack" one-tap install (F-15)); **error** (inline QeErrorState with retry, §6.13).
App bar: title "qeEdu", no actions (settings lives in Profile). Pull-to-refresh: none (data is local & reactive).

## 6.5 Library

### S-20 Pack list
- App bar: "Library", actions: Search (→ S-24), Import (+ icon → S-25).
- List of QePackCards: title, certification chip, question count, progress bar (mastered %), due badge, weak badge. Overflow menu per card (⋮): Practice, Details, Export CSV, Archive/Unarchive, Reset progress (→ D-05), Delete (→ D-04).
- Sections: Active packs; collapsed "Archived (n)" section at bottom.
- States: loading skeleton ×3; empty (same CTA pair as Home-empty); error inline.

### S-21 Pack detail
- Header: title, certification, version, author, language, imported/updated dates, description (expandable), counts (total/new/learning/review/mastered/weak/suspended) as chip row + stacked progress bar.
- Actions row: **Practice this pack** (primary), Custom practice (→ B-03 config sheet).
- Topic list: per-topic rows (name, question count, mastery %, weak count) → tap → S-22 filtered to topic.
- Overflow (⋮): same as card menu on S-20.
- States: error if pack deleted while open → pop with snackbar.

### S-22 Question browser
- Scoped to pack (optionally pre-filtered by topic). App bar: pack title, search field toggle, filter icon (→ B-01).
- Filter bottom sheet B-01: state (multi-select chips: New/Learning/Review/Mastered), flags (Weak, Suspended), difficulty (1–5 range), topic (dropdown). Apply/Reset buttons.
- Paged list (50/page infinite scroll) of QeQuestionRows: truncated stem (2 lines), state chip, difficulty dots, weak/suspended icons.
- Tap row → B-02 Question preview sheet.
- States: loading page shimmer; empty-after-filter ("No questions match — Reset filters"); error inline.

### B-02 Question preview sheet (modal bottom sheet, 90% height)
- Full stem, options with correct ones marked, explanation, reference, tags, difficulty; scheduling block (state, due date, interval, ease, lapses, last review); action buttons: Suspend/Unsuspend, Reset this question (→ D-06).

### S-24 Search
- Full-screen: search field (autofocus), scope selector (All packs / this pack), same filter sheet B-01; results as S-22 rows grouped by pack; highlights matched terms.
- States: idle (recent searches, max 10, local); searching (progress line); empty ("No results for '…'"); error inline.

### S-25 Import wizard (full-screen stepper — steps fixed)
1. **Pick:** drop-zone card (desktop drag-and-drop + browse button; mobile: browse). Accepts `.csv`. Shows file name/size after pick.
2. **Validate:** progress bar (rows processed); then **Validation report**: pack metadata preview (title/cert/version/language/count), error list and warning list (row, code, message, offending value) each collapsible; buttons: Back, Continue (disabled if any errors — errors must be fixed in the source file; warnings allow continue).
3. **Preview & conflicts:** first 10 questions rendered as compact cards; if the pack already exists (§16.5): conflict panel with radio choice — Update pack, keep my progress (default) / Replace pack, reset progress / Import as new copy. Shows delta summary (n added / n changed / n removed / n unchanged).
4. **Import:** determinate progress + row counter; Cancel button (→ rollback, D-03 confirm).
5. **Summary:** success card (imported/updated/skipped counts, warnings recap), buttons: "Open pack" (→ S-21) / "Done" (→ S-20).
- Abandoning the wizard before step 4 writes nothing. States: file-read error, oversized file (§16.7), zero-valid-rows — all render as step-2 error states with Back.

## 6.6 Learning session

### S-33 Session setup (only for Custom/Weak practice; Daily Session skips this)
Bottom sheet B-03: scope summary (pack/topic/weak), session size stepper (5–100, default 20), "include new questions" toggle (custom practice only). CTA: Start.

### S-30 Session screen (full-screen, portrait-locked on phones… **no**: orientation free, layout adaptive)
Structure top→bottom:
1. **Header row:** Close (×) → D-01 if ≥ 1 ungraded answer this run else pop; linear progress bar (position/total); counter "7/20".
2. **Question area:** topic breadcrumb (pack › topic, small), stem (selectable text), optional image (v1: only if bundled sample provides asset — CSV image column parsed but not rendered until v1.1; see §12.8), difficulty dots.
3. **Options list:** QeOptionTiles (A–F). Single-answer: tap = select (radio behavior). Multi-answer: checkboxes + "Confirm" button. True/false: two tiles.
4. **Answer phase** (after commit): options recolor (correct = success tint, chosen-wrong = error tint); explanation card slides in (§8.11 motion) with explanation + reference + "Why you see this" interval note ("Next review in 3 days"); grade auto-derived (§13.5) — **no manual Again/Hard/Good/Easy buttons** (decision §13.5.6); footer button "Next" (or "Finish" on last).
5. **Footer utilities:** flag icon (toggles weak-flag manually §13.8.5), suspend icon (→ confirm D-07).
- Back gesture/Esc = same as Close. Session state persists every answer (§13.10.6): process death → "Continue session" on Home.
- States: queue-exhausted mid-session (all remaining suspended) → jump to S-31; DB error → QeErrorState full-screen with "Save & exit".

### S-31 Session summary
- Confetti burst (skipped when reduced motion, §8.11.5).
- Cards: Accuracy (n/m, %), XP earned (with streak multiplier breakdown), streak status ("Day 12 ✓" or progress toward goal), state changes (x graduated, y mastered, z now weak), weakest question of the session (tap → B-02).
- Buttons: "Back to Home" (primary), "Practice weak now" (if any new weak).
- If Daily Goal crossed during session: goal-met banner at top; if level-up: B-04; achievements: B-05 (queued sequentially, §14.8.4).

### B-04 Level-up sheet: new level number, XP to next, single "Nice" button.
### B-05 Achievement sheet: badge art (icon-based), name, description, "Nice" button. Multiple unlocks queue one at a time.

## 6.7 S-40 Stats dashboard

- Tiles grid (2-col phone, 4-col desktop): Streak (current/best), Retention rate (30 d), Reviews today/total, Time studied (7 d), Mastered count, Weak count.
- **Activity chart** (bar, last 14 days, fl_chart): reviews/day colored by goal-met.
- **Due forecast** (bar, next 14 days).
- Section links → S-41 Retention detail (line chart 90 d + mature/young split), S-42 Topic accuracy (per-pack table, weakest first), S-43 Time & velocity (time/day, new-mastered/week), S-44 Heatmap (P2: 26-week grid).
- States: <7 days of data → "Keep learning — charts unlock as you go" placeholders per chart; loading skeleton; error inline per card (one failed chart never blanks the screen, NFR-2).

## 6.8 S-51 Achievements gallery

Grid of badges (locked = greyed + progress bar, unlocked = colored + date). Tap → B-05 (read-only variant). Grouped: Consistency / Mastery / Volume / Collection (§14.8).

## 6.9 S-50 Profile

- Header: avatar (initial-letter disc, no photo in v1), editable display name (inline edit → D-08 text field dialog, default "Learner"), Level ring + XP progress to next level.
- Streak block: current, best, freezes owned (n/2).
- Lifetime counters: total reviews, total time, questions mastered, packs completed.
- Achievements strip (last 3 unlocked + "All" → S-51).
- List items: Settings (→ S-60), About (→ S-70).

## 6.10 S-60 Settings (single scrolling page with section headers, qc_tools ALL-CAPS style)

**GENERAL:** Daily Goal (10/20/30/50/custom 5–200); New questions per day (0–50, default 15); Replay onboarding.
**LEARNING (§13 tunables ONLY):** Session size default (5–100, def 20); Hesitation threshold seconds (10–60, def 25); Fast-answer threshold seconds (3–15, def 6); Max interval days (30–730, def 365); Weak-question injection % (0–40, def 20); Learning steps preset (Standard `[same-session, 10m, 1d]` / Gentle `[same-session, 1d]` — two presets only, no free editing).
**NOTIFICATIONS:** Daily reminder toggle + time; Streak-at-risk toggle; Weekly summary toggle (default off). Disabled-state explainer + "Open system settings" when OS permission denied.
**APPEARANCE:** Theme (System/Dark/Light, default System); Reduce motion toggle (also honors OS setting; OR-logic).
**DATA:** Create backup; Restore backup (→ D-09 destructive confirm); Export pack… (pack picker → CSV); Storage usage line (DB file size).
**ABOUT (section = link):** → S-70.
Every row: title + current value subtitle; taps open inline pickers (B-06 generic radio-list bottom sheet / time picker / stepper dialog D-10).

## 6.11 S-70 About

Per §8.13, mirroring qc_tools InfoPage: logo avatar; "qeEdu — Certification Learning" + version/build (package_info_plus); copyright "© 2026 QualityEdify (QE)"; CONTACT block (Telegram `t.me/QualityEdify`, GitHub repo link — url_launcher, external browser); DISCLAIMER block (adapted text: content packs are community-provided; not affiliated with certification bodies; no guarantee of exam outcomes); "Open-source licenses" → Flutter `LicensePage` themed to §8.

## 6.12 Dialog inventory (all `AlertDialog`, specs §8.9)

| ID | Title | Body | Actions (right-primary) |
|---|---|---|---|
| D-01 | Leave session? | Progress on answered questions is saved. | Keep learning / Leave |
| D-02 | (reserved) | — | — |
| D-03 | Cancel import? | Nothing has been saved yet. | Continue import / Cancel import |
| D-04 | Delete pack? | Deletes N questions **and all progress**. Type pack name to confirm. (text field) | Cancel / Delete (destructive, enabled on exact match) |
| D-05 | Reset progress? | Learning history for "X" resets; content kept. | Cancel / Reset (destructive) |
| D-06 | Reset this question? | Its schedule and history reset. | Cancel / Reset |
| D-07 | Suspend question? | It leaves all queues until unsuspended. | Cancel / Suspend |
| D-08 | Display name | (text field, 1–30 chars) | Cancel / Save |
| D-09 | Restore backup? | Replaces **all** current data. This cannot be undone. | Cancel / Restore (destructive) |
| D-10 | (generic numeric stepper dialog for custom goal/limits) | slider+field | Cancel / Save |
| D-11 | Notification permission rationale | Why we ask; only shown before first OS prompt. | Not now / Allow |

Destructive actions use `colorScheme.error` for the confirming button. Every dialog is dismissible via barrier tap/Esc **except** D-04 and D-09 (explicit cancel required).

## 6.13 Global states

- **QeEmptyState** (§8.8): icon, one-line title, one-line hint, optional CTA. Every list screen defines its variant (given above).
- **QeErrorState:** icon, human message (§18.5 catalog), "Try again" where a retry exists; error details expandable (exception type + code) for bug reports.
- **QeLoading:** skeleton shimmer for lists/tiles; centered `CircularProgressIndicator` only for full-screen blocking ops (import step 4, restore).
- **Snackbars:** transient confirmations only (archived, exported, suspended, backup created — with "Undo" where §16/§13 define one). Never for errors that need action (those get dialogs/inline states). Max width 600 on desktop.
- **S-90 Fatal error screen:** logo, "Something went wrong starting qeEdu", error code, "Copy details" + "Retry" buttons. Shown only on bootstrap failure.

## 6.14 Menus & toolbars

- No hamburger/drawer anywhere (decision: shallow 4-tab IA needs none; drawers hide navigation).
- Overflow (⋮) menus exist only on S-20 cards / S-21 app bar (identical items, listed in §6.5).
- Desktop: no native menu bar in v1 (keyboard shortcuts cover power use, §20.4).
- App bars follow qc_tools: centered title, `titleLarge`, primary-colored background (§8.6).

---

# 7. User Journey

Narrative walkthroughs at click level. Each step names the surface (§6 IDs) and the state written. These journeys are the scripts for manual QA (Chapter 23 checklists reference them as J-1…J-9).

## 7.1 J-1 First launch → first learning minute

1. User installs, taps icon. Native splash (S-00): DB created (schema v1), settings defaulted.
2. Onboarding page 1 → **Next** → page 2 → **Next** → page 3: keeps Daily Goal = 20, toggles reminder ON, accepts 19:00 → **Start learning**. Writes: `onboardingCompleted=true`, `dailyGoal=20`, `reminder.daily=on@19:00`. D-11 rationale → OS permission prompt (grant). Reminder scheduled (§15.3).
3. Lands on Home (S-10) in **empty state**: "Import your first pack" / "Try the sample pack".
4. Taps **Try the sample pack** → sample CSV (bundled asset) runs through the import pipeline silently with a progress dialog → snackbar "Sample pack installed" → Home now shows Daily Goal card: Due 0 · New 15 · Weak 0; CTA "Start daily session".
5. Taps CTA → Session (S-30) opens with 15 new questions (dailyNewLimit) — 0 due yet.
6. Q1: reads stem, taps option B → immediate reveal: B was wrong, D correct; explanation card slides in; note "You'll see this again shortly" (learning step 0). Taps **Next**.
7. …continues; correct answers show "Next review: tomorrow". Failed questions reappear within the same session after ≥ 10 other cards (§13.6.2).
8. Last card → **Finish** → Summary (S-31): 11/17 correct (re-asks counted, §13.10.7), +126 XP, "Day 1 ✓" streak banner (goal 20 not met — only 17 reviews; banner instead shows 17/20 progress **[normative: goal met only at ≥ 20 graded reviews]**), so: goal bar 17/20, button "Practice more".
9. Taps **Practice more** → since nothing is due and new-limit reached, Home CTA offers Custom Practice → B-03 → 5 questions from sample pack (repeats allowed per §13.13.3) → completes → goal 22/20 → streak Day 1 recorded, goal-met banner, achievement "First Steps" (B-05).

## 7.2 J-2 Importing a real pack (P-TRA's student)

1. Receives `cswip31_v2.csv` via messenger; saves to Downloads.
2. Library (S-20) → **+** → Import wizard step 1 → Browse → picks file (2,400 rows, 1.1 MB).
3. Step 2 validation runs in isolate (< 3 s): report shows metadata (CSWIP 3.1 · v2 · en · 2,398 questions) + 2 warnings (W-102 difficulty coerced, rows 88, 1042) + 0 errors → **Continue**.
4. Step 3 preview: 10 cards look right; no conflict (new pack) → **Import**.
5. Step 4 progress (~4 s) → Step 5 summary: "2,398 imported" → **Open pack** → S-21.
6. Next month the trainer ships v3. Same flow; step 3 shows conflict panel — keeps default **Update, keep progress**; delta "+120 added / 40 changed / 6 removed / 2,232 unchanged" → import → progress intact (verified: due counts unchanged except removed items).

## 7.3 J-3 The daily loop (steady state, P-ENG)

1. 19:00 notification: "18 questions ready · 12 min". Tap → deep link → Session starts immediately (Daily Session auto-built).
2. Answers on the metro; at question 9/20 the train arrives — swipes back → D-01 → **Leave**. 9 graded answers persisted; 11 remain queued.
3. 21:30: streak-at-risk fires (streak 12, goal 9/20). Taps → Home shows **Continue session** → finishes remaining 11 → Summary: streak Day 12 ✓, +214 XP (×1.1 streak multiplier shown in breakdown).

## 7.4 J-4 Weak-question rescue (2 weeks pre-exam, P-CAN)

1. Home shows Weak card: "23 weak questions". Taps **Practice weak** → session of 20 weakest (§13.8.4 ordering).
2. Grinds them; 6 reach 3-consecutive-correct → flag cleared live; Summary: "6 weaknesses cured", achievement "Comeback" progress 6/25.
3. Stats → Topic accuracy (S-42): "Radiographic testing 54%" → taps topic → S-22 filtered → reviews explanations via B-02 previews.

## 7.5 J-5 Statistics review (weekly, P-STU)

Stats tab → sees 14-day bars all goal-green; retention 87%; forecast shows Sunday spike of 41 due → decides to clear 10 extra today (Custom Practice) to flatten it. Checks S-44 heatmap: 4-week unbroken grid screenshot-worthy (manual screenshot; no share feature, NG4).

## 7.6 J-6 Settings & appearance (P-INS)

Profile → Settings → Appearance → Theme: Light. → OS font scale already 180%: all screens reflow (Chapter 20). → Notifications: turns everything off (no nagging). → General: Daily Goal 10.

## 7.7 J-7 Backup & device move (P-CAN)

Old phone: Settings → Data → **Create backup** → share sheet → saves `qeedu_backup_2026-07-17.qebackup` to Drive. New phone: install → skip onboarding → Settings → Data → **Restore backup** → picks file → D-09 → **Restore** → app restarts state: packs, progress, XP, streak, settings identical (notifications rescheduled per restored settings, §15.6.4).

## 7.8 J-8 Becoming a power user (P-PWR)

Reads `docs/algorithm.md` (mirror of Ch. 13, produced M30) → Settings → Learning → Hesitation threshold 15 s, Max interval 180 d (exam in 6 months) → Browser (S-22): filters Suspended → unsuspends 3; searches "duty cycle" (S-24) → previews → manually flags 2 as weak (footer flag, §13.8.5) → exports pack to CSV, confirms his edits round-trip.

## 7.9 J-9 Achievement & level ceremony (P-STU)

Finishes session crossing level 7 AND unlocking "Streak 30": Summary appears first → B-04 level sheet → dismiss → B-05 achievement sheet → dismiss (strict queue order: level, then achievements chronologically; never stacked).

## 7.10 Journey → coverage matrix

| Journey | Screens exercised | Engines exercised |
|---|---|---|
| J-1 | S-00,01,10,30,31,B-03,B-05 | bootstrap, import(sample), queue, SRS, XP, streak, achievements |
| J-2 | S-20,25(all steps),21 | CSV validate, conflict/delta, transactions |
| J-3 | notif→deep link, S-30,10 | notifications, resume, multiplier |
| J-4 | S-10,30,31,40,42,22,B-02 | weak engine, stats |
| J-5 | S-40..44 | rollups, forecast |
| J-6 | S-50,60 | settings, theming, a11y |
| J-7 | S-60,D-09 | backup/restore, reschedule |
| J-8 | S-60,22,24,B-02 | tunables, search, export |
| J-9 | S-31,B-04,B-05 | celebration queue |

---

# 8. UI/UX Design System ("QE Design Language" v2 — "Deep Titanium")

**Superseded 2026-07-19 (plan v1.3.0).** §8 originally documented a design language inherited directly from qc_tools (deepPurple seed, radius-5 flat panels, Roboto, always-colored app bar). That system is **fully replaced** by the v2 "Deep Titanium" Expressive redesign specified below, imported from the "QeEdu Design System" Claude Design project and confirmed for adoption by the maintainer (three explicit decisions: full re-skin over cherry-picking; MCQ + auto-grade kept, **not** the design brief's flip-card + 5-grade self-rating; the Chapter Detail screen stays a full screen, not an inline accordion). **qc_tools ecosystem-visual-kinship is intentionally dropped** — v2 is a deliberate, from-scratch identity, not a qc_tools derivative. The former qc_tools-derived values are preserved only in Appendix A's changelog for history. All tokens below are normative constants; they live in code as `core/theme/qe_tokens.dart` + `core/theme/qe_theme.dart` (M1, revised M-v2) and nowhere else. Hard-coded colors/radii/fonts anywhere else in the codebase are lint-hunted at review (Chapter 24).

## 8.1 Brand & theme foundation

- **Material 3** (`useMaterial3: true`), **hand-authored `ColorScheme`** per brightness (not `ColorScheme.fromSeed` — the design brief specifies exact role values, not a single seed to derive from).
- **Primary: Electric Cyan `#00E5FF`** (dark) — the v2 brand color, replacing deepPurple.
- **Dark is the reference/default identity** ("Deep Titanium": near-black surfaces `#121417`/`#1B1E23`/`#242930`/`#2C323B`). **Light is a derived complement** — the design brief specified dark only; the light `ColorScheme` here is authored using the same hue relationships, darkened/adjusted for AA contrast on light surfaces (documented per-value in `qe_theme.dart`). Default `ThemeMode.system`; both are first-class per §8.14.
- **Fonts: Inter** (UI text/headings, replacing Roboto) **+ JetBrains Mono** (numerics only: XP counters, retention/accuracy %, streak counts, clause references). Both are variable fonts bundled locally as app assets (`assets/fonts/`, SIL Open Font License, license text alongside) — **never** fetched from a CDN (plan OFF-1: zero runtime network calls). Token constants: `QeFonts.sans = 'Inter'`, `QeFonts.mono = 'JetBrainsMono'`.

### 8.1.1 Color tokens

| Token | Definition (dark) | Definition (light, derived) | Usage |
|---|---|---|---|
| `primary` | `#00E5FF` | `#006674` | CTAs, active states, focus |
| `onPrimary` | `#00363D` | `#FFFFFF` | text/icons on primary fill |
| `primaryContainer` | `#1B4650` | `#97F0FF` | tonal primary surfaces |
| `secondary` | `#9EA6B4` | `#4A6267` | muted neutral accent (no accent color specified by the brief; derived) |
| `tertiary` | `#00E676` (Emerald) | `#12805A` | secondary accent, mastery-adjacent |
| `error` | `#FF5252` | `#BA1A1A` | destructive, wrong answers |
| `surface` | `#121417` | `#FAFDFE` | base background |
| `surfaceContainer`…`surfaceContainerHighest` | `#1B1E23` → `#2C323B` | `#EEF4F5` → `#D8E3E5` | tonal elevation tiers (5 tiers per M3; see `qe_theme.dart` for all) |
| `outline` / `outlineVariant` | `#3A4048` / `#242930` | `#71818B` / `#C2CDD1` | borders, hairlines |
| `qePanel` | = `surfaceContainer` | = `surfaceContainer` | the base card/panel fill |
| `qePanelPressed` | `primary` @ 16% alpha | `primary` @ 14% alpha | pressed/selected state |
| `qeSuccess` | `#00E676` (Emerald) | `#0A6B47` (darkened from #12805A for AA on 15% tints) | correct answers, goal met |
| `qeWarning` | `#FF9100` | `#8F4A00` | warnings, weak flags |
| `qeStreak` | `#FF6D00` (Flame Amber) | `#B34700` | streak flame |
| `qeXp` | `#00E5FF` (= primary) | `#006674` (= primary) | XP accents |
| `qeMastered` | `#00E676` (= success) | `#0A6B47` (= success) | mastered state |

Semantic state colors are exposed via the `QeColors` `ThemeExtension` — never via raw hex in widgets (Chapter 24 lint-hunted). `qeGlow`/glass effects (§8.5) are computed per-widget (`BoxShadow`/gradient), not stored as extension fields.

## 8.2 Typography scale (Material 3 roles, Inter + JetBrains Mono)

| Role | Style | Font | Usage |
|---|---|---|---|
| App bar / screen title | `titleLarge`, bold, left-aligned | Inter | flat header (§8.6) |
| Card/panel header | `titleMedium` | Inter | QeExpansionCard, section headers |
| Section label | `titleMedium`, **ALL CAPS**, start-aligned | Inter | QeSectionHeader/QeDividerCategory |
| Body/stem | `bodyLarge` | Inter | question stems |
| Secondary text | `bodyMedium` | Inter | explanations, descriptions |
| Field/button label | `labelLarge` | Inter | inputs/buttons |
| **Numeric metric value** | 32 px / 1.1, weight 600, accent color | **JetBrains Mono** | QeMetricTile, QeStreakBadge count, XP/accuracy displays — the v2 signature "instrument panel" numeral |
| Caption/meta | `bodySmall` | Inter | dates, counters |

Never set raw `fontSize` in widgets; use theme roles (+`copyWith` for weight/color/font-family only via tokens). The mono font is applied *explicitly* per-widget (`fontFamily: QeFonts.mono`) — `ThemeData.fontFamily` stays `Inter` globally; there is no app-wide monospace theme switch.

## 8.3 Spacing

Unchanged by the v2 redesign — the design brief's spacing scale is identical to the original. 4-pt scale, constants `QeSpace`: `xs=4, sm=8, md=12, lg=16, xl=20, xxl=24, xxxl=32`. Page padding: `lg` horizontal, `lg` top, `md` bottom. List item gap: `sm`. Card internal padding: `lg`. Section gap: `xl`.

## 8.4 Corner radius

| Token | Value | Usage |
|---|---|---|
| `lg` | **20** | panels, cards, text fields, bottom sheets/dialogs, chapter rows, chips-as-boxes |
| `xl` | **28** | HeroCard only — the largest, most expressive surface |
| `round` | stadium (9999) | buttons, chips, badges, segmented controls, progress rings, avatars, streak badge — the "pill" shape |

The former 5px/10px flat scale is retired. Chart-bar corner rounding (fl_chart bars, ~14px wide) uses a literal 4px radius — a chart-specific detail, not a design-system token (a 20px radius would exceed the bar's own width).

## 8.5 Elevation & surface treatment

Mostly flat: panels elevation 0 with `qePanel` (`surfaceContainer`) fill; app bar elevation 0, transparent (§8.6). **One deliberate exception — `QeHeroCard`:** a vertical `surfaceContainerHigh`→`surfaceContainer` gradient, a 1px `outlineVariant` border, a soft top-left highlight (approximating the design brief's glass/blur), and an optional primary-color glow (`BoxShadow`, blur 24, alpha 0.35) when `glow: true` — used for Home's Daily Goal, Profile's level banner, and the Session Summary XP card on a level-up. This is the only surface in the app with a shadow/glow; every other surface stays flat per §8.9/8.10.

## 8.6 Component specifications (the QE widget kit — `core/widgets/`)

Every reusable widget in the app. Nothing else may be created as "shared" without plan update (Ch. 24).

| Widget | Spec |
|---|---|
| `QeAppBar` | **Flat header** (v2 decision): transparent background, `onSurface` foreground, elevation 0, **left-aligned** bold `titleLarge` title. No colored bar — a deliberate departure from the original always-colored app bar. Optional actions. |
| `QePanel` | Container, `qePanel` fill, radius `lg`, padding `lg`. The base card. |
| `QeHeroCard` | The expressive hero surface per §8.5: gradient fill, radius `xl`, border, optional glow. `child`, `glow` (bool), optional `padding`. |
| `QeMetricTile` | Numeric-first card: `surfaceContainer` fill, `outlineVariant` border, radius `lg`; large **mono** value (accent color or primary) over `bodySmall` label. The v2 replacement for plain stat display wherever the emphasis is a number (Stats tiles, Chapter Detail's 5-stat grid). |
| `QeStreakBadge` | Pill (radius `round`), `surfaceContainerHigh` fill, flame icon + **mono** day count in `qeStreak` (soft glow when active), optional freeze-count segment separated by a hairline. Replaces the old inline `Chip` streak display. |
| `QeExpansionCard` | QePanel (radius `lg`) + header row (`titleMedium`) + animated expand (200 ms). Used for chapter intro cards, validation report sections. |
| `QePrimaryButton` | `FilledButton`, primary fill, pressed → `qePanelPressed`, radius `round` (pill), `labelLarge`, min height 48. |
| `QeSecondaryButton` | `OutlinedButton`, primary outline/text, radius `round`, min height 48. |
| `QeDestructiveButton` | `FilledButton` with `error` fill, radius `round`, min height 48. Dialogs only. |
| `QeTextField` | `TextField` with `OutlineInputBorder` (radius `lg`), `labelLarge` label; numeric variant applies `FilteringTextInputFormatter.deny(RegExp(r'[,\s-]'))` + maxLength. |
| `QeSegmented` | `SegmentedButton`, radius `round`, selected fill `qePanelPressed`, icon+label. Used: theme picker, browser state filter, stats range. |
| `QeSectionHeader` | ALL-CAPS `titleMedium` start-aligned with `sm` bottom gap. |
| `QeDividerCategory` | 1 px × 25 px `primary` lines flanking centered label. List-section divider. |
| `QeStatTile` | QePanel; big bold primary value over `bodySmall` caption; optional leading icon in state color. (Kept alongside `QeMetricTile` where an icon-led tile reads better than a pure numeral — e.g. Home's due-tiles row.) |
| `QeProgressRing` | Circular determinate ring, 8 px stroke, primary on `qePanel` track; center: **mono** value text. Daily goal hero. |
| `QeOptionTile` | Answer option (session MCQ — unchanged interaction model, §13.4/13.5.6, re-skinned only): radius `lg`; states: idle / selected (border 2 px primary) / correct (`qeSuccess` 10% fill + check icon) / wrongChosen (`error` 10% fill + × icon) / dulled (unselected+incorrect) / disabled. Entire tile tappable, min height 56. |
| `QeQuestionRow` | Browser row: 2-line stem, state chip, difficulty dots, trailing flags. |
| `QePackCard` | Library card: `InkWell` + `QePanel` (radius `lg`); title `titleMedium`, version badge (pill), ⋮ menu (rename/archive/delete/export). |
| `QeBadgeChip` | Small pill chip (radius `round`): label + count (due=primary, weak=`qeWarning`, new=`qeMastered`). |
| `QeEmptyState` / `QeErrorState` / `QeSkeleton` | Per §6.13. Skeleton: `qePanel` blocks, radius `lg`, 1.2 s opacity pulse 0.4→0.7. |
| `QeSnack` | Themed snackbar helper; floating, radius `lg`, max width 600. |
| `QeConfirmDialog` | AlertDialog wrapper implementing §6.12 conventions incl. typed-confirmation variant. |
| `QeCelebration` | Confetti painter for S-31/B-04/B-05 (colors: `qeXp`, primary, `qeSuccess`); auto-disabled by reduce-motion. |

## 8.7 Iconography

Material Icons only (`Icons.*`; cupertino_icons available transitively but unused by policy). Fixed assignments — do not improvise:
Home `home_filled`/`home_outlined`; Library `library_books`; Stats `insights`; Profile `person`; import `upload_file`; search `search`; streak `local_fire_department`; XP `star`; weak `error_outline`/`warning_amber` (`qeWarning`); mastered `verified`/`workspace_premium`; due `schedule`; suspend `pause_circle_outline`; achievement `emoji_events`; settings `settings`; about `info_outline`; external link `open_in_new`; correct `check_circle`; wrong `cancel`; freeze `ac_unit`; AI-generate `auto_awesome`.

## 8.8 Empty states (visual rule)

Icon 64 dp in `primary` @ 40%, title `titleMedium`, hint `bodyMedium` onSurfaceVariant, optional QePrimaryButton. Vertically centered with `xxl` gaps. No illustrations/mascots in v1 (asset scope control).

## 8.9 Dialog & sheet visuals

Dialogs: radius `lg`, title `titleLarge`, actions right-aligned text buttons (destructive = filled error). Bottom sheets: radius `lgTop` (20px top corners), drag handle 32×4 onSurfaceVariant@40%, max height 90%, always `showModalBottomSheet(isScrollControlled: true)`; on ≥ 840 dp, sheets B-01…B-06 render as centered dialogs (max width 480) instead — one wrapper `showQeSheet()` implements this switch.

## 8.10 Loading & shimmer

No third-party shimmer package. `QeSkeleton` pulses opacity (0.4↔0.7, 1.2 s, ease-in-out) on `qePanel` shapes (radius `lg`). Screens using data show skeletons within one frame; never blank white/black.

## 8.11 Motion & microinteractions

Durations unchanged by the v2 redesign (the design brief's motion tokens are numerically identical to the original set) — only the easing curve gained an explicit token: `QeDurations.standard = Cubic(0.2, 0, 0, 1)`.

| ID | Motion | Spec |
|---|---|---|
| MO-1 | List entrance (Home cards, Library, Stats tiles) | Slide from 12% right + fade, `decelerate`, 300 ms + 60 ms×index, cap 8 items |
| MO-2 | Answer reveal | Option recolor 150 ms; explanation card slides up 250 ms `easeOutCubic` |
| MO-3 | Question→question | Horizontal shared-axis slide 250 ms |
| MO-4 | Progress ring/bars | Animate to value 400 ms `easeOutCubic` |
| MO-5 | Streak day-complete | Flame scale pulse 1.0→1.15→1.0, 350 ms |
| MO-6 | Celebration confetti | 1.8 s one-shot, ≤ 80 particles |
| MO-7 | Route transitions | M3 fadeThrough 300 ms (tabs: none — instant IndexedStack) |
| MO-8 | Expansion (QeExpansionCard, report sections) | 200 ms size+fade |

**Reduce-motion rule (normative):** when enabled (setting OR OS), MO-1/3/5/6 are skipped entirely (instant final state), MO-2/4/7/8 shorten to 80 ms fades. Implemented once in a `QeMotion.of(context)` helper — widgets never check the setting directly.

## 8.12 Responsive behavior

Unchanged by the v2 redesign. Breakpoints: **compact < 600 dp** (phone: bottom NavigationBar, single column), **medium 600–839** (tablet portrait: bottom bar, 2-col grids, max content width 640 centered), **expanded ≥ 840** (desktop/tablet landscape: NavigationRail with labels, content max width 840 centered, stats 4-col, sheets→dialogs per §8.9). Session screen: max width 720 centered at all sizes above compact. Never two-pane master-detail in v1.

## 8.13 About page layout

Top→bottom: `CircleAvatar` radius 50 with logo (`colorScheme.primary`-tinted, avoids a bare-icon-on-background look per §8.14) → app title (`headlineSmall`) → version line → copyright lines (`bodyMedium`) → `QeSectionHeader "CONTACT"` → QePanel with icon+link rows → `QeSectionHeader "DISCLAIMER"` → QePanel with disclaimer `bodyMedium` justified. Layout skeleton unchanged from the original; only colors/icon tint updated to v2 tokens (the qc_tools-kinship framing this section previously carried no longer applies — see chapter preamble).

## 8.14 Dark/light parity rule

Every screen/QA checklist item is verified in both themes. Any color used must come from scheme or `QeColors` — never a raw `Colors.*` literal (Chapter 24 lint-hunted; verified clean as of v1.3.0). Images/logo must carry both-theme-safe rendering (logo on colored avatar disc, never bare on background).

---

# 9. Navigation Architecture

## 9.1 Decision: go_router

**Chosen:** `go_router` (latest stable), with `StatefulShellRoute.indexedStack` for the 4-tab shell.
**Why:** first-party maintained; declarative route table (auditable against this chapter); native deep-link/URI support needed for notification taps (§15.5); stateful nested navigation preserves each tab's stack; redirect hook cleanly implements the onboarding gate.
**Rejected:** Navigator 1.0 (imperative, unauditable, no deep links); `auto_route` (codegen layer + third-party maintenance risk for zero needed features); `beamer` (smaller community); custom router (NIH, YAGNI).

## 9.2 Navigation tree

```
Root (MaterialApp.router)
├── /onboarding (S-01)                       [outside shell]
├── StatefulShellRoute (bottom bar / rail)
│   ├── Branch 0: /home (S-10)
│   ├── Branch 1: /library (S-20)
│   │     ├── /library/pack/:packId (S-21)
│   │     │     └── /library/pack/:packId/browse?topic= (S-22)
│   │     └── /library/search (S-24)
│   ├── Branch 2: /stats (S-40)
│   │     └── /stats/:section (S-41..44; section ∈ retention|topics|time|heatmap)
│   └── Branch 3: /profile (S-50)
│         ├── /profile/achievements (S-51)
│         ├── /profile/settings (S-60)
│         └── /profile/about (S-70 → licenses via Navigator page)
├── /session (S-30)                          [root-level, covers shell]
├── /session/summary (S-31)                  [root-level; replaces /session]
└── /import (S-25)                           [root-level, covers shell]
```

Sheets/dialogs (B-xx/D-xx) are NOT routes — they are shown imperatively via `showQeSheet`/`showDialog` (decision: routing dialogs adds deep-link surface nobody needs; rejected dialog-routes).

## 9.3 Route table (normative)

| Name const | Path | Params | Screen |
|---|---|---|---|
| `onboarding` | `/onboarding` | — | S-01 |
| `home` | `/home` | — | S-10 |
| `library` | `/library` | — | S-20 |
| `packDetail` | `/library/pack/:packId` | packId int | S-21 |
| `packBrowse` | `/library/pack/:packId/browse` | `?topic=<id>&filter=…` | S-22 |
| `search` | `/library/search` | `?q=` | S-24 |
| `stats` | `/stats` | — | S-40 |
| `statsSection` | `/stats/:section` | enum | S-41..44 |
| `profile` | `/profile` | — | S-50 |
| `achievements` | `/profile/achievements` | — | S-51 |
| `settings` | `/profile/settings` | — | S-60 |
| `about` | `/profile/about` | — | S-70 |
| `session` | `/session` | `?mode=daily|weak|custom&packId=&topicId=&size=` | S-30 |
| `sessionSummary` | `/session/summary` | `?sessionId=` | S-31 |
| `import` | `/import` | — | S-25 |

Route names are compile-time constants in `core/router/routes.dart`; navigation calls use names, never raw strings.

## 9.4 Redirect & guard logic

Single top-level `redirect`: if `!onboardingCompleted` and location ≠ `/onboarding` → `/onboarding`; if completed and location = `/onboarding` → `/home`. No other guards exist (no auth, NG1).

## 9.5 Back behavior (normative)

- Tab screens: system back on a nested page pops within the branch; on a branch root, back returns to Home branch; on Home root, back exits (Android) — go_router default with `initialLocation /home`.
- S-30 Session: back = Close button semantics (D-01 confirm if answers pending grading this run; else pop to invoker).
- S-31 Summary: back and "Back to Home" both `go('/home')` (never returns to the finished session; summary replaces session in the stack).
- S-25 Import: back inside wizard = previous step; on step 1, exits wizard. During step 4 (writing), back is blocked (progress dialog is not dismissible; Cancel → D-03).
- Dialogs/sheets: back dismisses (except D-04/D-09 per §6.12).

## 9.6 Deep links

Scheme `qeedu://` (Android intent-filter + Windows protocol registration in M29; iOS URL types best-effort):

| URI | Target |
|---|---|
| `qeedu://session/daily` | Start/continue Daily Session (used by daily & streak notifications) |
| `qeedu://session/weak` | Weak Practice (weak-reminder) |
| `qeedu://stats` | Stats tab (weekly summary notification) |
| `qeedu://pack/{packUid}` | S-21 (future pack sharing; registered but only reachable internally in v1) |

Cold-start deep links pass through bootstrap + onboarding gate first.

## 9.7 Future extensions (reserved, not built)

Mock-exam route `/exam`, editor `/editor`, sync settings — path namespace reserved; adding any requires plan update.

---

# 10. Application Architecture

## 10.1 The decision: Feature-first pragmatic layered architecture, Riverpod, Repositories

**Chosen stack (all decisions final):**

| Concern | Choice |
|---|---|
| Language/SDK | Latest stable Flutter (Dart ≥ 3.8); versions pinned by committed `pubspec.lock` |
| State management & DI | **Riverpod** (`flutter_riverpod`, latest stable) — `Notifier`/`AsyncNotifier`/`Provider` only |
| Persistence | **Drift** over SQLite (§11) |
| Navigation | go_router (§9) |
| Architecture style | **Feature-first, 3 internal layers per feature** (data / domain / presentation), shared `core/` |
| Error model | Typed `QeException` hierarchy + Riverpod `AsyncValue` (§18) |
| Logging | `logger` package behind `core/logging/qe_log.dart` facade |

**Why Riverpod:** compile-safe DI + reactive state in one tool (no separate get_it); provider graph mirrors the data-flow rules below and is statically analyzable (riverpod_lint); trivially testable via `ProviderContainer(overrides: …)`; `AsyncValue` standardizes loading/error states across every screen (matches §6.13).
**Rejected:** Bloc (event/state boilerplate ×~60 providers, no DI story), Provider (deprecated direction, weak compile safety), GetX (untyped service locator, magic routing conflicts with §9), MobX (codegen + implicit reactivity hurts determinism NFR-1), plain setState (unscalable past M4).
**Why repositories:** single seam between engines/UI and Drift, mockable in tests, enforces "SQL only in data layer".
**Rejected:** full Clean Architecture with UseCase-per-action classes (ceremony without benefit at this scale — violates YAGNI/KISS; domain services below cover shared logic), hexagonal ports/adapters (no second infrastructure to swap).

## 10.2 Folder structure (normative)

```
lib/
├── main.dart                    # runZonedGuarded bootstrap → QeApp
├── app.dart                     # MaterialApp.router, theme wiring
├── core/
│   ├── theme/                   # qe_tokens.dart, qe_theme.dart, qe_colors.dart (ThemeExtension)
│   ├── widgets/                 # §8.6 kit, one file per widget
│   ├── router/                  # app_router.dart, routes.dart
│   ├── db/                      # drift database, tables/, daos/, migrations
│   ├── settings/                # settings_service.dart (SharedPreferences facade), settings_providers.dart
│   ├── logging/                 # qe_log.dart
│   ├── errors/                  # qe_exception.dart hierarchy (§18.2)
│   └── utils/                   # date_utils.dart (dateKey etc.), ids.dart, result formatting
├── features/
│   ├── onboarding/presentation/
│   ├── home/presentation/
│   ├── library/{data,presentation}/
│   ├── import/{data,domain,presentation}/    # domain = parser/validator (pure)
│   ├── learning/{data,domain,presentation}/  # domain = QE-SR engine, queue builder, grading (pure)
│   ├── gamification/{data,domain,presentation}/ # XP, levels, streak, achievements
│   ├── stats/{data,domain,presentation}/
│   ├── notifications/{data,domain}/
│   ├── search/{data,presentation}/
│   ├── backup/{data,presentation}/
│   ├── profile/presentation/
│   ├── settings/presentation/
│   └── about/presentation/
└── l10n/                        # ARB files (M27+)
test/                            # mirrors lib/ 1:1
integration_test/
assets/packs/sample_welding.csv
docs/
```

Layer contents: **data** = repositories + DTO↔domain mapping (imports core/db); **domain** = pure Dart models, engines, services — imports NOTHING from Flutter, data, or presentation (this is what makes engines exhaustively testable); **presentation** = screens, controllers (Notifiers), feature widgets.

## 10.3 Dependency rules (enforced by review + `import` lint conventions)

1. `core` imports no `features/*`.
2. `features/X` never imports `features/Y` **presentation**; cross-feature needs go through domain services or providers exposed in a feature's public `<feature>.dart` barrel (only gamification and learning expose barrels; anything more requires plan update).
3. `domain` is pure Dart (`dart:core`/`dart:math` only; no `package:flutter`, no drift).
4. Widgets never touch DAOs/repositories directly — always via providers.
5. SQL/drift types never leak above data (repositories return domain models).
6. Platform plugins are wrapped in a single service class each (`NotificationService`, `FilePickerService`, `ShareService`) living in the owning feature's data layer.

## 10.4 Approved dependency list (complete; additions require plan update)

`flutter_riverpod`, `go_router`, `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `path_provider`, `path`, `shared_preferences`, `csv`, `file_picker`, `share_plus`, `archive`, `crypto`, `fl_chart`, `flutter_local_notifications`, `timezone`, `flutter_timezone`, `url_launcher`, `package_info_plus`, `intl`, `flutter_localizations` (SDK), `equatable`, `window_manager`, `desktop_drop`, `confetti`, `logger`, `sqlite3`. **F9-12 additions:** `tray_manager` (Windows system-tray badge, MIT license). Dev: `drift_dev`, `build_runner`, `flutter_lints`, `riverpod_lint`, `custom_lint`, `mocktail`, `integration_test` (SDK), `flutter_native_splash`, `flutter_launcher_icons`, `msix`, `patrol`.
Use latest stable of each at M0; commit `pubspec.lock`; upgrades only as dedicated commits.

## 10.5 Data flow & state flow (normative pattern)

```
Widget → ref.watch(controllerProvider) → Notifier/AsyncNotifier (presentation)
      → domain engine/service (pure) + repository (data) → Drift DAO → SQLite
      ← Stream (drift .watch()) / Future ← repository ← provider ← widget rebuild
```

- **Reads** that must live-update (Home counters, library list, stats) use drift `watch()` streams exposed as `StreamProvider`.
- **Writes** go through controller methods; controllers call repositories inside `AsyncValue.guard`.
- **Engines** (SRS, queue, XP, validator) are pure functions/classes: `(state, input, clock, config) → result`. Controllers own side effects; engines own decisions. `Clock` is an injected abstraction (`core/utils/clock.dart`) — `DateTime.now()` is forbidden outside its default implementation (NFR-1).
- Session flow state machine lives in `SessionController` (AsyncNotifier) with an explicit state enum: `loading → asking → revealing → finished` (+ `error`). Transitions only via controller methods `answer()`, `next()`, `abandon()`.

## 10.6 Error handling summary (full Chapter 18)

Repositories throw typed `QeException` subclasses; controllers surface them as `AsyncValue.error`; screens map codes to §18.5 copy via one shared `errorText(context, e)` helper. `main()` wraps in `runZonedGuarded` → QeLog + S-90 for bootstrap failures.

## 10.7 Logging

`QeLog` facade (debug: verbose to console; release: warning+ to an in-memory ring buffer of 200 entries shown in S-90 "Copy details"). No file logging, no upload (SEC-1). Log points: bootstrap phases, migrations, import summary, notification (re)scheduling, every caught exception.

## 10.8 Caching & configuration

- No bespoke cache layers: SQLite + drift streams + Riverpod's graph ARE the cache (decision; rejected in-memory repositories duplicating DB state — staleness bugs).
- Only computed-stat memoization allowed: providers of §14 recompute on watched-table change; heavy ones (`retention`, `forecast`) are `FutureProvider`s re-evaluated via drift stream triggers.
- Configuration: all runtime tunables are user settings (§6.10) in SharedPreferences with defaults from `QeDefaults` (one constants file). **No** `.env`, flavors, or remote config (nothing to configure; YAGNI).

## 10.9 Dependency injection

Riverpod providers only. Composition root = `main.dart` (`ProviderScope` with `sharedPreferences` + `database` overrides after async init). No get_it, no service locators, no singletons (except the Drift `QeDatabase` instance owned by its provider).

## 10.10 Naming conventions

Files snake_case; classes UpperCamelCase; providers `xxxProvider` (`packListProvider`, `sessionControllerProvider`); Notifiers `XxxController`; repositories `XxxRepository`; DAOs `XxxDao`; domain models plain nouns (`Question`, `ReviewState`, `SrsConfig`); enums UpperCamelCase with lowerCamel values; constants in `QeDefaults`/`QeSpace`/`QeDurations`; test files `<unit>_test.dart` mirroring path; widget files = widget name.

## 10.11 Coding standards

- `flutter_lints` + `riverpod_lint`, plus enabled: `always_declare_return_types`, `prefer_final_locals`, `unawaited_futures`, `avoid_dynamic_calls`, `directives_ordering`, `require_trailing_commas`.
- Immutability: domain models immutable with `copyWith` (Equatable for value equality — inherited from qc_tools deps; rejected freezed: codegen weight for little gain here).
- No `dynamic` in signatures; no `!` except immediately-guarded; no `print` (QeLog).
- Async: no fire-and-forget (`unawaited()` explicit where intended); DB writes always awaited.
- Widgets `const` wherever possible; build methods ≤ ~100 lines (split per §24).

## 10.12 SOLID / YAGNI / KISS / DRY application rules

- **S:** one class = one job (controller ≠ repository ≠ engine). **O/L/I:** interfaces only where a second implementation exists *in v1* (i.e., `Clock`, test fakes) — otherwise concrete classes. **D:** depend on providers, not constructors-of-singletons.
- **YAGNI (dominant rule):** no abstraction until the second concrete use exists. No generic "BaseRepository", "UseCase<I,O>", "Result<T,E>" frameworks.
- **KISS:** prefer a 20-line explicit switch over a clever 5-line trick; the SRS engine especially is written as literal, comment-annotated rules matching §13 tables 1:1.
- **DRY:** applies to *knowledge* (tokens, constants, queries) — duplicate trivial widget layout twice before extracting on the third occurrence.

---

# 11. Local Database Design

## 11.1 Decision: Drift (SQLite)

**Chosen:** **Drift** with `drift_flutter` + `sqlite3_flutter_libs` (bundled SQLite, WAL mode).
**Why:** relational data with real joins/aggregations (stats!) and FTS5 (search); compile-time-checked, reactive (`watch()`) queries; first-class deterministic migrations (`MigrationStrategy` + schema tests); identical behavior across Android/iOS/Windows/macOS/Linux; continuity with the ecosystem's SQLite experience (qc_tools uses sqflite).
**Rejected:** raw `sqflite` (qc_tools' choice — stringly-typed SQL, mobile-only without ffi juggling, no reactivity); Isar (v3 unmaintained/v4 unstable — unacceptable OSS risk); Hive/hive_ce (no queries/joins/FTS — stats and search would move to Dart over full scans, breaking §2.3 at 50k); ObjectBox (license/binary weight, no SQL); Realm (discontinued direction under MongoDB).

## 11.2 Global conventions

- One database `qe_edu.db` in app documents dir; `PRAGMA journal_mode=WAL`, `foreign_keys=ON`, `user_version` managed by drift `schemaVersion`.
- All timestamps: **UTC epoch milliseconds** (`INTEGER`). All "calendar day" fields: **local-date key string `YYYY-MM-DD`** computed via `QeDates.dateKey(clock.now())` (single implementation; day boundary handling §13.12.2).
- Enums stored as TEXT (stable snake_case values), never int ordinals (migration safety).
- JSON columns (options/media) are TEXT holding canonical JSON; parsed only in data layer.
- Soft references from log tables (no FK) so history survives content deletion where specified.

## 11.3 Entity-relationship overview

```
packs 1─* topics 1─* questions 1─1 review_states
                         │ 1─* review_log *─1 sessions
daily_stats (per local day)   achievements (catalog-keyed)   app_meta (kv)
questions 1─virtual─ question_fts (FTS5 external-content)
```

## 11.4 Tables (normative DDL-level spec)

### 11.4.1 `packs`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| id | INTEGER | PK autoincrement | internal id |
| pack_uid | TEXT | NOT NULL UNIQUE | from CSV `pack_id` meta (§12.4) |
| title | TEXT | NOT NULL | |
| certification | TEXT | NOT NULL DEFAULT '' | e.g. "CSWIP 3.1" |
| version | INTEGER | NOT NULL DEFAULT 1 | pack content version |
| schema_version | INTEGER | NOT NULL | QE-CSV schema (=1) |
| language | TEXT | NOT NULL DEFAULT 'en' | BCP-47 |
| author | TEXT | NOT NULL DEFAULT '' | |
| description | TEXT | NOT NULL DEFAULT '' | |
| source_file | TEXT | NOT NULL DEFAULT '' | original filename |
| question_count | INTEGER | NOT NULL | denormalized, maintained on import |
| is_archived | INTEGER(bool) | NOT NULL DEFAULT 0 | |
| imported_at / updated_at | INTEGER | NOT NULL | epoch ms UTC |

### 11.4.2 `topics`
id PK; pack_id FK→packs ON DELETE CASCADE; name TEXT NOT NULL; sort_order INTEGER NOT NULL. UNIQUE(pack_id, name). (Subtopic is a question-level TEXT field, not a table — decision: 2-level hierarchy max in v1; deeper trees rejected as UI/complexity bloat.)

### 11.4.3 `questions`
| Column | Type | Notes |
|---|---|---|
| id | INTEGER PK | |
| pack_id | FK→packs CASCADE | |
| topic_id | FK→topics RESTRICT | |
| question_uid | TEXT NOT NULL | CSV `id`; UNIQUE(pack_id, question_uid) |
| content_hash | TEXT NOT NULL | SHA-256 hex of canonical content (§16.5.2) |
| qtype | TEXT NOT NULL | `single` \| `multi` \| `truefalse` |
| stem | TEXT NOT NULL | |
| options_json | TEXT NOT NULL | JSON array of option strings, authored order |
| correct_json | TEXT NOT NULL | JSON array of 0-based indices into options |
| explanation | TEXT NOT NULL DEFAULT '' | |
| reference | TEXT NOT NULL DEFAULT '' | code/clause citation |
| subtopic | TEXT NOT NULL DEFAULT '' | |
| difficulty | INTEGER NOT NULL DEFAULT 3 | 1–5 |
| tags | TEXT NOT NULL DEFAULT '' | semicolon-joined, lowercase |
| media_json | TEXT NOT NULL DEFAULT '[]' | parsed CSV media refs; unrendered in v1 (§12.8) |
| is_active | INTEGER(bool) NOT NULL DEFAULT 1 | set 0 when a re-import removes the row (§16.5.4) — kept for history |

### 11.4.4 `review_states` (1:1 with questions; created lazily on first sight)
| Column | Type | Notes |
|---|---|---|
| question_id | INTEGER PK, FK→questions CASCADE | |
| srs_state | TEXT NOT NULL | `fresh`\|`learning`\|`review`\|`relearning` (mastered/weak are derived flags, not states — §13.3) |
| learning_step | INTEGER NOT NULL DEFAULT 0 | index into steps list |
| ease | REAL NOT NULL DEFAULT 2.5 | 1.3–2.8 |
| interval_days | INTEGER NOT NULL DEFAULT 0 | |
| due_at | INTEGER NULL | epoch ms UTC; NULL for fresh |
| repetitions | INTEGER NOT NULL DEFAULT 0 | successful reviews since last lapse |
| lapses | INTEGER NOT NULL DEFAULT 0 | lifetime `again` count in review state |
| consecutive_correct | INTEGER NOT NULL DEFAULT 0 | |
| is_weak | INTEGER(bool) NOT NULL DEFAULT 0 | §13.8 |
| weak_set_at | INTEGER NULL | |
| is_suspended | INTEGER(bool) NOT NULL DEFAULT 0 | |
| last_reviewed_at | INTEGER NULL | |
| first_learned_at | INTEGER NULL | graduation timestamp |

### 11.4.5 `sessions`
id PK; started_at/ended_at INTEGER (ended NULL while live); mode TEXT (`daily`|`weak`|`custom`); pack_id INTEGER NULL (soft ref); topic_id INTEGER NULL; planned_count, answered_count, correct_count INTEGER NOT NULL DEFAULT 0; xp_earned INTEGER NOT NULL DEFAULT 0; state TEXT (`active`|`finished`|`abandoned`); queue_json TEXT (remaining question ids, for resume §13.10.6).

### 11.4.6 `review_log` (immutable, append-only; soft question ref)
id PK; question_id INTEGER NOT NULL (no FK); session_id INTEGER NOT NULL; reviewed_at INTEGER NOT NULL; was_correct bool; grade TEXT (`again|hard|good|easy`); response_ms INTEGER; state_before/state_after TEXT; interval_before/interval_after INTEGER; ease_before/ease_after REAL; was_new bool (first-ever exposure); review_kind TEXT (`scheduled`|`learning`|`extra`) (§13.13).

### 11.4.7 `daily_stats` (rollup; one row per local day with activity)
date_key TEXT PK (`YYYY-MM-DD`); reviews_done, correct_done, new_seen, time_ms, xp_earned INTEGER DEFAULT 0; goal_met bool; goal_value INTEGER (goal at that day's end); streak_after INTEGER (computed streak value after that day, §13.12); freeze_consumed bool.

### 11.4.8 `achievements`
code TEXT PK (catalog §14.8); unlocked_at INTEGER NULL; progress INTEGER NOT NULL DEFAULT 0 (for progressive ones); seen bool DEFAULT 0 (celebration shown?).

### 11.4.9 `app_meta`
key TEXT PK, value TEXT. Reserved keys: `db_created_at`, `backup_last_at`, `streak_current`, `streak_best`, `freeze_count`, `xp_total`, `level_cached`, `last_open_date_key` (streak evaluation trigger §13.12.5). (Streak scalars here, not derived each launch from full history — O(1) startup; history remains recomputable from daily_stats for integrity checks.)

### 11.4.10 `question_fts` (FTS5, external content on questions)
Indexed columns: stem, options_text (options joined), explanation, tags; content-rowid = questions.id; tokenizer `unicode61 remove_diacritics 2`. Kept in sync by data-layer triggers created in migration (insert/update/delete). Details Chapter 17.

## 11.5 Referential/deletion semantics

- Delete pack → CASCADE topics, questions, review_states, FTS rows; sessions/review_log rows persist (soft refs) but stats screens filter to existing packs where pack-scoped; global lifetime counters intentionally keep history (decision: XP/streak history is the user's, not the pack's).
- Reset pack progress → delete review_states for its questions + delete its review_log rows + recompute affected daily_stats? **No** — normative: review_log rows for that pack are deleted, daily_stats rows are NOT retroactively edited (they are a diary, not a ledger; simpler and honest). Home/queue derive only from review_states.
- Suspend → excluded by every queue query; included in browse/search.

## 11.6 Indexes (normative)

- `review_states(due_at) WHERE is_suspended=0` — queue builder hot path
- `review_states(is_weak) WHERE is_weak=1`
- `review_states(srs_state)`
- `questions(pack_id, topic_id)`; `questions(pack_id, question_uid)` UNIQUE; `questions(content_hash)`
- `review_log(question_id, reviewed_at)`; `review_log(reviewed_at)`; `review_log(session_id)`
- `sessions(state)`; `topics(pack_id)`

## 11.7 Migration strategy

- Drift `schemaVersion` starts at 1 (M4 ships the full §11.4 schema; later milestones ADD only — e.g., FTS objects arrive in v2 at M22).
- Rules: migrations are forward-only, additive-preferred; destructive changes require data backfill steps written in the same migration; every migration ships with a drift **schema test** (exported schema JSON committed under `test/db/schemas/`, `drift_dev` verify step in CI).
- Restore-from-backup runs migrations from the backup's version to current before use (§16.8.4).
- If DB `user_version` > app schemaVersion (downgrade): refuse to open, show S-90 with "backup from newer version" message (never destructive auto-fix).

## 11.8 Storage & limits

Soft caps enforced in import (§16.7): ≤ 200 packs, ≤ 100k questions total, CSV ≤ 25 MB. Projected sizes at 50k questions: questions ≈ 40 MB worst-case, review_log at 500k rows ≈ 45 MB — within PERF-8 intent; Settings→Data shows the live DB file size.

## 11.9 Query/caching strategy summary

All list screens read via DAO `watch()` streams (auto-updating, no manual invalidation); aggregates (§14) via targeted SQL (SUM/COUNT/GROUP BY) not Dart loops; browse/search paged `LIMIT 50 OFFSET n`; queue builder pulls only ids+minimal columns then hydrates the current question on demand (PERF-7).

---

# 12. CSV Learning Pack Specification — **QE-CSV/1**

The open content standard. This section is reproduced verbatim into `docs/pack_format.md` at M30 for pack authors. The parser/validator (M5) implements exactly this — nothing more, nothing less.

## 12.1 Design principles

Authorable in Excel/Google Sheets/LibreOffice by non-programmers (P-TRA); self-describing (metadata travels in the file); versioned (schema line) with a written evolution policy; forgiving on cosmetics (whitespace, casing, column order), strict on semantics (correctness of answers).

## 12.2 File format

- Extension `.csv`; encoding **UTF-8** (BOM tolerated and stripped); RFC 4180 quoting (fields containing `,`, `"`, or newlines are double-quoted; `""` escapes a quote). Both `\r\n` and `\n` accepted.
- Delimiter: comma. (Semicolon-delimited exports are detected — if the header line contains `;` and no `,`, the parser retries with `;` and emits warning W-001. Decision: Excel in many locales exports `;`; refusing would break P-TRA.)
- Maximum file size 25 MB; maximum 50,000 data rows per file (§16.7).

## 12.3 File anatomy

```
# schema: qe-csv/1
# pack_id: cswip31-welding-inspection
# title: CSWIP 3.1 Welding Inspection
# version: 3
# language: en
# certification: CSWIP 3.1
# author: QualityEdify Community
# description: Question bank covering the CSWIP 3.1 syllabus.
id,type,question,option_a,option_b,option_c,option_d,option_e,option_f,correct,explanation,topic,subtopic,difficulty,tags,reference,image,audio,video
q0001,single,"What does WPS stand for?","Welding Procedure Specification","Weld Positioning System","Welding Process Sheet","Work Procedure Standard",,,A,"A WPS is the qualified written procedure…","Documentation","Procedures",2,"wps;documents","ISO 15609-1",,,
```

Lines beginning `#` before the header row are **metadata lines** (`# key: value`, keys case-insensitive, order free). The first non-`#` line is the **header row**. Everything after is data. `#` lines after the header are invalid (E-003).

## 12.4 Metadata keys

| Key | Required | Rule |
|---|---|---|
| `schema` | ✔ | must equal `qe-csv/1` (E-001 if missing, E-002 if unknown) |
| `pack_id` | ✔ | 3–64 chars, `[a-z0-9-]`, globally identifies the pack across versions (E-004) |
| `title` | ✔ | 1–120 chars (E-005) |
| `version` | ✔ | positive integer; higher = newer; drives re-import conflict logic §16.5 (E-006) |
| `language` | ✔ | BCP-47 tag, validated as `^[a-z]{2,3}(-[A-Za-z0-9-]+)?$` (E-007) |
| `certification` | ✖ | ≤ 60 chars, default '' |
| `author`, `description`, `license`, `source`, `created`, `updated` | ✖ | free text ≤ 500; unknown keys → W-002 (ignored, preserved on export? **No** — export writes only known keys; decision: round-trip of unknown keys adds storage complexity for no v1 value) |

## 12.5 Columns

Column matching is case-insensitive and order-independent; unknown columns → W-003 (ignored). Required columns must exist in header: `id, type, question, option_a, option_b, correct` (E-010 per missing).

| Column | Req | Type/Rule |
|---|---|---|
| `id` | ✔ | 1–64 chars `[A-Za-z0-9_-]`; unique within file (E-011 dup, E-012 bad chars). Stable across pack versions — the progress-preservation key. |
| `type` | ✔ | `single` \| `multi` \| `truefalse` (case-insensitive; empty → `single` with W-101) |
| `question` | ✔ | non-empty after trim, ≤ 2000 chars (E-013) |
| `option_a`…`option_f` | a,b ✔ | each ≤ 500 chars. Options must be contiguous (gap like a,b,d filled → E-014). `truefalse`: option cells MUST be empty (W-104 if not; options are auto-set to True/False). single/multi: ≥ 2 non-empty options (E-015). |
| `correct` | ✔ | letters A–F, `;`-separated, case/space-insensitive (`a; c` ok). Each must reference a non-empty option (E-016). `single`/`truefalse`: exactly 1 (E-017). `multi`: 1–(options−1) (E-018 if all options correct or none). `truefalse`: `A`(=True) or `B`(=False), or literal `true`/`false` (normalized). |
| `explanation` | ✖ | ≤ 4000 chars; empty → W-105 (explanations are pedagogically core §4.1 — warn, don't block) |
| `topic` | ✖ | ≤ 80 chars; empty → literal topic `"General"` |
| `subtopic` | ✖ | ≤ 80 chars |
| `difficulty` | ✖ | integer 1–5; empty→3; out-of-range/non-numeric → clamped/3 with W-102 |
| `tags` | ✖ | `;`-separated, each ≤ 40 chars, lowercased, deduped; > 20 tags → W-103 (extra dropped) |
| `reference` | ✖ | ≤ 200 chars (code clause etc.) |
| `image` | ✖ | **Reserved v1:** value stored to media_json but not rendered; non-empty → W-106 ("images supported in a future version"). Must look like a relative path or https URL (E-019 otherwise — keeps future semantics clean). |
| `audio`, `video` | ✖ | **Reserved:** non-empty → W-107; stored, unrendered. |

Whitespace: all cells trimmed; internal newlines preserved in question/options/explanation.

## 12.6 Validation error/warning catalog (normative — parser emits exactly these)

**Errors (block import):** E-001 schema line missing · E-002 unsupported schema · E-003 comment after header · E-004..E-007 metadata invalid (per key) · E-008 header row missing/empty file · E-010 required column missing · E-011 duplicate id · E-012 invalid id chars · E-013 empty question · E-014 non-contiguous options · E-015 fewer than 2 options · E-016 correct references empty/unknown option · E-017 wrong number of correct answers for type · E-018 multi with zero/all correct · E-019 malformed media reference · E-020 row field count ≠ header count (malformed CSV row) · E-021 file exceeds size/row caps · E-022 unreadable file/encoding.
**Warnings (import proceeds):** W-001 semicolon delimiter assumed · W-002 unknown metadata key · W-003 unknown column · W-101 type defaulted to single · W-102 difficulty coerced · W-103 excess tags dropped · W-104 options ignored for truefalse · W-105 missing explanation · W-106/W-107 media deferred.
Each finding carries: severity, code, row number (1-based physical line), column name, offending value (truncated 80 chars), human message. Report UI: §6.5 step 2. A file with ≥ 1 error imports nothing (FR-1.4); per-row skipping was **rejected** (silent content holes are worse than a fix-and-retry loop for authors).

## 12.7 Versioning & evolution policy

- `qe-csv/1` is frozen by this document. Future `qe-csv/2` may add columns/metadata; the app maintains one parser per major schema; parsers never guess.
- Backward compatibility promise: qeEdu ≥ 1.0 will always import valid `qe-csv/1` files.
- Adding optional columns within schema 1 is **not** allowed (they'd be W-003-ignored by older apps silently — version bump required instead).

## 12.8 Media strategy (decided now, built later)

v1 parses & stores media references (W-106/107) so packs authored with images are not rejected and need no re-import after upgrade. v1.1 introduces `.qepack` = ZIP(`pack.csv` + `media/`), images rendered from app-private storage. Audio/video: v2 candidates. No network fetching of media ever (OFF-1); https URLs in media cells are stored but will only be shown as tappable source attribution, never auto-fetched.

## 12.9 Localization of content

One pack = one language (metadata `language`). Translated packs are separate files sharing a `pack_id` prefix convention (`cswip31-welding-inspection-ru`) — they are independent packs with independent progress (decision: cross-language progress sharing is pedagogically wrong; recall is language-bound).

## 12.10 Export format

Pack export (FR-1.8) writes canonical QE-CSV/1: metadata block (known keys, current values), header in §12.3 order, rows sorted by topic then question_uid, UTF-8 no BOM, `\n`, comma delimiter, minimal quoting. Progress is never exported here (that's backup's job).

## 12.11 Reference template

`docs/pack_template.csv` (M30) ships the §12.3 example plus 10 documented example rows covering: all three types, multi-correct, tags, references, difficulty range, quoting edge cases (commas/quotes/newlines in text).

---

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
| correct ∧ responseMs > hesitationThresholdMs | `hard` |
| correct ∧ responseMs ≤ fastThresholdMs ∧ consecutive_correct(before this answer) ≥ 2 | `easy` |
| correct otherwise | `good` |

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

- **13.7.1** "Due today" = `due_at ≤ endOfToday(23:59:59.999 local)`. Overdue items remain due until answered.
- **13.7.2** New-question intake counts against `dailyNewLimit` per local `date_key` (count of `was_new` logs today).
- **13.7.3** Nothing is ever auto-buried or auto-skipped; the queue never expires (rejected Anki's bury/leech-suspend automation — silent removal erodes trust).
- **13.7.4** Clock changes/timezone travel: date_keys are computed from local time at the moment of the event; no retroactive rewrites (§15.6.3 for notifications).
- **13.7.5** Vacation catch-up: no special mode; overdue credit (§13.6.5) plus queue ordering (§13.10.3) handle backlogs. Rejected "vacation rescheduling" tools for v1.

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
3. **Weak injection:** if weak items not already included < `floor(sessionSize × weakInjectionPct%)`, add top-up from Weak-Practice ordering (§13.8.4) — these are `extra` kind (§13.13).
4. **New:** `fresh` questions up to `min(remaining capacity, dailyNewLimit − newSeenToday)`; ordered by (pack imported_at asc, topic sort_order, question sort/uid) — authored order respected (decision: authors sequence pedagogically; random new-intake rejected).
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
`level(xp)` = largest L ≥ 1 with `cumulativeXp ≥ 250 × L × (L−1)`. (L1=0, L2=500, L3=1,500, L4=3,000, L5=5,000 … quadratic — early levels fast, later levels steady.) Level-up detection compares before/after session totals → B-04. XP never decreases; no XP for suspended-question operations, imports, or app usage (XP = retrieval work only, §4.6).

## 13.12 Streaks & daily goal

1. **13.12.1** A day is **complete** when `reviews_done(date_key) ≥ dailyGoalReviews` **or** (`reviews_done ≥ 1` ∧ no review/learning items remain due that day ∧ new intake exhausted `min(dailyNewLimit, fresh available)`) — the "small backlog day" clause so users with 3 due items can keep streaks by clearing them.
2. **13.12.2** Day = local date_key; boundary midnight local (§11.2). Goal changes apply from the current day forward.
3. **13.12.3** Evaluation is transactional with each review write; `streak_current`/`streak_best`/`daily_stats.goal_met` updated immediately (no end-of-day job needed for *completing*).
4. **13.12.4 Freezes:** earn 1 per 7 consecutive completed days (at day 7, 14, …), stored max 2. Consumption check runs at first app open of a new day (§13.12.5): for each missed calendar day since `last_open_date_key` (exclusive) that broke completion, consume one freeze and write a `daily_stats` row (`goal_met=0, freeze_consumed=1`, streak preserved); if none left → `streak_current=0`. Multiple missed days consume multiple freezes in date order.
5. **13.12.5** Trigger points for the catch-up evaluation: app bootstrap, app resume from background, and before any Home render where `last_open_date_key ≠ today`. Idempotent by design (keyed on date rows).
6. **13.12.6** Streak repair by backdating is impossible (no manual editing; decision: integrity over mercy — freezes are the mercy).

## 13.13 Custom & Weak practice scheduling

Practice sessions (mode `custom`/`weak`) grade and schedule **normally** — a real retrieval event must update the schedule or the log lies. `review_kind` = `extra` when the item was not due (`fresh` intake in custom practice still counts against dailyNewLimit; when the limit is hit, custom practice serves due→weak→**already-seen** items ordered by longest-un-reviewed, never extra fresh ones). Re-practicing a non-due review item applies §13.6.3 with `d=0` (early review: interval recomputed from current interval — accepted minor deviation from pure SM-2, documented for P-PWR).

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

# 14. Statistics Engine

## 14.1 Principles

Ground truth = `review_log` (immutable) + `daily_stats` (per-day rollup written transactionally with each review). Every metric below defines: formula, source, update trigger, display. Charts use **fl_chart** (inherited from qc_tools; rejected syncfusion — license, and custom painters — effort). All stats compute on demand via SQL aggregates; only `daily_stats` is precomputed (decision: one rollup table covers every per-day chart; further materialization is premature optimization).

## 14.2 Rollup maintenance

On every graded answer, same transaction as the review write: upsert `daily_stats[todayKey]` incrementing reviews_done, correct_done, new_seen (if was_new), time_ms (+response_ms capped 120 s), xp_earned; goal evaluation per §13.12. Session finish adds bonus XP to the same row. Integrity: a debug-only consistency check (test suite, not runtime) recomputes rollups from review_log and diffs.

## 14.3 Metric catalog

| ID | Metric | Formula (exact) | Source | Shown |
|---|---|---|---|---|
| ST-1 | Reviews today / total | `daily_stats[today].reviews_done`; `Σ reviews_done` | rollup | Home, S-40 |
| ST-2 | Accuracy (7/30 d) | `Σ correct_done / Σ reviews_done` over window; 0-review window → "—" | rollup | S-40 |
| ST-3 | **Retention rate (30 d)** | over review_log last 30 d where `review_kind='scheduled' ∧ state_before='review' ∧ interval_before ≥ 7`: `correct/total` (mature retention; young (<7 d) shown separately in S-41) | log | S-40 tile, S-41 |
| ST-4 | Streak current/best | app_meta scalars (§13.12) | meta | Home, S-40, S-50 |
| ST-5 | Time studied | `Σ time_ms` over window | rollup | S-40, S-43 |
| ST-6 | Mastered count | COUNT(review_states matching §13.9) | states | S-40, S-21 |
| ST-7 | Weak count | COUNT(is_weak=1 ∧ ¬suspended) | states | Home, S-40 |
| ST-8 | Activity chart (14 d) | reviews_done/day, bar colored `qeSuccess` when goal_met else primary | rollup | S-40 |
| ST-9 | **Due forecast (14 d)** | per future date_key: COUNT(review_states, ¬suspended, due_at within that local day); day 0 includes overdue | states | S-40 |
| ST-10 | Topic accuracy | per topic over log (join questions), window 90 d: correct/total, min 5 reviews else "insufficient data"; sorted ascending | log | S-42 |
| ST-11 | Learning velocity | per ISO week: COUNT(distinct question first reaching mastery — detected as review_log rows where interval_after ≥ 30 ∧ was first such row for that question) | log | S-43 |
| ST-12 | New/day (30 d) | new_seen/day | rollup | S-43 |
| ST-13 | Heatmap (26 wk, P2) | reviews_done/day → 5 intensity buckets (0, 1–9, 10–19, 20–39, 40+) on primary alpha 0.15/0.35/0.55/0.8/1.0 | rollup | S-44 |
| ST-14 | Pack progress | per pack: counts by UI state mapping (§13.2) as stacked bar | states | S-20/21 |
| ST-15 | Session accuracy | session row counters | sessions | S-31 |

## 14.4 Update frequency & performance

Providers watch the underlying drift tables; recompute on change with 300 ms debounce for chart providers. Budgets: any single metric query ≤ 50 ms at 500k log rows (indexes §11.6; verified M28). History horizon: charts read at most 366 days; lifetime totals come from rollup sums (single index scan).

## 14.5 Chart specs (fl_chart, dataviz-consistent)

Shared rules: axis labels `bodySmall`; grid lines onSurfaceVariant@15%; no chart legends where color = single series; tooltips on touch showing exact values; bars radius `rSmall` top; empty/insufficient states per §6.7. ST-8/9: BarChart, 14 groups, y auto-scaled to nice steps. S-41 retention: LineChart, 90 points weekly-averaged to ≤ 13 points, two series (mature primary, young onSurfaceVariant), y 0–100%. ST-11/12: BarChart weekly. Heatmap: custom `GridView` of colored `QePanel` cells (not fl_chart).

## 14.6 Weak-areas view (S-42)

Table: topic, pack, accuracy %, weak count, total reviews; ascending accuracy; rows tap → S-22 filtered. Purpose: direct P-CAN's J-4 loop.

## 14.7 Exam-readiness (explicit non-feature)

No composite "readiness score" in v1 — any formula would be pseudoscience without calibration data; rejected to protect trust. Mastery % per pack (ST-14) is the honest proxy.

## 14.8 Achievements catalog (engine lives with gamification; data §11.4.8)

Evaluation: after each graded answer, session finish, import success, and streak update — the engine receives typed events and checks only achievements subscribed to that event type (constant map, no reflection).

| Code | Name | Trigger (exact) | Group |
|---|---|---|---|
| `first_steps` | First Steps | first session finished | Consistency |
| `streak_7` / `streak_30` / `streak_100` | Week One / Monthly / Centurion | streak_current reaches 7/30/100 | Consistency |
| `goal_50` | Regular | 50 lifetime goal-met days | Consistency |
| `early_bird` | Early Bird | session finished with all reviews before 09:00 local | Consistency |
| `reviews_100` / `1000` / `10000` | Century / Grinder / Machine | lifetime reviews reach N | Volume |
| `perfect_20` | Flawless | session ≥ 20 answers, 100% correct | Volume |
| `xp_10000` | XP Collector | total XP ≥ 10,000 | Volume |
| `mastered_50` / `mastered_500` | Solid Ground / Rock | mastered count reaches N | Mastery |
| `comeback_25` | Comeback | 25 lifetime weak-cures (§13.8.2) | Mastery |
| `topic_master` | Topic Master | first topic fully mastered | Mastery |
| `pack_complete` | Pack Complete | first pack fully mastered (§13.9) | Mastery |
| `first_import` | Librarian | first successful user-file import | Collection |
| `packs_5` | Collector | 5 active packs | Collection |
| `explorer` | Explorer | used search, browser, and stats at least once each | Collection |

Progressive achievements store `progress`; unlock writes `unlocked_at`, celebration queue per §6.6/J-9. Locked achievements show progress bars except `early_bird`/`perfect_20` (surprise class — shown as "?" until unlocked; the only two).

---

# 15. Notification Engine

## 15.1 Stack & decision

`flutter_local_notifications` + `timezone`/`flutter_timezone` for tz-correct scheduling. All notifications are **local & deterministic** (no push, no FCM — NG1/OFF-1). Windows: supported via the plugin's Windows implementation; where a capability is missing on a platform the service degrades silently (capability flags checked at runtime, never crash — NFR-2).

## 15.2 Notification catalog (complete — no others may exist)

| ID | Channel | Default | Time | Content rules | Tap deep link |
|---|---|---|---|---|---|
| N-1 Daily reminder | `daily` | opt-in @ onboarding, 19:00 ⚙ | user-chosen, daily | "{dueCount} questions ready · ~{est} min" (est = dueCount×20 s rounded up to min); if dueCount=0 ∧ new available: "Time to learn something new"; if nothing at all: **suppressed** | `qeedu://session/daily` |
| N-2 Streak-at-risk | `streak` | on when N-1 on ⚙ | 21:30 fixed | only if streak ≥ 3 ∧ today incomplete ∧ app not opened since 21:00: "Day {n} of your streak — {remaining} reviews to keep it" | `qeedu://session/daily` |
| N-3 Weekly summary | `summary` | **off** ⚙ | Sun 18:00 | "This week: {reviews} reviews · {accuracy}% · streak {n}" | `qeedu://stats` |

Weak-question nudges ride inside N-1 copy when weakCount ≥ 10 ("…including {weakCount} weak") — a separate weak notification was rejected (max-2/day rule §15.7).

## 15.3 Scheduling mechanics

- IDs fixed: N-1=1001, N-2=1002, N-3=1003 (single instance each, `zonedSchedule` with `matchDateTimeComponents` daily/weekly recurrence).
- Content freshness: since payloads are computed at schedule time, the service **reschedules all enabled notifications** (cancel+schedule with freshly computed copy) at: app bootstrap, app pause (background), settings change, review-count changes at session end, timezone change signal, and (Android) BOOT_COMPLETED via the plugin's reboot persistence. Estimated counts may be a few hours stale — accepted; exactness would need background workers (rejected: battery, complexity, platform variance).
- N-2's "app not opened since 21:00" is approximated by canceling N-2 for today whenever the goal completes or the app is opened after 21:00.

## 15.4 Permission & OS-state handling

First enable flows through D-11 rationale → OS prompt. Runtime states handled: granted (schedule), denied (settings rows disabled with explainer + "Open system settings" via plugin API), revoked-later (detected at reschedule → toggles flip off with one-time snackbar). Android 12+ exact-alarm: use inexact daily scheduling (`androidScheduleMode: inexactAllowWhileIdle`) — decision: minute-precision is unnecessary for reminders; avoids the SCHEDULE_EXACT_ALARM permission entirely.

## 15.5 Deep-link handling

Notification tap payload = the §9.6 URI; cold start routes after bootstrap/gates; warm start `go()`s directly. If a live session exists, `qeedu://session/daily` resumes it instead of building a new queue.

## 15.6 Edge cases (normative behaviors)

1. **DST shift:** `zonedSchedule` with tz database keeps 19:00 wall-clock. 2. **Timezone travel:** on detected tz change (bootstrap check vs stored tz), reschedule all (wall-clock semantics preserved). 3. **Backward clock jumps:** may cause a duplicate N-1 in one day — accepted, harmless. 4. **Restore to new device (J-7):** after restore, reschedule from restored settings (no stale channel state). 5. **Streak freeze night:** N-2 copy never mentions freezes (freeze consumption is silent mercy, §13.12.4); Home shows the freeze-consumed notice next morning (one-time banner). 6. **Locale/format:** copy through l10n pipeline (M27).

## 15.7 Volume & tone caps

Hard cap: ≤ 2 notifications per calendar day (N-3 counts toward it; scheduler enforces by suppressing N-1 on N-3 days? **No** — N-3 is weekly at 18:00 and N-1 daily: on Sundays both may fire; cap interpreted as: never more than N-1+one other; N-2 suppressed on days N-3 fired). No sounds beyond channel defaults; no vibration customization; no full-screen intents; no badge counts (Android default only).

## 15.8 Copy rules

Factual, warm, zero guilt. Banned: "Don't lose", "You're falling behind", "Last chance", emoji spam (max 1 emoji, only in N-1 when goal already met). All strings in the l10n catalog with copy reviewed against this rule at M27.

---

# 16. Import Engine

## 16.1 Pipeline (fixed stages)

`pick → read → parse → validate → plan → preview/confirm → write → report`, mapping 1:1 to wizard steps (§6.5). Stages `read..plan` run in a background isolate (`Isolate.run`); `write` runs on the main isolate inside ONE drift transaction (drift connections aren't shared across isolates; write throughput is fine per PERF-4 since parsing dominated).

## 16.2 Read & decode

file_picker → bytes; size gate (E-021); UTF-8 decode with BOM strip; on malformed UTF-8 → E-022 (no charset guessing — decision: silent mojibake is worse than asking the author to re-export as UTF-8; the report links to the authoring guide).

## 16.3 Parse & validate

`csv` package with §12.2 delimiter logic → row records with physical line numbers preserved (quoted newlines accounted). Metadata block parsed first (§12.4). Every §12.6 rule evaluated; findings accumulate (never fail-fast — authors want the full list); progress callback every 250 rows → wizard progress bar.

## 16.4 Plan (diff computation)

Loads existing pack by `pack_uid` (if any) and computes per-question actions keyed on `question_uid`:
| Existing? | content_hash equal? | Action |
|---|---|---|
| no | — | **add** |
| yes | yes | **unchanged** (bump nothing) |
| yes | no | **update** (content columns replaced; review_state untouched) |
| in DB, not in file | — | **remove** → `is_active=0` + suspended from queues (hard delete rejected: destroys log context; inactive questions hidden everywhere except log-derived stats) |
Delta summary feeds wizard step 3.

## 16.5 Conflict & duplicate policy

1. **16.5.1 Same `pack_uid`:** user chooses (radio, §6.5): Update-keep-progress (default; applies the §16.4 plan), Replace-reset (delete pack cascade, fresh import), Import-as-copy (new pack_uid = `{uid}-copy-{n}`, fresh progress).
2. **16.5.2 content_hash** = SHA-256 of `normalize(stem)|qtype|normalize(options joined \x1f)|correct indices|normalize(explanation)`; normalize = trim, collapse internal whitespace, lowercase. Used for change detection (above) and cross-pack duplicate **warning** (W-201 "n questions duplicate other packs" — informational only; blocking cross-pack dupes rejected: legitimate syllabus overlap).
3. **16.5.3 Version regression:** incoming `version <` stored → wizard warns prominently but allows (trainer rollback is legitimate).
4. **16.5.4 Progress preservation invariant (testable):** after Update-keep-progress, every unchanged/updated question keeps identical review_state values.

## 16.6 Write, progress, rollback

Single transaction: upsert pack meta → upsert topics → batched question writes (500/batch, progress events between batches) → question_count update → FTS sync (triggers) → commit. Cancel (D-03) or any exception → transaction rollback → DB bit-identical to before → wizard error state (§18). After commit: snackbar-free (wizard summary IS the confirmation); Home/Library streams update reactively.

## 16.7 Limits & hostile input

Caps: 25 MB file, 50k rows/file, 100k questions total (E-021 variants). Cell caps per §12.5 enforced as validation errors, so no giant-string memory spikes; parser streams line-by-line (never whole-file string split). CSV cells beginning `=`, `+`, `-`, `@` are data here (no spreadsheet re-export of untrusted content in v1; export FR-1.8 prefixes `'` to such cells — formula-injection hygiene for files users open in Excel).

## 16.8 Backup / restore (same engine family, M23)

1. **Format:** `.qebackup` = ZIP containing `manifest.json` (format=1, app version, schemaVersion, created_at, row counts) + `data.db` (clean `VACUUM INTO` copy) + `settings.json` (SharedPreferences export).
2. **Create:** VACUUM INTO temp → zip → OS save/share; last-backup timestamp to app_meta.
3. **Restore:** pick → manifest sanity (format, schemaVersion ≤ current else refuse "newer version") → D-09 → close DB → replace file → reopen (migrations §11.7) → import settings → reschedule notifications → restart-to-Home.
4. **Failure atomicity:** current `data.db` renamed `.pre_restore` first; any restore failure swaps back and reports; `.pre_restore` deleted only after first successful post-restore query.

---

# 17. Search Engine

## 17.1 Architecture

SQLite **FTS5** virtual table (§11.4.10), external-content against `questions`, sync via SQL triggers (created in the M22 migration; backfill INSERT for existing rows). Tokenizer `unicode61 remove_diacritics 2` (technical vocab + accented names; stemming rejected — porter mangles codes like "MT", "PT", "ASME").

## 17.2 Query semantics

User input → sanitized FTS query: split on whitespace, strip FTS operators (`" * ( ) :`), each term suffixed `*` (prefix match), AND-joined. Empty after sanitize → no query. Results ranked `bm25(question_fts)` asc, secondary question id asc (stable). Snippet: `snippet()` on stem/options, 10-token window, match highlighted via `<b>` markers parsed to TextSpans (never rendered as HTML).

## 17.3 Filters & scope

Search composes with B-01 filters as SQL: FTS rowid join → questions/review_states predicates (state, weak, suspended, difficulty, topic, pack, is_active=1). Scope selector limits pack_id. Grouping by pack in the results list is presentation-side over the paged query (50/page).

## 17.4 Performance

Debounce 300 ms; queries LIMIT 50; budget ≤ 200 ms @ 50k (PERF-5, verified M28 with a generated corpus). FTS index adds ~30–40% of text size — accepted (§11.8).

## 17.5 Fuzzy & future

v1 "fuzzy" = prefix matching only. Trigram/spellfix (rejected: SQLite ext availability varies) and semantic search (NG11) are out. The `SearchRepository` API (`search(text, filters, page)`) is the seam a future engine would re-implement — no speculative abstraction beyond this one interface.

---

# 18. Error Handling Strategy

## 18.1 Philosophy

Errors are states, not surprises: every async boundary returns through `AsyncValue`; every failure surface in §6.13 has designed UI. The learning loop is sacred: import/stats/notifications/search failures never block Session flow (NFR-2).

## 18.2 Exception taxonomy (`core/errors/qe_exception.dart`)

`QeException` (abstract: `code`, `message`, `cause`, `stack`) →
- `StorageException` (codes: `db_open`, `db_migrate`, `db_write`, `db_corrupt`, `disk_full`)
- `ImportException` (`file_read`, `file_too_large`, `encoding`, `validation` [carries findings list], `conflict_state`, `cancelled`)
- `BackupException` (`create_failed`, `manifest_invalid`, `version_newer`, `restore_failed_reverted`)
- `NotificationException` (`permission_denied`, `schedule_failed`)
- `SearchException` (`fts_unavailable`)
Unknown/unexpected → wrapped as `UnexpectedException` with original preserved. Engines (pure domain) throw only `ArgumentError` on contract violations — anything else there is a bug by definition.

## 18.3 Handling matrix

| Layer | Rule |
|---|---|
| DAO/data | catch platform/drift errors → map to typed QeException → rethrow |
| Repository | no UI decisions; may retry idempotent reads once |
| Controller | `AsyncValue.guard`; logs via QeLog; never swallows |
| Widget | renders `AsyncValue.when`; error → QeErrorState with §18.5 copy + retry (re-invokes controller) |
| Zone (`main`) | last resort → QeLog ring buffer; if pre-runApp → S-90 |

## 18.4 Specific recovery behaviors

- **DB corrupt at open:** attempt `.recover` copy? **No** — show S-90 variant offering "Restore from backup" and "Reset app data" (typed confirm). Silent auto-repair rejected (data honesty).
- **Disk full during write:** transaction rolls back; dialog explains + suggests freeing space; app remains usable read-only-ish (writes keep failing gracefully).
- **Import isolate crash:** wizard step-2 error card with retry; file never partially applied (§16.6).
- **Notification schedule failure:** toggle stays on, warning row appears in Settings ("couldn't schedule — check system settings"); retried on next reschedule trigger.
- **Chart/query failure:** per-card inline error, siblings unaffected.
- **Restore failure:** §16.8.4 auto-revert, then dialog.

## 18.5 User-facing copy catalog (excerpt pattern — full table maintained in l10n at M27)

Formula: what happened (plain) + what to do. E.g. `db_write`: "Couldn't save your progress. Free up some space and try again." `file_read`: "That file couldn't be opened. Check it still exists and try again." Codes shown small ("Error IMP-validation") for reports. Never blame the user; never show raw exceptions outside the expandable details.

## 18.6 Crash resistance & logging

`runZonedGuarded` + `FlutterError.onError` → QeLog (ring buffer 200). Release builds: no crash upload (SEC-1); S-90 "Copy details" copies ring buffer + device/app info for manual GitHub/Telegram reports. Debug: full verbose console.

---

# 19. Performance Strategy

## 19.1 Budgets

Normative table in §2.3 (PERF-1…8). M28 is the enforcement milestone; every budget gets a repeatable measurement procedure documented in `docs/performance.md` (M28).

## 19.2 Startup

Bootstrap order: run native splash → open DB (migrations) → load settings → streak catch-up (§13.12.5) → runApp; notification reschedule and pack-count queries deferred post-first-frame (`addPostFrameCallback`). No synchronous I/O before first frame beyond DB open (measured; if DB open > 400 ms at 50k, move behind splash progress — decided fallback, not an option to explore).

## 19.3 Lists & memory

All lists `ListView.builder`/`SliverList`; browse/search paged 50 (§11.9); queue holds ids only (§11.9); images (v1: sample-pack assets only) via `Image.asset` with explicit `cacheWidth`. Providers `autoDispose` on detail screens; long-lived providers limited to shell-level data (settings, counts, active session).

## 19.4 Rendering & animation

`const` everywhere possible; stagger cap 8 (MO-1); confetti ≤ 80 particles, single CustomPainter; charts limited to ≤ 100 points (weekly aggregation §14.5); no `Opacity` widgets in lists (use color alpha); `RepaintBoundary` around charts and the session progress bar.

## 19.5 Database

WAL; indexes §11.6; transactions batch 500 (§16.6); aggregates in SQL never Dart; `EXPLAIN QUERY PLAN` spot-checks for queue/stats/search queries recorded in M28 notes; FTS rebuilt only via triggers (never full rebuild at runtime).

## 19.6 Import & isolates

Parse/validate/hash in `Isolate.run` (PERF-4); progress via message batching (every 250 rows); memory: line-streamed parsing, findings capped at 500 entries shown ("+n more" in report; full list exportable to clipboard).

## 19.7 Optimization checklist (run at M28, results recorded)

1. DevTools timeline on: Home first render, session answer tap, question transition, import 10k, search typing — zero frames > 16 ms on desktop / > 33 ms on mid-Android for interactions.
2. Memory snapshot at 50k questions after 10-minute session ≤ PERF-7.
3. Cold-start traces ×5, median vs PERF-1.
4. DB size report vs PERF-8.
5. `flutter build --analyze-size` for APK bloat (> 30 MB investigate).
6. Battery sanity: no wakelocks, no timers when backgrounded (verify no periodic timers exist outside session screen).

---

# 20. Accessibility

Target: WCAG 2.1 AA equivalents for a native app; enforcement milestone M26 (but rules apply from M1 — the widget kit bakes them in).

## 20.1 Visual

- Contrast ≥ 4.5:1 body text, ≥ 3:1 large text/icons in BOTH themes; the §8.1.1 semantic colors were chosen with dark/light variants for this — M26 verifies with a contrast tool and adjusts tokens (token change = plan changelog entry).
- Correct/incorrect never encoded by color alone: QeOptionTile pairs color with icons (✓/×) and shape (fill vs outline) (§8.6).
- Font scaling: all screens functional at 200% (`MediaQuery.textScaler` respected; no fixed-height text containers; QeStatTile values use `FittedBox`).
- Focus indicators visible on desktop (default M3 focus rings; never disabled).

## 20.2 Screen readers (TalkBack / Narrator / VoiceOver best-effort)

- Every interactive widget: `Semantics` label + hint where non-obvious. Kit widgets own their semantics (screens get them for free).
- Session flow contract: stem announced on question change (`SemanticsService.announce`); options announced as "Option A of D: {text}, radio button/checkbox, (selected)"; result announced ("Correct." / "Incorrect. Correct answer: {text}") before the explanation is focusable; progress announced every 5 questions.
- Decorative icons `excludeSemantics`; charts get a semantic summary string ("Reviews last 14 days, average 23, today 18") — data tables are NOT read cell-by-cell.
- Celebration sheets: focus moves to the sheet title; confetti is semantics-excluded.

## 20.3 Touch & pointer

Min target 48×48 dp everywhere (kit-enforced); no long-press-only or swipe-only actions (INS persona §3.3); hover states on desktop for tiles/buttons (M3 defaults); mouse wheel + scrollbar (`Scrollbar` visible on desktop list screens).

## 20.4 Keyboard map (desktop, M25; implemented via `Shortcuts`/`Actions` at shell + session scope)

| Keys | Action |
|---|---|
| `1`–`6` / `A`–`F` | select option 1–6 |
| `Enter` / `Space` | commit answer (multi: confirm) / Next on reveal |
| `Esc` | Close session (D-01) / dismiss dialog/sheet |
| `Ctrl+1..4` | switch tab Home/Library/Stats/Profile |
| `Ctrl+F` | search (S-24) |
| `Ctrl+I` | import wizard |
| `Ctrl+,` | settings |
| `F` | toggle weak flag (session reveal phase) |
| `Tab`/arrows | standard focus traversal (never trapped; dialogs cycle internally) |

Shortcuts are also listed in a Settings→About "Keyboard shortcuts" expandable (desktop builds only).

## 20.5 Reduced motion & other

§8.11.5 rule (setting OR OS `disableAnimations`). No autoplaying media (none exists). No time-limited interactions anywhere (response-time grading measures but never cuts off — an unanswered question just waits).

## 20.6 M26 audit checklist (gate)

TalkBack full J-1 walkthrough; Narrator (Windows) J-3; keyboard-only J-3 + J-6; 200% font sweep of all §6 screens; contrast scan both themes; reduce-motion sweep (no residual movers); a11y-focused golden set (§21.4) green.

---

# 21. Testing Strategy

## 21.1 Pyramid & tooling

Unit (majority; pure domain) → widget (kit + screens with fakes) → integration (critical journeys on device/desktop). Tools: `flutter_test`, `mocktail` (rejected mockito: codegen), drift in-memory (`NativeDatabase.memory()`) for repository tests, `integration_test` for E2E, plain `matchesGoldenFile` goldens (rejected golden_toolkit: discontinued; alchemist: unneeded layer).

## 21.2 Unit tests (must-have inventory)

- **SRS engine:** the FULL decision space — every (state × grade) cell of §13.6, every §13.15 worked example verbatim, EF clamps, fuzz determinism, overdue credit, rounding edges (interval 1,2,3), max-interval cap, both step presets. **Coverage of the engine: 100% lines & branches (CI-enforced on the engine package path).**
- **Grade derivation (§13.5.2):** threshold boundaries (exactly at 6,000/25,000 ms), multi all-or-nothing, first-answer-never-easy.
- **Queue builder (§13.10):** priority order, truncation, weak injection cap, new-limit interaction, interleave pass, resume serialization round-trip.
- **XP/levels/streak (§13.11–12):** multipliers, crossing bonuses, level thresholds (499/500/1500 boundaries), freeze consumption sequences (0/1/2 freezes × 1/2/3 missed days), the small-backlog clause.
- **CSV validator (§12.6):** one test per error/warning code minimum + the template file parses clean + quoting/BOM/semicolon/newline-in-cell fixtures.
- **Import planner (§16.4/16.5):** add/update/remove/unchanged matrix, progress-preservation invariant, hash normalization.
- **Weak detector (§13.8):** both triggers, cure, manual flag interplay.
- **Stats formulas (§14.3):** fixture log → exact expected values (esp. ST-3 maturity filter, ST-9 forecast day-0 overdue inclusion).
- Achievements: every trigger in §14.8 fires exactly once.

## 21.3 Widget tests

Every kit widget (§8.6): renders, states, semantics labels, min sizes. Screen-level: S-30 full answer cycle (fake controller), S-25 step transitions incl. error report rendering, S-10 all four CTA states, dialogs D-01/04/09 behaviors (typed confirm gate), B-01 filter application.

## 21.4 Golden tests

QeOptionTile ×6 states, QePanel/StatTile/PackCard, S-30 asking+revealing, S-31, S-10 populated — each × (dark, light) × (compact, expanded) × (1.0, 2.0 text scale for S-30). Goldens generated on CI's Linux runner only (`--tags golden` skipped locally on other OSes to avoid rendering diffs — documented in CONTRIBUTING).

## 21.5 Integration tests (device/desktop, CI on Linux desktop + Android emulator)

IT-1 = J-1 condensed (fresh install → sample pack → 5 answers → summary → verify DB rows). IT-2 = J-2 (import fixture CSV 2k rows, verify counts + re-import update preserves states). IT-3: session resume after forced restart. IT-4 = J-7 backup/restore round-trip equality (table row counts + spot checks). IT-5: time-travel harness (fake clock) — day 1 learn / day 2 due queue correctness / day 3 streak+freeze.

## 21.6 Manual QA & regression

Each milestone defines its manual checklist (Ch. 23). Release regression = run all J-1…J-9 scripts on Android phone + Windows + one tablet/emulator profile, both themes. Bug policy: every fixed bug lands with a regression test in the same PR (no exceptions; Ch. 24).

## 21.7 CI gates (M0)

GitHub Actions: `flutter analyze` (zero infos allowed with `--fatal-infos`), `dart format --set-exit-if-changed`, unit+widget tests with coverage (fail < 70% overall; 100% engine path), drift schema verification, golden job, integration job (Linux desktop headless + Android emulator on main-branch merges), build jobs (APK debug, Windows) as smoke.

---

# 22. Open Source Strategy

## 22.1 License

**MIT.** Why: maximal adoption/contribution simplicity for an app whose moat is community content, not code secrecy; compatible with all approved deps. Rejected: GPLv3 (deters org contributors; complicates future store distribution nuances), Apache-2.0 (patent clause value negligible here vs MIT's simplicity — and ecosystem consistency preferred). Content packs may carry their own licenses via the CSV `license` metadata (§12.4).

## 22.2 Repository

Single repo `qe_edu` (structure §10.2 + `.github/`). No monorepo/melos (one app; YAGNI). Default branch `main`, protected: PRs only, CI green, 1 review (maintainer may self-merge trivial docs).

## 22.3 Community files (all M30 unless noted)

README (badges, screenshots, feature list, install, quickstart, pack-format teaser, architecture pointer to this plan), CONTRIBUTING (setup, test, style §10.10–11, PR checklist, golden policy §21.4), CODE_OF_CONDUCT (Contributor Covenant 2.1), SECURITY.md (private disclosure contact), LICENSE (M0), CHANGELOG (Keep-a-Changelog, from M0), `docs/`: this plan, `pack_format.md`, `algorithm.md`, `pack_template.csv`, `performance.md`, ADR mirror (§22.6).

## 22.4 Issue/PR templates

Issue forms: Bug (version, platform, steps, expected/actual, error code from §18.5), Feature request (problem, proposal, alternatives — labeled `needs-plan-decision`: features require a plan-document amendment before implementation, per contract), Pack problem (pack, row, code). PR template: linked issue, milestone reference, checklist (analyze/format/tests/goldens/docs/plan-consistency).

## 22.5 Versioning & releases

SemVer for the app; pubspec `version` = source of truth; tags `vX.Y.Z`; CI release workflow on tag: build+sign AAB/APK, Windows MSIX, attach to GitHub Release with generated notes from CHANGELOG. Pre-1.0 milestones may ship `0.x` pre-releases from M14 onward (first usable loop) for early feedback. QE-CSV schema versions independently (§12.7).

## 22.6 Decision governance

This plan = the ADR log. Amendments: PR editing this document with a `## Changelog` entry (appendix) + version bump, reviewed by maintainer, BEFORE implementing PRs. Labels `plan-amendment` connect the pair.

---

# 23. Implementation Roadmap

## 23.0 Ground rules (apply to EVERY milestone)

**Execution protocol per milestone:** (1) re-read the referenced plan sections; (2) create/modify ONLY the listed files (plus their tests and generated files); (3) run `dart format`, `flutter analyze --fatal-infos`, `flutter test` — all green; (4) run the milestone's Manual QA checklist; (5) run its Regression checklist; (6) update CHANGELOG; (7) commit (Conventional Commits, one milestone = one PR/commit series). Milestones MUST be executed in numeric order; none may be skipped, merged, or reordered.

**Standard Definition of Done (S-DoD)** — every milestone additionally requires: compiles on Android + Windows; analyzer zero issues; all existing + new tests pass; no TODO/FIXME left (Ch. 24); public APIs dartdoc'd; only planned files touched; CHANGELOG entry; plan-consistency self-check ("does anything I built contradict the plan?" — if yes, STOP and escalate).

**Standard Rollback (S-RB):** each milestone lands as an atomic PR; rollback = `git revert` of that PR. Milestones with migrations/generated schema additionally: never edit a shipped migration — roll forward with a new migration instead (§11.7); pre-1.0, a reverted milestone that shipped a migration also reverts the migration (no public users yet — noted per milestone where relevant).

**Standard Regression (S-REG):** full `flutter test` suite + boot the app on Android emulator and Windows: Home renders, tab switching works, no console errors. Milestones ≥ M12 add: run one Daily Session end-to-end with the sample pack.

Complexity legend as §5. "AC" = acceptance criteria. File lists name the essential files; sibling test files (`test/...` mirrors) are always implied.

---

### M0 — Repository scaffold & CI
**Objective:** compilable empty app + quality gates. **Refs:** §10.2, §10.4, §21.7, §22.
**Create:** Flutter project (`com.qualityedify.qeedu`, name `qe_edu`); `analysis_options.yaml` (§10.11 lints); `.github/workflows/ci.yaml` (§21.7 minus golden/integration jobs — added later); `LICENSE` (MIT); `CHANGELOG.md`; stub `README.md`; folder skeleton §10.2 with placeholder `app.dart` showing an empty scaffold; add all §10.4 runtime deps (dev deps as needed per milestone is allowed but list them now in pubspec).
**Modify:** —. **Deps:** —. **Cx:** M.
**AC:** `flutter run` shows blank scaffold on Android+Windows; CI green on first PR; analyzer/format gates demonstrably fail a deliberately bad commit (test once, then fix).
**Risks:** dependency resolution conflicts → resolve at M0, record versions via lock file.
**Manual QA:** clone fresh → `flutter pub get` → run both platforms. **Regression:** S-REG (trivial). **DoD:** S-DoD. **Rollback:** S-RB. **Expected output:** running skeleton + green CI badge.

### M1 — Design system core
**Objective:** the entire Chapter 8 token/theme/widget kit, in isolation. **Refs:** Ch. 8.
**Create:** `core/theme/qe_tokens.dart` (QeSpace, radii, QeDurations), `qe_colors.dart` (QeColors ThemeExtension, §8.1.1), `qe_theme.dart` (light+dark ThemeData: color schemes, app bar theme §8.6, input/button/segmented/dialog/sheet/snackbar themes per §8.4–8.9); all §8.6 widgets (one file each) except session-specific QeOptionTile/QeQuestionRow/QePackCard/QeProgressRing/QeCelebration which arrive with their features; `QeMotion` helper (§8.11); a **debug-only gallery screen** (`core/widgets/dev_gallery.dart`, reachable only in debug builds via a temporary home) rendering every widget in every state.
**Modify:** `app.dart` (themes + gallery home in debug). **Deps:** M0. **Cx:** L.
**AC:** gallery shows all widgets, both themes, matching §8 specs (spot-check radius 5, qePanel tint, pressed states, ALL-CAPS headers); widget tests for each kit widget (render + semantics + 48 dp).
**Risks:** token drift from qc_tools feel → compare gallery side-by-side with qc_tools screenshots before sign-off.
**Manual QA:** gallery sweep dark/light, font scale 200%. **Regression:** S-REG. **DoD:** S-DoD. **Rollback:** S-RB. **Output:** themed component library + gallery.

### M2 — App shell & navigation
**Objective:** go_router tree, 4-tab shell, placeholder screens, redirect gate. **Refs:** Ch. 9, §6.1, §8.12.
**Create:** `core/router/routes.dart`, `app_router.dart`; shell scaffold widget (NavigationBar/Rail switch at 840 dp); placeholder screens for S-10/20/40/50 (QeEmptyState "coming soon") + S-01 placeholder.
**Modify:** `app.dart` (router). **Deps:** M1. **Cx:** M.
**AC:** all §9.3 routes navigate; back behavior per §9.5 verified on Android; rail appears ≥ 840 dp (resize Windows window); onboarding redirect works via a debug settings toggle.
**Risks:** back-behavior edge cases → widget tests with `TestWidgetsFlutterBinding` navigation assertions.
**Manual QA:** tab-switch state retention (scroll a list, switch, return); deep link `qeedu://stats` on Android via adb. **Regression:** S-REG. **DoD/RB:** standard. **Output:** navigable app skeleton.

### M3 — Settings service & Appearance
**Objective:** persisted settings pipeline + working theme/reduce-motion controls + S-60 skeleton. **Refs:** §6.10, §10.8.
**Create:** `core/settings/settings_service.dart` (typed facade over SharedPreferences, all §6.10 keys with QeDefaults), `settings_providers.dart`; `features/settings/presentation/settings_screen.dart` (sections scaffolded; GENERAL/LEARNING rows present but disabled until their engines land — visible with "available soon" subtitle? **No** — hidden until functional; decision: never show dead controls); APPEARANCE section functional.
**Modify:** router (settings route), `app.dart` (themeMode from provider). **Deps:** M2. **Cx:** M.
**AC:** theme switch persists across restarts; reduce-motion toggles QeMotion behavior in gallery; unit tests for service defaults/round-trips.
**Risks:** settings key sprawl → single `QeSettingsKeys` constants class, reviewed against §6.10.
**Manual QA:** restart persistence both platforms. **Regression:** S-REG + M1 gallery unaffected. **Output:** working Settings→Appearance.

### M4 — Database layer
**Objective:** full Drift schema v1 (§11.4 minus FTS), DAOs, migration scaffold, providers. **Refs:** Ch. 11.
**Create:** `core/db/qe_database.dart`, `tables/*.dart` (all §11.4 tables), `daos/` (PackDao, QuestionDao, ReviewDao, SessionDao, StatsDao, MetaDao — query surface only as needed by later milestones, grown incrementally), drift schema export + schema test; `database_provider.dart`; `core/utils/clock.dart`, `date_utils.dart` (dateKey, dueFrom §13.6.3).
**Modify:** `main.dart` (async init + ProviderScope overrides). **Deps:** M0 (parallel-safe with M1–3 but executed in order). **Cx:** L.
**AC:** app boots creating the DB; schema test passes; in-memory DAO round-trip tests for every table; WAL + FK pragmas verified in a test.
**Risks:** schema mistakes are expensive later → cross-check every column against §11.4 literally in review.
**Manual QA:** fresh install boots; DB file exists; reinstall clean. **Regression:** S-REG. **Rollback:** S-RB + pre-1.0 migration note. **Output:** persistence foundation.

### M5 — CSV parser & validator (pure Dart)
**Objective:** complete QE-CSV/1 reader: metadata, rows, findings, hashes — zero UI. **Refs:** Ch. 12, §16.2–16.3, §16.5.2.
**Create:** `features/import/domain/`: `pack_csv_parser.dart`, `pack_validator.dart`, `validation_finding.dart` (codes enum mirroring §12.6), `parsed_pack.dart` models, `content_hash.dart`; fixture files under `test/fixtures/csv/` (valid template, every E/W code, BOM, semicolon, quoted-newline, 2k-row generated).
**Modify:** —. **Deps:** M0. **Cx:** L.
**AC:** one unit test per §12.6 code; template fixture parses with zero findings; 2k-row fixture parses < 1 s in test; hash normalization tests (§16.5.2).
**Risks:** RFC 4180 edge cases → rely on `csv` package + explicit fixtures for quirks.
**Manual QA:** none (pure). **Regression:** S-REG. **Output:** a bulletproof content ingester.

### M6 — Import wizard (happy path)
**Objective:** S-25 steps 1–5 for a NEW pack, wired to M4/M5; transactional write. **Refs:** §6.5, §16.
**Create:** `features/import/data/import_repository.dart` (plan+write §16.4/16.6, new-pack path), `presentation/`: `import_wizard_screen.dart`, step widgets (picker, validation report, preview, progress, summary), `import_controller.dart`; `FilePickerService` wrapper.
**Modify:** router (`/import`), Library placeholder (+ import action). **Deps:** M4, M5. **Cx:** L.
**AC:** J-2 steps 1–5 pass with the template fixture on both platforms; cancel-before-write leaves DB untouched (test); error report renders codes/rows.
**Risks:** isolate/main-thread handoff → parse in `Isolate.run` returning plain data (already pure from M5).
**Manual QA:** import template CSV; import a deliberately broken CSV → report readable; rotate mid-wizard (Android). **Regression:** S-REG. **Output:** users can get content in.

### M7 — Import conflicts, updates & large files
**Objective:** re-import flows (§16.5), delta plan (§16.4), isolate + chunked progress + cancel/rollback (§16.6), caps (§16.7).
**Create:** conflict step widget; delta computation in repository; cancellation token plumbing.
**Modify:** M6 files. **Deps:** M6. **Cx:** M.
**AC:** update-preserving-progress invariant test (§16.5.4); replace & copy paths tested; 10k-row import meets PERF-4 on desktop (record number); cancel mid-write rolls back (test + manual).
**Risks:** transaction length vs cancel latency → check token between 500-row batches.
**Manual QA:** J-2 including v2 re-import; cancel at ~50%. **Regression:** S-REG + M6 happy path. **Output:** trainer-grade import.

### M8 — Library: pack list & detail
**Objective:** S-20, S-21, pack actions (archive/delete/reset + D-04/D-05). **Refs:** §6.5, §11.5.
**Create:** `features/library/data/library_repository.dart` (watch queries, counts, actions), `presentation/`: `library_screen.dart`, `pack_card.dart` (QePackCard), `pack_detail_screen.dart`, topic list widget.
**Modify:** router; Home placeholder gains real pack-count awareness? (No — Home is M14; leave placeholder.) **Deps:** M7. **Cx:** M.
**AC:** imported packs appear reactively; per-state counts correct against fixtures; delete cascades verified (test §11.5); typed-confirmation gate works; archived section behavior.
**Risks:** count queries N+1 → single grouped query per list (review).
**Manual QA:** import 2 packs, archive one, delete with wrong/right typed name, reset progress (no progress yet — verify no-op safety). **Regression:** S-REG + import flows. **Output:** content management hub.

### M9 — Question browser, preview, suspend
**Objective:** S-22 with B-01 filters + paging, B-02 preview, suspend/unsuspend + reset-question (D-06/07). **Refs:** §6.5, §13 fields.
**Create:** `presentation/question_browser_screen.dart`, `question_row.dart` (QeQuestionRow), `filter_sheet.dart`, `question_preview_sheet.dart`; repository paging/filter queries.
**Modify:** pack detail (topic tap-through). **Deps:** M8. **Cx:** M.
**AC:** paging at 50 verified with 2k fixture; every filter combination returns correct sets (repository tests); suspend excludes from (future) queue queries — tested at DAO level now; preview shows schedule block (mostly "New" pre-M10).
**Manual QA:** filter/scroll a 2k pack smoothly; suspend → badge appears. **Regression:** S-REG + library. **Output:** full content transparency.

### M10 — QE-SR engine (pure Dart)
**Objective:** Chapter 13 core: SrsConfig, states, grade derivation, transitions, fuzz, overdue, weak detector, mastery predicate — no DB, no UI. **Refs:** §13.1–13.9, §13.15.
**Create:** `features/learning/domain/`: `srs_config.dart`, `srs_engine.dart`, `grade.dart`, `review_snapshot.dart` (immutable state), `grade_deriver.dart`, `weakness.dart`, `fnv_hash.dart`.
**Modify:** —. **Deps:** M0. **Cx:** L.
**AC:** **100% line+branch coverage of this folder (CI gate added now)**; all §13.15 vectors as named tests; property-style sweep test (all states × grades × boundary intervals) asserting invariants (EF∈[1.3,2.8], interval∈[1,max], due monotonicity).
**Risks:** the single highest-correctness-risk milestone → tests written FROM THE TABLES, not from the implementation.
**Manual QA:** none. **Regression:** S-REG. **Output:** the certified scheduler.

### M11 — Queue builder & session runtime (no UI)
**Objective:** §13.10 queue construction, session state machine, persistence/resume, review write-path (engine → review_states/review_log/sessions/daily_stats in one transaction). **Refs:** §13.10, §13.12.3, §14.2.
**Create:** `features/learning/domain/queue_builder.dart`, `session_models.dart`; `data/learning_repository.dart` (buildQueue, applyAnswer transaction, resume queries); `presentation/session_controller.dart` (state machine §10.5, headless-tested).
**Modify:** DAOs (queue/write queries). **Deps:** M4, M10. **Cx:** L.
**AC:** repository tests with in-memory DB + fake clock: queue priority/truncation/interleave/new-limit (§21.2 list); applyAnswer writes all 4 tables atomically (fault-injection test: throw mid-transaction → nothing persisted); resume round-trip; §13.10.7 counting.
**Risks:** transaction correctness → dedicated fault-injection tests now, not later.
**Manual QA:** none. **Regression:** S-REG. **Output:** a session you can run in tests.

### M12 — Session UI
**Objective:** S-30 complete: question card, QeOptionTile interactions (single/multi/truefalse), reveal phase, explanation card, progress header, close flow D-01, footer flag/suspend. **Refs:** §6.6, §8.6, §8.11, §13.4–13.5.
**Create:** `presentation/session_screen.dart`, `question_view.dart`, `option_tile.dart` (QeOptionTile), `explanation_card.dart`, `session_header.dart`; wire `session_controller`.
**Modify:** router (`/session`); Library pack detail "Practice this pack" (temporary entry until Home lands); Home placeholder gains a debug "start session" button (removed M14).
**Deps:** M11, M1. **Cx:** XL — **split mandate:** if any file would exceed §24 caps, split as listed; no further files without plan note.
**AC:** all §13.4 presentation rules observable (shuffle determinism via debug seed display in debug builds only); reveal states match §8.6 QeOptionTile spec; response-time measured commit-to-render (test via fake clock); goldens (§21.4 set); abandon persists graded answers (IT-3 seed).
**Risks:** biggest UI surface → strict adherence to listed file split; motion per §8.11 only.
**Manual QA:** answer all 3 types both themes; multi confirm flow; hesitation vs fast timing visible in log (debug); Esc/back → D-01.
**Regression:** S-REG (now includes the session run per 23.0). **Output:** the core experience.

### M13 — Session summary & XP
**Objective:** S-31, XP engine (§13.11), level formula, xp/level persistence, summary stats; celebration MO-6 (level sheet B-04 arrives with achievements M19 — summary shows level progress bar only for now? **No:** B-04 belongs to XP — build it here).
**Create:** `features/gamification/domain/xp_engine.dart`, `levels.dart`; `data/gamification_repository.dart` (xp_total/level meta); `presentation/session_summary_screen.dart`, `level_up_sheet.dart`.
**Modify:** session controller (finish → summary route, XP award transaction), applyAnswer path (+per-answer XP per §13.11.1 accumulated in session row).
**Deps:** M12. **Cx:** M.
**AC:** §13.11 values exact (unit tests incl. multiplier at streak fixture values, crossing bonus §13.15-10); summary numbers match session row; level-up detection boundary tests; B-04 queues before achievements later (queue scaffold now).
**Manual QA:** finish a session → summary correct; force level-up (debug XP grant) → sheet.
**Regression:** S-REG. **Output:** rewarding session closure.

### M14 — Home / Today dashboard
**Objective:** S-10 complete per §6.4 (real CTA states, due tiles, weak card stub-count, continue-list, achievement teaser placeholder until M19), Daily Session entry (§13.10.1). **Refs:** §6.4.
**Create:** `features/home/presentation/home_screen.dart`, `daily_goal_card.dart` (QeProgressRing), `due_tiles.dart`, `continue_list.dart`.
**Modify:** router initial flows; remove M12 debug entries.
**Deps:** M13. **Cx:** L.
**AC:** all four CTA states reachable (fixtures + fake clock tests at controller level); empty state with sample-pack CTA (installer wired M24 — button hidden until then? **No:** wire sample import now via M6 pipeline reading bundled asset; onboarding M24 reuses it); goal ring animates MO-4.
**Manual QA:** J-1 steps 3–8 (minus onboarding); goal-met state flips live mid-session on return.
**Regression:** S-REG + J-2. **Output:** the daily loop is real. **Note:** from here the app is dogfoodable (0.x pre-release per §22.5).

### M15 — Weak practice & custom practice
**Objective:** Weak engine integration surfacing (badges, Home weak card action), Weak Practice mode, Custom Practice + B-03 setup sheet, §13.13 rules incl. new-limit interplay. **Refs:** §13.8, §13.13, §6.6.
**Create:** `session_setup_sheet.dart`; queue builder modes (weak/custom) — extend `queue_builder.dart`.
**Modify:** Home, pack detail, browser (weak filter already M9), session controller (mode param).
**Deps:** M14. **Cx:** M.
**AC:** §13.8.4 ordering test; §13.13 extra-kind logging and fresh-intake limit tests; cure flow (+5 XP) verified; Home weak card appears/disappears reactively.
**Manual QA:** J-4 condensed. **Regression:** S-REG, J-3 core. **Output:** the reinforcement loop.

### M16 — Streaks, daily goal & freezes
**Objective:** §13.12 complete: transactional goal evaluation, streak scalars, freeze earn/consume, catch-up triggers, Home/summary streak UI, freeze-consumed banner.
**Create:** `features/gamification/domain/streak_engine.dart`; banner widget.
**Modify:** applyAnswer transaction (goal eval), bootstrap + resume hooks (§13.12.5), Home header chip, S-31 streak block, Settings→GENERAL (daily goal control now enabled).
**Deps:** M14. **Cx:** M.
**AC:** §21.2 streak/freeze test matrix green (fake clock time-travel); day-boundary test 23:59→00:01; small-backlog clause test; goal change mid-day behavior.
**Manual QA:** device-clock time-travel: complete goal, advance a day, verify streak; miss a day with a freeze.
**Regression:** S-REG; XP multiplier now live — re-run M13 value checks. **Output:** habit machinery.

### M17 — Stats: rollups & core dashboard
**Objective:** verify/finish daily_stats write-path (§14.2 — largely landed with M11/M16; add time_ms), S-40 tiles + ST-8 activity chart + ST-9 forecast. **Refs:** §14.
**Create:** `features/stats/data/stats_repository.dart` (metric queries ST-1..9), `presentation/stats_screen.dart`, `activity_chart.dart`, `forecast_chart.dart` (fl_chart per §14.5).
**Modify:** router. **Deps:** M16. **Cx:** M.
**AC:** metric fixture tests (§21.2); charts render 14-day fixtures incl. empty/insufficient states; forecast day-0 overdue inclusion test.
**Manual QA:** three days of dogfood data render sensibly; both themes.
**Regression:** S-REG. **Output:** visible progress.

### M18 — Stats: detail screens
**Objective:** S-41 retention, S-42 topics, S-43 time/velocity, S-44 heatmap (P2 — build unless timeline pressure, maintainer call recorded in CHANGELOG). **Refs:** §14.3, §14.5–14.6.
**Create:** section screens + `retention_chart.dart`, `topic_table.dart`, `velocity_charts.dart`, `heatmap_grid.dart`.
**Modify:** stats routing (§9.3 sections). **Deps:** M17. **Cx:** L.
**AC:** ST-3 maturity filter fixture test (the subtle one); ST-10 min-5 threshold; ST-11 first-mastery detection test; S-42 tap-through to filtered browser.
**Manual QA:** J-5. **Regression:** S-REG + S-40. **Output:** deep insight.

### M19 — Achievements
**Objective:** §14.8 engine + catalog, gallery S-51, celebration B-05 + queueing with B-04 (J-9), Home teaser, profile strip placeholder. 
**Create:** `features/gamification/domain/achievement_engine.dart`, `achievement_catalog.dart`; `presentation/achievements_screen.dart`, `achievement_sheet.dart`.
**Modify:** event emit points (session finish, answer path, import success, streak update), Home teaser, S-31 queue.
**Deps:** M16 (+import events from M7). **Cx:** M.
**AC:** every trigger unit-tested (§21.2); once-only unlock; progressive progress rows; seen-flag prevents re-celebration; queue order level→achievements (widget test).
**Manual QA:** J-9 via debug grants + real `first_steps`. **Regression:** S-REG. **Output:** long-arc motivation.

### [x] M22 — Search FTS5
**Objective:** Chapter 17: FTS migration (schema v2 + triggers + backfill), sanitizer, ranked/paged search, S-24 UI with scope + filters + highlights, recent searches. **Refs:** Ch. 17, §11.4.10.
**Create:** migration v2; `features/search/data/search_repository.dart`, `presentation/search_screen.dart`, highlight text builder.
**Modify:** DAOs (FTS queries), Library app bar (search action), browser (reuse B-01 filter sheet).
**Deps:** M9. **Cx:** M.
**AC:** schema test v1→v2; sanitizer unit tests (operator stripping, prefix `*`); trigger sync tests (insert/update/delete/import); relevance smoke fixture ("WPS" ranks stem-hit above tag-hit); PERF-5 measured on 50k generated corpus (record number).
**Risks:** FTS availability on all platforms → covered by sqlite3_flutter_libs bundling; `SearchException.fts_unavailable` path tested via fake.
**Manual QA:** J-8 search portion; empty/idle states.
**Regression:** S-REG + import (triggers fire during import — re-run 10k import timing). **Rollback:** S-RB + forward-fix migration rule (§11.7).
**Output:** instant content lookup.

### M20 — Notification engine
**Objective:** Chapter 15 complete: service, channels, N-1/2/3 scheduling+copy, permission flows (D-11), deep links (§9.6 full wiring incl. cold start), reschedule triggers, Settings→NOTIFICATIONS enabled.
**Create:** `features/notifications/data/notification_service.dart`, `domain/notification_planner.dart` (pure copy/eligibility logic — unit-testable); platform setup (Android channels/manifest, Windows registration).
**Modify:** bootstrap (reschedule), session end hook, settings screen, router (deep-link handling).
**Deps:** M16 (streak state), M2. **Cx:** L.
**AC:** planner unit tests (eligibility/copy/suppression per §15.2, §15.7); manual scheduling verified both platforms; deny-permission path leaves app healthy; tz-change reschedule test (fake tz provider).
**Risks:** platform quirks → confine ALL plugin contact to the service; planner stays pure.
**Manual QA:** J-3 steps 1–3 with times set near-now; revoke permission in OS → settings reflect.
**Regression:** S-REG; J-1 onboarding opt-in path re-check at M24. **Output:** the habit trigger.

### M21 — Profile & About
**Objective:** S-50 complete (§6.9: header, name edit D-08, level ring, streak block, lifetime counters, achievements strip, links) + S-70 About per §8.13 + themed LicensePage. **Refs:** §6.9, §6.11, §8.13.
**Create:** `features/profile/presentation/profile_screen.dart`, profile widgets; `features/about/presentation/about_screen.dart`.
**Modify:** router; settings screen (About link). **Deps:** M19. **Cx:** M.
**AC:** version/build from package_info_plus; counters match stats fixtures; name persists (1–30 char validation); Telegram/GitHub links open external browser; About layout matches §8.13 order exactly (golden).
**Risks:** none notable.
**Manual QA:** J-6 start; About visual side-by-side with qc_tools InfoPage.
**Regression:** S-REG. **Output:** identity surfaces complete.

### M22 — Search (FTS5)
**Objective:** Chapter 17: FTS migration (schema v2 + triggers + backfill), sanitizer, ranked/paged search, S-24 UI with scope + filters + highlights, recent searches. **Refs:** Ch. 17, §11.4.10.
**Create:** migration v2; `features/search/data/search_repository.dart`, `presentation/search_screen.dart`, highlight text builder.
**Modify:** DAOs (FTS queries), Library app bar (search action), browser (reuse B-01 filter sheet).
**Deps:** M9. **Cx:** M.
**AC:** schema test v1→v2; sanitizer unit tests (operator stripping, prefix `*`); trigger sync tests (insert/update/delete/import); relevance smoke fixture ("WPS" ranks stem-hit above tag-hit); PERF-5 measured on 50k generated corpus (record number).
**Risks:** FTS availability on all platforms → covered by sqlite3_flutter_libs bundling; `SearchException.fts_unavailable` path tested via fake.
**Manual QA:** J-8 search portion; empty/idle states.
**Regression:** S-REG + import (triggers fire during import — re-run 10k import timing). **Rollback:** S-RB + forward-fix migration rule (§11.7).
**Output:** instant content lookup.

### M23 — Backup, restore & pack export
**Objective:** §16.8 complete (.qebackup create/restore with atomicity), pack CSV export (§12.10), Settings→DATA section enabled, storage usage line. **Refs:** §16.8, §12.10, FR-7, D-09.
**Create:** `features/backup/data/backup_service.dart`, `restore_flow.dart`; export writer in import feature (`csv_exporter.dart` — lives beside parser for format symmetry).
**Modify:** settings screen; bootstrap (post-restore restart path).
**Deps:** M20 (reschedule after restore), M7. **Cx:** L.
**AC:** IT-4 round-trip equality; restore-failure auto-revert test (corrupt zip fixture, mid-restore fault injection); newer-schema refusal test; export→re-import produces zero-delta plan (§16.4 unchanged for all rows) — the round-trip invariant test; formula-injection prefix test (§16.7).
**Risks:** file lifecycle on Windows vs Android → all paths via path_provider + save dialogs through FilePickerService.
**Manual QA:** J-7 across two Android emulators; Windows→Android cross-restore.
**Regression:** S-REG + notifications reschedule after restore (verify pending notifications).
**Output:** data safety story complete.

### M24 — Onboarding & first-run
**Objective:** S-01 (3 pages + goal + reminder opt-in per §6.3), redirect gate live, sample-pack one-tap polish, D-11 placement, "Replay onboarding" setting. **Refs:** §6.3, §7.1, §9.4.
**Create:** `features/onboarding/presentation/` pages + controller; interval graphic as a simple custom-painted illustration (no new assets beyond logo — §8.8 no-mascot rule).
**Modify:** router redirect (real flag), settings (replay row), notification opt-in wiring.
**Deps:** M20, M14. **Cx:** M.
**AC:** J-1 full walkthrough green on both platforms; skip path applies defaults; replay does not reset settings; redirect gate widget tests.
**Manual QA:** fresh install J-1 twice (opt-in yes/no); back behavior on page 1 per §6.3.
**Regression:** S-REG + deep links still gate correctly through onboarding (cold-start `qeedu://session/daily` before onboarding → onboarding first).
**Output:** activation flow.

### M25 — Desktop adaptation
**Objective:** §8.12 expanded-layout polish (rail labels, content max-widths, sheets→dialogs wrapper verification, grid columns), §20.4 keyboard map via Shortcuts/Actions, window management (default/min size, title), drag-and-drop CSV onto import step 1, Scrollbars. **Refs:** §8.12, §20.3–20.4, §2.9.
**Create:** `core/utils/shortcuts.dart` (intent/action definitions), window setup in bootstrap (Windows).
**Modify:** shell, session screen (key handling), import picker (drop target), list screens (Scrollbar).
**Deps:** M24 (all surfaces exist). **Cx:** L.
**AC:** every §20.4 shortcut works (widget tests via `sendKeyEvent` for session keys; manual for global); 800×600 minimum usable sweep; sheets render as dialogs ≥ 840 dp (goldens for B-01/B-03).
**Risks:** focus management in session → single FocusScope owned by session screen; verified with keyboard-only J-3.
**Manual QA:** keyboard-only J-3 + J-6 on Windows; resize sweep 800→1920; drag-drop import.
**Regression:** S-REG on Android untouched surfaces (layout switch tests at 599/600/839/840 dp).
**Output:** first-class desktop.

### M26 — Accessibility pass
**Objective:** execute §20.6 audit and fix everything; add the a11y golden set (§21.4 text-scale variants); semantic announcements (§20.2 contract). **Refs:** Ch. 20.
**Create:** a11y test helpers (semantics matchers).
**Modify:** any widget failing audit (expect: option tiles semantics, chart summaries, focus order fixes, contrast token tweaks — token changes logged in plan changelog).
**Deps:** M25. **Cx:** L.
**AC:** §20.6 checklist documented as executed with results in PR description; `meetsGuideline(textContrastGuideline)` + `androidTapTargetGuideline` widget-test sweeps green; announcements verified in TalkBack QA.
**Manual QA:** TalkBack J-1; Narrator J-3; 200% sweep; reduce-motion sweep.
**Regression:** full golden re-approval (visual diffs reviewed one-by-one); S-REG.
**Output:** inclusive app.

### M27 — Localization scaffolding
**Objective:** gen_l10n pipeline, extract ALL user-facing strings to `app_en.arb` (incl. §18.5 error catalog + §15 notification copy vetted against §15.8), intl date/number formatting, EdgeInsetsDirectional sweep (L10N-5). **Refs:** §2.8.
**Create:** `l10n.yaml`, `lib/l10n/app_en.arb`; localization providers.
**Modify:** every screen/widget with literals (mechanical, large-touch, zero-behavior-change milestone — the ONLY milestone allowed to touch many files, and it may change nothing but string sourcing and directional insets).
**Deps:** M26. **Cx:** L.
**AC:** zero hardcoded user-visible strings (audit via grep for `Text('` etc. recorded in PR); pseudo-locale smoke (long-string en test locale) shows no overflow on S-10/S-30/S-60; all tests still green (test copy updated via l10n lookups where asserted).
**Risks:** the classic "l10n pass breaks goldens" → goldens re-generated once, diff-reviewed.
**Manual QA:** spot-check screens; date formats with device locale ru_RU vs en_US.
**Regression:** FULL suite + J-1 + J-3.
**Output:** translation-ready app.

### M28 — Performance hardening & 50k QA
**Objective:** execute §19.7 checklist against §2.3 budgets on target hardware; fix violations; commit `docs/performance.md` with measured numbers + procedures; ship the 50k-question generator as a dev tool (`tool/generate_corpus.dart`). **Refs:** Ch. 19.
**Create:** `tool/generate_corpus.dart`; `docs/performance.md`.
**Modify:** only what measurements demand (each fix cites its budget violation in the commit message).
**Deps:** M27 (string pipeline settled). **Cx:** M.
**AC:** all PERF-1..8 pass with recorded evidence; no fix regresses tests/goldens.
**Risks:** desktop-only optimizations hurting mobile → measure both before/after every fix.
**Manual QA:** hands-on feel test at 50k on a real mid-range Android device.
**Regression:** FULL suite; IT-1..5.
**Output:** certified budgets.

### M29 — Release engineering
**Objective:** launcher icons + native splash (flutter_launcher_icons/flutter_native_splash from the QE logo), Android signing config + AAB, MSIX packaging, deep-link OS registration (§9.6), manifest audit (no INTERNET permission — OFF-3; notification/exact-alarm settings per §15.4), version 1.0.0, CI release workflow (§22.5), store-listing text drafted in `docs/release/`. **Refs:** §22.5, §2.9, §15.6.
**Create:** icon/splash config, `docs/release/listing.md`, release workflow.
**Modify:** manifests/plists, pubspec version.
**Deps:** M28. **Cx:** M.
**AC:** signed AAB installs & runs from scratch (J-1); MSIX installs on clean Windows VM; deep links function from OS level; splash matches §6.2; licenses page lists all deps.
**Risks:** signing secrets handling → GitHub encrypted secrets, documented in CONTRIBUTING (maintainer-only lane).
**Manual QA:** clean-device installs, both artifacts; icon/splash visual check dark+light.
**Regression:** FULL suite + release-build smoke of J-1..J-3 (release mode behaves same as debug minus gallery/debug seeds).
**Output:** shippable 1.0.0 artifacts.

### M30 — OSS docs & community launch
**Objective:** Chapter 22 deliverables: full README (screenshots from M29 builds), CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, issue/PR templates, `docs/pack_format.md` (mirror §12), `docs/algorithm.md` (mirror §13), `docs/pack_template.csv` (§12.11), architecture pointer doc; final CHANGELOG for 1.0.0; tag & publish release. **Refs:** §22.3–22.4, §12.11.
**Create:** all listed docs/templates. **Modify:** README stub. **Deps:** M29. **Cx:** M.
**AC:** a fresh contributor (or the maintainer role-playing one) completes README quickstart to green tests in < 15 min; pack author authors a 5-question pack from `pack_format.md` alone and imports it successfully (the ultimate spec test); template CSV passes validation with zero findings.
**Risks:** doc drift from plan → both mirror docs carry "generated from qeEdu_initial_plan.md v1.0.0 §12/§13 — edit the plan first" headers.
**Manual QA:** link check; markdown rendering on GitHub.
**Regression:** none (docs) + final full-suite run before tagging.
**Output:** public, contributable, released project. 🎉 v1.0.0.

## 23.1 Milestone dependency graph (summary)

```
M0 → M1 → M2 → M3
M0 → M4 ──────────┐
M0 → M5 → M6 → M7 → M8 → M9 ─────────────→ M22
M0 → M10 → M11 → M12 → M13 → M14 → M15
                        M14 → M16 → M17 → M18
                        M16 → M19 → M21
                        M16 → M20 → M23 → (M24)
M14+M20 → M24 → M25 → M26 → M27 → M28 → M29 → M30
```
(Executed strictly in numeric order; the graph documents *logical* dependencies so a failed milestone's blast radius is known.)

---

# 24. AI Guardrails (Critical — binding rules for the implementation agent)

These rules override any instinct, pattern, or "best practice" the implementation agent believes in. Violating a guardrail is a defect even if the code works.

## 24.1 Scope discipline

1. **Never invent requirements.** If it isn't in this document, it doesn't exist. No bonus features, no "while I'm here" improvements, no extra settings, no extra screens, no extra columns, no extra notifications, no extra achievements.
2. **Never add features not listed here** — including "harmless" ones (tooltips systems, easter eggs, debug panels beyond the M1 gallery and explicitly listed debug aids).
3. **Never exceed the milestone.** Implement only the current milestone's file list and objective. Discovering that a later milestone "could easily be done now" is not permission.
4. **Never skip, merge, or reorder milestones.**
5. **The §5.8 rejected-features list and §1.7 non-goals are hard prohibitions**, including scaffolding or "preparing" for them.

## 24.2 Decision discipline

6. **Never make architecture decisions.** Missing decision = STOP, ask the maintainer, wait. Document the answer as a plan amendment before coding.
7. **Never substitute technologies** (state management, DB, router, chart lib, test libs), even if a newer/"better" option exists. Substitution requires a plan amendment.
8. **Never add dependencies** beyond §10.4. If a listed package is broken/incompatible at implementation time: STOP and escalate — do not pick a replacement unilaterally.
9. **Never alter normative constants** (Chapter 8 tokens, Chapter 13 tables, §12.6 codes, §14.8 triggers, §15.2 catalog). A constant that "feels wrong" gets escalated, not edited.
10. **Every architectural change updates this document FIRST** (with changelog entry + version bump), then code. Code and plan must never disagree; when they do, the plan wins and the code is the bug.

## 24.3 Abstraction discipline (YAGNI enforcement)

11. **Never create abstractions until duplication exists** — the third concrete occurrence extracts; the second waits (§10.12).
12. **Never create generic managers, helpers, or frameworks "just in case".** Banned by name: `BaseScreen`, `BaseRepository`, `BaseController`, `UseCase<I,O>`, `Result<T,E>` frameworks, event buses, generic caches, plugin registries, "utils.dart" grab-bags.
13. **No interfaces with a single implementation**, except `Clock` and seams explicitly named in this plan (§17.5 SearchRepository).
14. **Prefer composition over inheritance.** Widget subclassing for reuse is prohibited; compose kit widgets. Domain inheritance only for the QeException hierarchy (§18.2).
15. **Avoid premature optimization.** Optimize only against a measured violation of a §2.3 budget (M28), citing the measurement.

## 24.4 Size & complexity caps (hard limits)

16. **File ≤ 400 lines** (target 250; hard fail 500 → split per plan structure or escalate).
17. **Function/method ≤ 40 lines**; **widget `build` ≤ 100 lines** (extract private widgets/methods).
18. **Cyclomatic complexity ≤ 10 per function** (the SRS engine's rule tables may reach 15 where a literal table transcription demands it — annotate with the plan section).
19. **One responsibility per class.** One public class per file (private helpers allowed). **Constructor params ≤ 8** (else the model is wrong — escalate).
20. **Nesting ≤ 4 levels** in widget trees before extraction.

## 24.5 Quality discipline

21. **Every milestone must compile on Android + Windows** before it is "done".
22. **Run `dart format` and `flutter analyze --fatal-infos` before continuing; fix ALL findings immediately** — never suppress with `// ignore:` (allowed only with a comment citing a plan section or an escalation record).
23. **Never leave TODO/FIXME/HACK** in committed code. Unfinished = milestone not done. (Approved deferrals live in this plan, not in code comments.)
24. **Tests are part of the milestone**, written from the plan's tables/vectors (not from the implementation's behavior). A test that merely mirrors the code under test is a defect.
25. **Never delete or weaken a failing test to make it pass.** Failing test = investigate; if the test contradicts the plan, fix the test citing the section; if the code contradicts the plan, fix the code.
26. **Reuse existing components** (§8.6 kit, existing providers/DAOs) before writing anything new; duplicating a kit capability is a defect.
27. **Follow naming conventions (§10.10) exactly** — reviewers script-check provider/class/file names.
28. **No commented-out code, no dead code, no unused imports** in commits.
29. **Determinism is law (NFR-1):** no `DateTime.now()` outside Clock, no unseeded `Random` anywhere (the only permitted randomness source is the seeded shuffle/fuzz of §13.4.4/§13.6.3 — which is not `Random` at all but hashing).
30. **Report honestly.** Milestone reports must state what was built, what was tested, what failed, and any deviation — a deviation silently shipped is the worst defect class in this project.

## 24.6 Escalation protocol

When blocked (ambiguity, contradiction, impossible instruction, broken dependency): (1) stop coding; (2) write a short report — plan sections involved, the conflict, 2–3 options **with a recommendation**; (3) wait for the maintainer's decision; (4) record the decision as a plan amendment; (5) resume. Time pressure never justifies guessing.

---

# Appendix A — Plan changelog

| Version | Date | Change |
|---|---|---|
| 1.0.0 | 2026-07-17 | Initial approved baseline. |
| 1.1.0 | 2026-07-18 | Intermediate audit (docs/audit_fable.md): M15 reopened (weak system dead code), M13/M16 annotated partial; Phase 5a audit-correction tasks A1–A7 inserted as mandatory gate before M22; Phase 9 "Future Implementations" (F9-1…F9-14) added to tracker. No normative-spec changes — Chapters 1–24 unchanged. |
| 1.2.0 | 2026-07-19 | Phase 8.5 "Modification of Library" added (M31–M38): two-level book→chapter browse, chapter intros + chapter statistics, pack rename, pack-name filter, and in-app copy-paste AI pack-generation prompt. New **Appendix D** is the normative design incl. **QE-CSV/2** (additive superset of QE-CSV/1) and the canonical AI prompt. Schema v3→v4 additive (packs.overview + topics intro columns). Chapter = existing `topics` row (no new hierarchy). |
| 1.3.0 | 2026-07-24 | **v2 "Deep Titanium" Expressive redesign** imported from the "QeEdu Design System" Claude Design project and adopted as the app's visual identity, fully superseding the qc_tools-derived language. Chapter 8 rewritten: hand-authored `ColorScheme` (Electric Cyan primary, Emerald/Flame-Amber accents; light theme derived, not sourced), Inter + JetBrains Mono fonts (bundled locally, SIL OFL, zero network per OFF-1), new radius scale (`lg`=20/`xl`=28/`round`=pill, replacing 5px/10px), flat left-aligned app bar (colored bar removed), new `QeHeroCard`/`QeStreakBadge`/`QeMetricTile` components. **Three explicit maintainer decisions:** (1) full re-skin adopted, not cherry-picked; (2) MCQ + auto-grade **kept** — the design brief's flip-card + 5-grade self-rating (RatingButton/StudyScreenV2) was **rejected** as it reverses the §13.4/13.5.6 no-manual-grading decision; (3) Chapter Detail (S-26, Appendix D) stays a full screen, not an inline accordion. G4 "ecosystem coherence with qc_tools" (§1.2) is retired. All hardcoded `Colors.*` literals across the app swept and replaced with theme/`QeColors` tokens (Chapter 24 compliance). No engine, schema, or navigation changes — presentation layer only. |

# Appendix B — Traceability quick index

- Requirements → features: §2 IDs ↔ §5 F-xx ↔ §23 M-xx.
- Screens: §6 S/D/B-xx ↔ routes §9.3 ↔ milestones M2–M25.
- Algorithm constants: §13.1 (single source; Settings §6.10 exposes the ⚙ subset only).
- Error codes: CSV §12.6 · exceptions §18.2 · user copy §18.5.
- Journeys J-1..J-9 (§7) ↔ integration tests §21.5 ↔ milestone QA checklists.

# Appendix C — Open questions

**None.** By design, this document leaves no open decisions. Anything discovered later follows §24.6 and Appendix A.

---

# Appendix D — Phase 8.5: Library Modification & QE-CSV/2 (normative design)

Added 2026-07-19 (plan v1.2.0). This appendix is the single source of truth for milestones **M31–M38**. It reuses the existing `packs → topics → questions` model — **"chapter" is the existing `topics` row**, not a new entity. Decisions here are final; the implementation agent executes them.

## D.1 Problem & goal

Today the library is a flat pack list; opening a pack shows a topic list with no per-chapter context or stats, and packs cannot be renamed or filtered by name. Users studying from a book want: a **book overview**, then **chapter-by-chapter** practice where each chapter explains itself (summary, key points, why it matters, how many questions) and shows its own progress. Content should be producible from any PDF/textbook via a copy-paste AI prompt.

## D.2 The browse model (decided)

Two levels, both backed by existing tables:

```
Library (S-20)  ── filter by pack name ──►  Pack detail / "Book" (S-21)
                                              │  book overview header (title, cert, author, overview)
                                              └─ chapter sections (each = one topics row)
                                                   └► Chapter detail (S-26, NEW)
                                                        │ intro card: summary · key points · why essential · total questions
                                                        │ chapter statistics (accuracy, mastered, weak, due) scoped to topicId
                                                        └► Practice this chapter → topic-scoped session
```

No third level. "Chapter" == `topics`. Subtopic (existing question field) is unchanged and not surfaced as a browse level.

## D.3 Decisions & rejected alternatives

| # | Decision | Why / rejected |
|---|---|---|
| D-a | Chapter = existing `topics` row | Reuse; **rejected** new `chapters` table (duplicate hierarchy, migration cost, YAGNI §24.11). |
| D-b | Closeness ranking (right/80/50/25) is **AI-prompt guidance only** | App keeps all-or-nothing grading (§13.5); **rejected** storing/scoring closeness — would break deterministic SRS (NFR-1). |
| D-c | Pack format = **QE-CSV/2**, additive extension of QE-CSV/1 | Spreadsheet-friendly, reuses parser; **rejected** JSON/Markdown pack formats (new parser, not editable). |
| D-d | **App shuffles** answer order; AI writes correct answer as option A | Removes AI position-bias, already implemented (§13.4.4); **rejected** AI-side randomization (unreliable + app re-shuffles anyway). |
| D-e | Chapter intro shown once, then collapsible (`topics.intro_seen`) | Avoids nagging; **rejected** always-expanded (clutter) and never-shown (loses pedagogy §4). |
| D-f | Filter = client-side substring match on `packs.title` | Matches user's "filter by package name"; **rejected** cert/tag facets for v1 (Phase 9 if needed). |
| D-g | Rename edits `packs.title` only; `pack_uid` immutable | `pack_uid` is the progress-preservation key (§16.5); renaming must never orphan progress. |

## D.4 Schema migration (M31) — DB v3 → v4 (additive)

- `packs.overview` TEXT NOT NULL DEFAULT '' — book-level overview (longer than `description`; `description` kept for a one-line blurb).
- `topics.summary` TEXT NOT NULL DEFAULT ''
- `topics.key_points` TEXT NOT NULL DEFAULT '' — newline- or `;`-separated bullets
- `topics.why_essential` TEXT NOT NULL DEFAULT ''
- `topics.intro_seen` INTEGER(bool) NOT NULL DEFAULT 0
All additive (safe `ALTER TABLE ADD COLUMN`). Bump `schemaVersion` to 4; add migration step; update the migration smoke test (`test/core/db/schema_test.dart`). No existing data touched.

## D.5 QE-CSV/2 specification (M32)

Superset of QE-CSV/1 (§12). A parser selects by the `schema` metadata value: `qe-csv/1` → existing path; `qe-csv/2` → path below. **Every valid QE-CSV/1 file remains a valid import** (regression-tested).

**New metadata key:** `# overview: <book overview text>` → `packs.overview`.

**New optional columns** (ignored by the v1 parser as W-003; read by v2):
`chapter_summary`, `chapter_key_points`, `chapter_why`.
These describe the **chapter named in the `topic` column**. They need be filled only on the **first data row of each chapter** (first row where that `topic` value appears in file order); the v2 parser reads chapter intro from that first occurrence and ignores the columns on later rows of the same chapter. If they conflict across rows of one chapter → warning **W-210** (first wins). Chapter with no intro cells → intro fields default '' (chapter still valid).

**Header (v2 canonical order):**
```
id,type,question,option_a,option_b,option_c,option_d,correct,explanation,topic,chapter_summary,chapter_key_points,chapter_why,difficulty,tags,reference
```

**Answer convention:** authors write the **correct answer as `option_a` and `correct = A`**. The app shuffles display order deterministically (§13.4.4); source order is irrelevant to fairness. (Distractor-closeness guidance lives in the D.9 prompt, not in the file.)

**Validation additions:** reuse all §12.6 codes; add **W-210** (conflicting chapter intro), **W-211** (`overview` present on a qe-csv/1 file → ignored). No new errors.

## D.6 Library filter + rename (M33)

- **Filter:** a search field in the S-20 app bar (or inline TextField) doing case-insensitive substring match on `packs.title`; empty = all. Client-side over the already-loaded list (packs ≤ 200, §11.8); no query change.
- **Rename:** overflow-menu item **Rename** on each pack card → dialog **D-12** (title text field, 1–120 chars, prefilled) → writes `packs.title` + `updatedAt`. `pack_uid` untouched (D-g). Reuses `QeConfirmDialog`/text-field dialog pattern (§6.12).

## D.7 Pack detail redesign (M34) & Chapter detail (M35)

**S-21 Pack detail (redesign):** header card = title + certification chip + author + `overview` (expandable if long); below, a **chapter section list** — one row per `topics` row: chapter name, question count, mastery %, weak badge, due badge → tap → **S-26**. Existing pack actions (archive/delete/reset/export/rename) stay in the overflow menu.

**S-26 Chapter detail (NEW):**
- Route `/library/pack/:packId/chapter/:topicId`.
- **Intro card** (collapsible; expanded until `intro_seen`, then collapsed with a chevron): `summary`; `key_points` rendered as a bullet list; `why_essential`; and "Total questions: N". First view sets `intro_seen=1`.
- **Statistics block** (scoped to `topicId`): accuracy %, mastered count, weak count, due count, total answered — reuse stats queries filtered by topic (D.8). Empty-data state per §6.13.
- **CTA:** "Practice this chapter" → session `mode=custom, topicId=<id>` (existing pipeline). Secondary: "Practice weak in this chapter" if chapter weak > 0.

## D.8 Chapter-scoped practice & stats (M36)

- **Practice:** already supported — `SessionQueueBuilder.buildCustomQueue(limit, now, topicId:)` filters by topic. Wire the CTA; no engine change.
- **Stats:** add topic-scoped variants of the existing count queries in `LearningDao`/`StatsRepository` (accuracy from `review_log` joined to `questions.topic_id`; mastered/weak/due from `review_states` joined to `questions`). No new tables; reuse §14 formulas with an added `topic_id = ?` predicate.

## D.9 Canonical AI pack-generation prompt (M37)

Rendered verbatim on **S-27** ("Generate a pack with AI") with a **Copy** button. Users paste it (plus their source text/PDF) into any AI model, then import the returned CSV. Instruction text on screen: *"1) Copy this prompt. 2) Paste it into your AI model together with your book or chapter text. 3) Save the AI's reply as a `.csv` file. 4) Import it from the Library."* The prompt is also mirrored to `docs/ai_pack_prompt.md` at M37.

> **PROMPT (canonical text):**
>
> You are an exam-prep question author. From the source material I provide, produce a study pack in **QE-CSV/2** format for spaced-repetition practice, as if preparing a candidate for a rigorous international certification exam.
>
> **Output rules — output ONLY the CSV, nothing else:**
> - First, these metadata lines (fill values from the material):
>   `# schema: qe-csv/2`
>   `# pack_id: <short-lowercase-hyphenated-id>`
>   `# title: <book or subject title>`
>   `# version: 1`
>   `# language: en`
>   `# certification: <exam name, or the subject>`
>   `# author: <source author or "AI-generated">`
>   `# overview: <3–5 sentence overview of the whole book/subject: what it covers and why it matters>`
> - Then exactly this header row:
>   `id,type,question,option_a,option_b,option_c,option_d,correct,explanation,topic,chapter_summary,chapter_key_points,chapter_why,difficulty,tags,reference`
> - Process the material **chapter by chapter, in order**. Use the chapter title as the `topic` value for all of that chapter's rows.
> - On the **first row of each chapter**, fill:
>   - `chapter_summary`: 3–5 sentences summarising the chapter.
>   - `chapter_key_points`: the essential points to memorise, separated by semicolons.
>   - `chapter_why`: 1–2 sentences on why this chapter is essential for the exam.
>   - Leave these three columns empty on the chapter's remaining rows.
> - For each chapter, create a list of the **essential exam questions** (aim for 8–20 depending on chapter depth; prioritise what an examiner would test).
> - **Question format:** each question is single-answer multiple choice with four options.
>   - `option_a` = the **correct** answer.
>   - `option_b` = a distractor that is ~80% close to correct but still wrong.
>   - `option_c` = a distractor ~50% close but wrong.
>   - `option_d` = a distractor ~25% close but wrong.
>   - `correct` = `A` (always — the app will randomise the display order of options for the learner).
>   - `type` = `single`.
> - `explanation`: for every question, a clear teaching explanation of why the correct answer is right (and, briefly, why the close distractor is wrong) — written to help a learner who answered incorrectly.
> - `difficulty`: integer 1 (easy) to 5 (hard).
> - `tags`: 1–3 lowercase topic tags separated by semicolons.
> - `reference`: the clause/section/page of the source if identifiable, else leave empty.
> - `id`: unique per row, e.g. `c01q001`, `c01q002`, … (chapter number + question number).
> - **CSV hygiene:** if any field contains a comma, double-quote the whole field. Do not add commentary, headings, or markdown fences — output raw CSV only.

(The "80/50/25% close" wording is guidance to the AI for distractor quality; the app does not store or score closeness — D-b.)

## D.10 New IA identifiers

- Screens: **S-26** Chapter detail, **S-27** Generate-with-AI. Dialog **D-12** Rename pack.
- Routes: `/library/pack/:packId/chapter/:topicId` (S-26); `/library/generate` or a Library app-bar action (S-27).
- Warnings: **W-210**, **W-211** (D.5).

## D.11 Non-goals for Phase 8.5

No in-app pack editing (still Phase 9 F9-3); no closeness scoring (D-b); no cert/tag filter facets (D-f); no automated PDF parsing inside the app (the AI does it externally — the app only supplies the prompt and imports the CSV); no media. These stay out unless a later plan amendment adds them.

## D.12 Milestone → design map

| Milestone | Sections |
|---|---|
| M31 schema v4 | D.4 |
| M32 QE-CSV/2 | D.5 |
| M33 filter + rename | D.6 |
| M34 pack detail | D.7 |
| M35 chapter detail | D.7, D.8 |
| M36 chapter practice + stats | D.8 |
| M37 AI prompt screen | D.9 |
| M38 wrong-answer explanation | §6.6 (polish) |

---

*End of qeEdu Initial Implementation Plan. This document is the single source of truth. Edit it before you edit the code.*
















