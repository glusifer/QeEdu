# Pausing packs and sharing new cards: design

Date: 2026-12-29. Based on master `d81d5b9`. Status: waiting for review.
No code has been written for it.

## Why

Learners can't choose what the daily session studies. New cards come only from
the pack that was imported first until it runs out. At the default of 10 new
cards a day, a 1,000-card pack holds back every later pack for 100 days.

It works when:

- a learner can stop a pack and start it again without losing any progress;
- a paused pack puts nothing into daily study;
- two active packs both move forward every day, with no setting to touch.

## Decisions

Rufat chose these on 2026-12-29:

1. The feature serves everyone, whatever they study.
2. A paused pack stops giving both new cards and due reviews. The known price:
   its reviews pile up while it is paused.
3. Review dates don't move during a pause.
4. Active packs take turns giving new cards.
5. The rule for the daily goal stays as it is.

## What the learner sees

**Home** gets one line under the daily goal card: "Packs you study: 2 of 3".
Tapping it opens a sheet that lists every pack with a switch. A switch works at
once; there is no Save button. The line appears when there are two or more
packs, or when any pack is paused, so a single paused pack can always be turned
back on.

**Library** shows a "Paused" label on the card of a paused pack. The label is
text, not only a colour. The sheet on Home is the only place with switches.

**All packs paused:** a notice on Home says "All packs are paused" and has a
"Choose packs" button that opens the sheet. It takes the place of the main
button of the daily goal card, which would open an empty session. If a session
is already in progress, its "Continue" stays.

New packs start active. All new texts come in English, Russian, Spanish, German
and Arabic. The sheet must work at 200 % text, held sideways, and from right to
left.

## What a pause changes

| Place | Paused packs |
|---|---|
| Daily session: due, weak and new cards | left out |
| "Practice more" on Home, and extra practice when nothing is due | left out |
| Home: due, new and weak counts, weak practice | left out |
| "Continue learning" on Home | left out |
| Daily reminder, and its counts | left out |
| Review forecast in Stats | left out, so its first day still matches Home |
| Practice started from the pack or one of its chapters | works as today |
| Collections, notes, search, browsing and editing | work as today |
| All other statistics, XP and achievements | count every pack, as today |

The weak count in Stats covers every pack and the one on Home only active
packs, so the two can differ while a pack is paused.

A session that has already started, or that is resumed, keeps its cards. The
switch counts from the next session.

A wrong answer while practising a paused pack by hand still changes that card's
schedule, by the existing rules (algorithm.md, 13.13).

### Coming back

Due dates stay as they were, so after a long pause many cards are overdue. The
existing order applies: the most overdue first, within the normal session size.
Until they are cleared they can fill whole sessions, and new cards from every
pack wait. A correct late answer earns the existing overdue credit (13.6.5).

### Daily goal and streak

The rule in 13.12.1 stays: a day is complete at the daily goal, or after at
least one answer when nothing is due and no new card is left. "Nothing" now
means nothing in the active packs. With a small active pack, a short session
completes the day.

A pause does not protect the streak. A day with no answers still uses a freeze
or ends the streak, also when every pack is paused.

### Reminders

With every pack paused, no daily reminder is scheduled, including the general
ones for the days after. The streak and weekly reminders don't change.
Reminders are already planned again each time the app is left, so the switch
needs no extra trigger.

## How active packs take turns

This replaces the order of new cards in algorithm.md 13.10.1, item 4. The daily
limit of new cards stays one number for all packs together.

1. Words the learner added by hand come first, as today, from active packs only.
2. Then the packs give one card each, in turn, until the limit is reached. A
   pack with no new cards left is skipped.
3. The pack whose last new card was answered longest ago goes first. Packs that
   never gave one go before all others. Ties go to the pack imported first.
4. Inside a pack the author's order stays: chapter, then question.

Rule 3 carries the turn over to the next session and the next day. Without it,
a limit of 3 with five packs would never reach the last two.

With one active pack the result is the same as today.

Example: a limit of 10, packs A and B active. Each gives 5 new cards a day.

## How it is built

**Database.** A new column `packs.is_paused`, false by default, in schema
version 13. The unused `is_archived` column stays alone: the "5 packs"
achievement and the profile page already read it as "not in the library", and a
paused pack is still there.

- The migration only adds the column, so all progress stays.
- A pack update leaves the column alone, so the pack stays paused.
- Backups hold the whole database, so the switch is in them. A backup from
  before this version restores with every pack active.
- Restoring a safety copy brings back the switches as they were at that time.
- An older app version refuses a newer backup, as it does today.

**Units**

| Unit | Job |
|---|---|
| `PacksDao.setPaused(id, paused)` | the only place that writes the switch |
| `LearningDao` | one shared "pack is active" condition for the daily, count and unscoped practice queries. A query for one pack or chapter doesn't use it |
| `takeTurns` (new, plain Dart, no database) | merges the packs' lists of new cards by the rules above |
| `SessionQueueBuilder` | unchanged order: learning, due, weak, new, extra |
| `StatsRepository.getDueForecast` | uses the active condition |
| `NotificationEngine` | skips the daily reminder when no pack is active |
| `StudyPacksSheet` (new) | the list with switches |

Home already reloads when the `packs` table changes, so a switch updates its
counts without extra code.

**Speed.** Finding each pack's last new card reads the answer history once, when
a daily session is built. The performance tests must show no clear slowdown with
50,000 questions. If they do, the plan adds an index.

**Errors.** If a switch can't be saved, it goes back to its old position and a
message says so.

## Documents that change with the code

- `docs/algorithm.md`: 13.7.3 (a pause is the learner's own choice, not an
  automatic one), 13.10.1 item 4, 13.12.1, 13.13.4
- `CHANGELOG.md` and `README.md`

## Tests

Each is written first and must fail before the code exists.

- **Turns:** one, two and five packs; a limit smaller than the number of packs
  over several days; a pack that runs out; own words first; ties.
- **Queue:** a paused pack gives no learning, due, weak, new or extra cards;
  practice of that pack or chapter still works.
- **Counts:** Home, the reminder and the forecast agree with the session.
- **Goal:** the day completes when only paused packs have cards left.
- **Migration:** from every stored schema version to 13, with progress intact.
- **Pack update, backup and restore:** the switch survives. An old backup
  restores with every pack active.
- **Screens:** the Home line, the sheet, the label, the all-paused notice; 200 %
  text, sideways, Arabic. The Home and Library reference pictures are redrawn on
  Windows.
- **Phone:** pause, study, resume, and check the counts. Make a backup first,
  because the database is upgraded.

## Left out on purpose

- Pausing a single chapter or question.
- Different shares of new cards per pack.
- Pausing by exam, or until a date.
- Moving due dates forward after a pause.
- Protecting the streak during a pause.
