# Performance notes

Budgets and measurements for a library of about 50,000 questions
(`tool/generate_corpus.dart` makes such a pack).

## After the optimization (2026-12-25)

Measured in the Flutter test VM on a server, not on a phone: compare the
columns with each other, not with the budgets below. The phone measurement
has not been repeated yet.

| What | Before | After |
| :--- | :--- | :--- |
| Database after importing 49,000 questions | 67.3 MB | 28.9 MB |
| Checking a file with 39,200 warnings | 5.75 s | 1.2 s |
| Importing 49,000 questions | about 8 s | about 8 s |
| Images in the app | 35.7 MB | 0.56 MB |

The question browser reads one page at a time instead of the whole pack, and the
dashboards reload once per change and not while a session covers them.

## Android measurement (2026-10-14)

Measured on a Samsung Galaxy Z Fold5 (Android 16), profile mode, with
`patrol_test/perf_test.dart`: 50,000 seeded questions, 2,000 due, 15
answers in a daily session. How to run it is in the test's header comment.

| Budget | Result | Status |
| :--- | :--- | :---: |
| Search < 200 ms | 9–49 ms (median of 5, four queries) | ✅ |
| Start to interactive Home ≤ 1.5 s | 232 ms | ✅ |
| Frames ≤ 16 ms | 0–3 of ~750 frames over 16 ms; worst 20.9 ms; median 4.5 ms | ✅ (near) |
| Peak RSS ≤ 400 MB | 398 MB and 422 MB in two runs; 333–385 MB after the session | ⚠️ at the limit |
| DB ≤ ~1 KB/question | 21.1 MB, ~0.42 KB/question (seeded, not imported) | ✅ |

The peak includes the test process itself (Patrol instrumentation and the
heap left from seeding 50,000 rows, 322 MB right after seeding), so the
app alone in normal use is lower; it has not been measured separately.
A flagship phone hides slowness that lower-end phones show; repeat on a
mid-range phone before treating these as typical.
