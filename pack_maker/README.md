# QeEdu pack maker

Turns a PDF into a study pack for QeEdu. An AI agent on your PC writes the
questions, and a script checks each one against the PDF.

## You need

- Codex, Claude Code or Antigravity
- Python 3.10 or later
- About 100 MB of free space in this folder on Windows. Nothing is installed elsewhere.

## Make a pack

1. Open this folder in your agent.
2. Write, for example:

   > Make a QeEdu pack from `D:\Books\welding.pdf`, pages 5 to 20, for the exam
   > "CSWIP 3.1", with at most 30 questions. Follow
   > `.agents/skills/qeedu-pack/SKILL.md`.

3. After 30 questions the agent stops and gives you a review page. Open it in
   your browser, tick what is wrong, press "Copy for the AI" and paste the text
   into the chat.
4. Later you review only the questions with a flag, and about one in ten of the
   others.
5. Copy the zip to your phone and import it in QeEdu under Library.

To go on another day, write "go on with the QeEdu pack". You can switch to
another agent at any time, because everything is in `packs/`.

## What is checked

A question gets into the pack only if its quote stands on the page word for
word, the numbers, units and signs of the right answer are in that quote, and
no wrong answer says the same as the right one, also in another unit. Two PDF
readers compare what they read; where they differ, the question is flagged.

**The script can't tell** whether a right number belongs to the case that the
question asks about, or whether a wrong answer is true elsewhere. That is what
the review is for.

## Privacy

The PDF, the questions and the packs stay in `packs/`, which git ignores. But
your agent sends the text it reads to its own company. Check that you may do
this with your document. Don't publish packs made from books or standards you
have no right to share.

## For developers

`.venv/bin/python -m unittest discover tests` (on Windows
`.venv\Scripts\python`). The environment is made on the first run of
`pack.py new`. `tests/sample.pdf` has made-up text.
