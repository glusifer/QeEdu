# 12. CSV Learning Pack Specification — **QE-CSV/1**

The open content standard. This section is reproduced verbatim into `docs/pack_format.md` at M30 for pack authors. The parser/validator (M5) implements exactly this — nothing more, nothing less.

## 12.1 Design principles

Authorable in Excel/Google Sheets/LibreOffice by non-programmers (P-TRA); self-describing (metadata travels in the file); versioned (schema line) with a written evolution policy; forgiving on cosmetics (whitespace, casing, column order), strict on semantics (correctness of answers).

## 12.2 File format

- Extension `.csv`; encoding **UTF-8** (BOM tolerated and stripped); RFC 4180 quoting (fields containing `,`, `"`, or newlines are double-quoted; `""` escapes a quote). Both `\r\n` and `\n` accepted.
- Delimiter: comma. (Semicolon-delimited exports are detected — if the header line contains `;` and no `,`, the parser retries with `;` and emits warning W-001. Decision: Excel in many locales exports `;`; refusing would break P-TRA.)
- Maximum size of the CSV 25 MB; maximum 50,000 data rows per file (§16.7).
- A pack with pictures or videos is a `.zip` with one CSV and the media files, see §12.8.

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
| `schema` | ✔ | `qe-csv/1`, `qe-csv/2` or `qe-csv/3` (E-001 if missing, E-002 if unknown). Version 3 is needed only for `explanation_image` and `explanation_video`. |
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
| `image` | ✖ | Pictures shown with the question, animated ones too. A file name or path inside the zip (§12.8); several are separated with `;`. A path that leaves the zip → E-019. |
| `video` | ✖ | Videos shown with the question. Same rules as `image`. |
| `explanation_image`, `explanation_video` | ✖ | **`qe-csv/3` only.** The same, shown with the explanation after the answer. |
| `audio` | ✖ | **Reserved:** non-empty → W-107; stored, not played. |

Whitespace: all cells trimmed; internal newlines preserved in question/options/explanation.

## 12.6 Validation error/warning catalog (normative — parser emits exactly these)

**Errors (block import):** E-001 schema line missing · E-002 unsupported schema · E-003 comment after header · E-004..E-007 metadata invalid (per key) · E-008 header row missing/empty file · E-010 required column missing · E-011 duplicate id · E-012 invalid id chars · E-013 empty question · E-014 non-contiguous options · E-015 fewer than 2 options · E-016 correct references empty/unknown option · E-017 wrong number of correct answers for type · E-018 multi with zero/all correct · E-019 malformed media reference · E-020 row field count ≠ header count (malformed CSV row) · E-021 file exceeds size/row caps · E-022 unreadable file/encoding · E-023 the zip doesn't hold exactly one CSV.
**Warnings (import proceeds):** W-001 semicolon delimiter assumed · W-002 unknown metadata key · W-003 unknown column · W-101 type defaulted to single · W-102 difficulty coerced · W-103 excess tags dropped · W-104 options ignored for truefalse · W-105 missing explanation · W-106 media file not found · W-107 audio isn't played yet · W-108 media file left out: type not supported, too large or damaged · W-109 web address, which the app never downloads.
A question with a W-106, W-108 or W-109 is imported without that file.
Each finding carries: severity, code, row number (1-based physical line), column name, offending value (truncated 80 chars), human message. Report UI: §6.5 step 2. A file with ≥ 1 error imports nothing (FR-1.4); per-row skipping was **rejected** (silent content holes are worse than a fix-and-retry loop for authors).

## Re-importing an installed pack

A file whose `pack_id` is already installed updates that pack in place, whatever its `version`. The import screen first shows how many questions are new, changed and removed, and warns when the file is older.

- Questions are matched by `id`. A changed question keeps its schedule, note and stars, so give a question that tests something different a new `id`.
- A question missing from the new file is hidden, not deleted. It returns with its progress when a later version includes it again.
- Chapters are matched by `topic` name.
- What the learner changed in a question stays, and the parts they didn't change follow the new version. The type, options and right answers count as one part. "Restore original" goes back to the newest imported version.
- Words the learner added by hand stay as they are. Their ids start with `own:`, which no pack id can (E-012).
- A title the learner changed in the app stays; otherwise the file's title is used.
- The update is one transaction: if it is interrupted, the installed pack stays as it was.

## 12.7 Versioning & evolution policy

- `qe-csv/1` is frozen by this document. Future `qe-csv/2` may add columns/metadata; the app maintains one parser per major schema; parsers never guess.
- Backward compatibility promise: qeEdu ≥ 1.0 will always import valid `qe-csv/1` files.
- `qe-csv/3` (this app version) adds `explanation_image` and `explanation_video`. The `image` and `video` columns were always part of the format, so files of every version show them now.
- Adding optional columns within schema 1 is **not** allowed (they'd be W-003-ignored by older apps silently — version bump required instead).

## 12.8 Pictures, animations and videos

Put the CSV and its files in one `.zip` and import that:

```
welding.zip
├── pack.csv
└── media/
    ├── crack.png
    ├── welding.gif
    └── welding.mp4
```

```
# schema: qe-csv/3
…
id,type,question,option_a,option_b,correct,explanation,image,video,explanation_image
q1,single,"Which defect is this?",Crack,Porosity,A,"The line is a crack.",media/crack.png,,
q2,single,"What is wrong here?",Speed,Angle,B,"The angle is too flat.",,welding.mp4,"crack.png;welding.gif"
```

- A cell names a file by its path in the zip, or by its bare name when only one file has that name. Capitals don't matter.
- The zip must hold exactly one CSV (E-023). Other files in it are ignored.
- What a file is, is told by its content, not by its extension:

| | Types | Largest file |
|---|---|---|
| Pictures | PNG, JPEG, WebP, BMP, HEIC (Android 9 and later) | 20 MB, 50 megapixels |
| Animated pictures | GIF, animated WebP, animated PNG | 20 MB |
| Videos | MP4, MOV, 3GP, WebM | 100 MB |

- All media of one pack together: at most 500 MB. H.264 video in an MP4 plays on every phone; other codecs depend on the phone.
- Animated pictures play by themselves and have no sound. A video starts when it is tapped.
- SVG, AVIF and audio aren't supported.
- **Updating without the files:** importing the CSV alone keeps the pictures that are already installed under the same names. A zip replaces those it contains.
- **No network, ever.** A web address in a media cell is reported (W-109) and not downloaded.
- A learner can also add their own pictures and videos to a question in the app. They aren't part of the pack and stay when it is updated.

## 12.9 Localization of content

One pack = one language (metadata `language`). Translated packs are separate files sharing a `pack_id` prefix convention (`cswip31-welding-inspection-ru`) — they are independent packs with independent progress (decision: cross-language progress sharing is pedagogically wrong; recall is language-bound).

## 12.10 Export format

Pack export (FR-1.8) writes canonical QE-CSV/1: metadata block (known keys, current values), header in §12.3 order, rows sorted by topic then question_uid, UTF-8 no BOM, `\n`, comma delimiter, minimal quoting. Progress is never exported here (that's backup's job).

## 12.11 Reference template

`docs/pack_template.csv` (M30) ships the §12.3 example plus 10 documented example rows covering: all three types, multi-correct, tags, references, difficulty range, quoting edge cases (commas/quotes/newlines in text).

---

## 12.12 Pronunciation

A pack needs no sound files: the phone's own voice says the words of a vocabulary card and reads the questions of every other card.

- **Words in the question:** a word or phrase of up to four words, one per line. A transcription between slashes or square brackets, text in round brackets and a translation are left out: `knife /naɪf/` says "knife". With a transcription, or in a word added by hand, a phrase can be longer.
- **Words in the answer:** if the question has another alphabet or a gap (`___`) and no English word, the right answer is said instead, and only after answering.
- **Whole questions:** a card without a word in the question is read aloud with "Listen". A gap is a pause.
- **The language** is the pack's `language`, so set it correctly. Text in another alphabet is read in the usual language for it: a Cyrillic text in an English pack as Russian, an English word in a Russian pack as English. English is British if the phone has such a voice.

The voice doesn't read the transcription. Words with two pronunciations, such as "read" or "live", may be said the other way.
