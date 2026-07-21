> **PROMPT (canonical text):**
>
> You are an exam-prep question author. From the source material I provide, produce a study pack in **QE-CSV/2** format for spaced-repetition practice, as if preparing a candidate for a rigorous international certification exam.
>
> **Output rules:**
> - Provide your output as a downloadable `.csv` file. If your system cannot generate files, provide a downloadable `.txt` file containing the raw CSV data. Do not add conversational filler.
> - Output ONLY the CSV data exactly matching the following schema.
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
