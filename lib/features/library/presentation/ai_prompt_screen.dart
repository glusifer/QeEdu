import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

const String _canonicalPrompt =
    r'''You are an exam-prep question author. I will provide you with source material (e.g. a PDF). Your task is to produce a study pack in **QE-CSV/2** format for spaced-repetition practice, as if preparing a candidate for a rigorous international certification exam.

**Interactive Workflow:**
Before generating any CSV output, stop and ask me how I would like to proceed by presenting these two questions:

**Question 1: Output Method**
"1. Provide copy/paste here data."
"2. Provide file for importing to the application."

**Question 2: Level of Learning (Question Depth)**
"A. Lite (5-10 questions per chapter)"
"B. Medium (10-20 questions per chapter)"
"C. Hard (20-30 questions per chapter)"
*(Note: If a chapter is short, provide as many questions as possible depending on the selected mode).*

Wait for my response before proceeding with the generation.

**If I select Option 1 (Copy/Paste):**
- Output the CSV data wrapped in a code block for easy copying.
- If the entire output exceeds your token generation limits, you must split it across multiple responses.
- **CRITICAL SPLIT RULE:** Do NOT output a chapter partially. Complete an entire chapter in one output, and start the next chapter in your next output. Provide a brief explanation when splitting (e.g., "Part 1 complete. Say 'continue' for Chapter 2").
- In your final output, give brief guidance on how to copy this data and paste it directly into the app's Import Wizard using the "Paste CSV Text" option.
- If more than 1 output was required, provide guidance on how to merge the data sequentially.

**If I select Option 2 (File Generation):**
- Provide your output as a single downloadable `.txt` file containing the raw CSV data (e.g. `study_pack.txt`).
- In your final output, provide clear instructions on how to rename the `.txt` file to `.csv` before importing into the application.
- **FILE SPLIT RULE (5–10 Chapters per File):** If the material is too large to generate in a single `.txt` file due to output limit/token constraints, split the output into multiple `.txt` files grouped by **5 to 10 chapters per file** (e.g. `study_pack_part1_ch01-10.txt`, `study_pack_part2_ch11-20.txt`).
- **MERGING & RENAMING INSTRUCTIONS:** In your final response, provide explicit step-by-step instructions on:
  1. How to rename `.txt` file(s) to `.csv`.
  2. If split across multiple files, how to merge them into one single `.csv` file before importing (e.g., using text editor copy-paste, Windows PowerShell/Command Prompt `copy *.txt combined.csv` or Mac/Linux `cat *.txt > combined.csv`, ensuring the `#` metadata and CSV header row appear only once at the top of the combined file).

**Final Output Report Rule:**
- In your final output, regardless of the method chosen, you MUST provide a short summary report detailing how many questions were generated for each chapter, and the total number of questions.

**Output Rules — CSV Format:**
- Output ONLY the CSV data exactly matching the following schema. Do not add conversational filler inside the data.
- **CRITICAL Option Length & Complexity Balance:** All four options (`option_a`, `option_b`, `option_c`, `option_d`) MUST be of uniform length, detail level, and grammatical complexity. Never make `option_a` (the correct answer) visibly longer, more detailed, or more qualified than the distractors (`option_b`, `option_c`, `option_d`). Distractors must match the correct option in length and technical detail so learners cannot guess the correct answer simply by picking the longest option.
- First, these metadata lines (fill values from the material):
  `# schema: qe-csv/2`
  `# pack_id: <short-lowercase-hyphenated-id>`
  `# title: <book or subject title>`
  `# version: 1`
  `# language: en`
  `# certification: <exam name, or the subject>`
  `# author: <source author or "AI-generated">`
  `# overview: <3–5 sentence overview of the whole book/subject: what it covers and why it matters>`
- Then exactly this header row:
  `id,type,question,option_a,option_b,option_c,option_d,correct,explanation,topic,chapter_summary,chapter_key_points,chapter_why,difficulty,tags,reference`
- Process the material **chapter by chapter, in order**. Use the chapter title as the `topic` value for all of that chapter's rows.
- On the **first row of each chapter**, fill:
  - `chapter_summary`: 3–5 sentences summarising the chapter.
  - `chapter_key_points`: the essential points to memorise, separated by semicolons.
  - `chapter_why`: 1–2 sentences on why this chapter is essential for the exam.
  - Leave these three columns empty on the chapter's remaining rows.
- For each chapter, extract exhaustive exam questions adhering strictly to the volume requested in the Level of Learning (Lite/Medium/Hard). If the chapter is short, extract every possible testable fact.
- **Question format:** each question is single-answer multiple choice with four options.
  - `option_a` = the **correct** answer.
  - `option_b` = a distractor that is ~80% close to correct but still wrong.
  - `option_c` = a distractor ~50% close but wrong.
  - `option_d` = a distractor ~25% close but wrong.
  - `correct` = `A` (always — the app will randomise the display order of options for the learner).
  - `type` = `single`.
- `explanation`: for every question, a clear teaching explanation of why the correct answer is right (and, briefly, why the close distractor is wrong) — written to help a learner who answered incorrectly.
- `difficulty`: integer 1 (easy) to 5 (hard).
- `tags`: 1–3 lowercase topic tags separated by semicolons.
- `reference`: the clause/section/page of the source if identifiable, else leave empty.
- `id`: unique per row, e.g. `c01q001`, `c01q002`, … (chapter number + question number).
- **CSV hygiene:** if any field contains a comma, double-quote the whole field. 

**Example Output Structure (Metadata & 1 Chapter):**
```csv
# schema: qe-csv/2
# pack_id: example-pack
# title: Example Physics Course
# version: 1
# language: en
# certification: Physics 101
# author: AI-generated
# overview: This pack covers fundamental physics concepts including mechanics, thermodynamics, and electromagnetism.
id,type,question,option_a,option_b,option_c,option_d,correct,explanation,topic,chapter_summary,chapter_key_points,chapter_why,difficulty,tags,reference
c01q001,single,"What is the standard unit of force?","Newton","Joule","Watt","Pascal",A,"The Newton (N) is the SI unit of force, defined as 1 kg·m/s².",CHAPTER 1 MECHANICS,"Mechanics is the study of motion and forces.","F=ma; Newton's laws; Conservation of energy","Mechanics forms the foundational basis for all classical physics problems on the exam.",2,"force;newton","Chapter 1, p. 5"
c01q002,single,"Which law states that for every action there is an equal and opposite reaction?","Newton's Third Law","Newton's First Law","Hooke's Law","Boyle's Law",A,"Newton's Third Law dictates that interacting bodies apply forces to one another that are equal in magnitude and opposite in direction.",CHAPTER 1 MECHANICS,,,,2,"newtons laws;reaction","Chapter 1, p. 12"
```''';

class AiPromptScreen extends StatelessWidget {
  const AiPromptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const QeAppBar(title: 'Generate Pack with AI'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Clipboard.setData(const ClipboardData(text: _canonicalPrompt));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Prompt copied to clipboard')),
          );
        },
        icon: const Icon(Icons.copy),
        label: const Text('Copy Prompt'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Create your own study packs',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildStep(context, '1', 'Copy the prompt using the button below.'),
          _buildStep(
            context,
            '2',
            'Paste it into your favorite AI model (ChatGPT, Claude, Gemini) along with your book chapter or study text.',
          ),
          _buildStep(context, '3', 'Save the AI\'s output as a .csv file.'),
          _buildStep(context, '4', 'Import the file into the Library.'),
          const SizedBox(height: 32),
          Text(
            'Canonical Prompt',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: QeBorderRadius.lg,
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: SelectableText(
              _canonicalPrompt,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: QeFonts.mono,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 80), // Fab spacing
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, String number, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            child: Text(
              number,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
