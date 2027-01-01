"""Turns a PDF into a study pack for the QeEdu app, together with an AI agent.

The agent writes the questions; this script reads the PDF, checks every
question against it, shows them for review and makes the zip. Start with
"python pack.py status": it always says what to do next.
"""
import argparse
import csv
import hashlib
import io
import json
import os
import re
import shutil
import subprocess
import sys
import venv
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
PACKS = HERE / 'packs'
TRIAL = 30  # questions that are all reviewed before the rest is written
ONE_IN = 10  # of the later questions without a flag, reviewed as a sample
COLUMNS = ['id', 'type', 'question', *(f'option_{c}' for c in 'abcdef'),
           'correct', 'explanation', 'topic', 'chapter_summary',
           'chapter_key_points', 'chapter_why', 'difficulty', 'tags',
           'reference', 'image', 'explanation_image']


def fail(message):
    sys.exit('PROBLEM: ' + message)


def use_libraries():
    """Runs again in a private environment that has the libraries."""
    wanted = (HERE / 'requirements.txt').read_text('utf-8')
    place = HERE / '.venv'
    python = place / ('Scripts/python.exe' if os.name == 'nt' else 'bin/python')
    ready = place / 'ready.txt'
    if Path(sys.prefix).resolve() == place.resolve():
        return
    if not ready.exists() or ready.read_text('utf-8') != wanted:
        print('Installing two small PDF readers into .venv, once.', flush=True)
        venv.create(place, with_pip=True, clear=True)
        # No cache: it would be written to drive C.
        done = subprocess.run([python, '-m', 'pip', 'install', '--quiet',
                               '--no-cache-dir', '--disable-pip-version-check',
                               '-r', HERE / 'requirements.txt'])
        if done.returncode:
            fail('the libraries could not be installed. Is there an internet '
                 'connection, and may this program use it?')
        ready.write_text(wanted, 'utf-8')
    sys.exit(subprocess.run([python, __file__, *sys.argv[1:]]).returncode)


def read_json(path, default=None):
    if default is not None and not path.exists():
        return default
    try:
        return json.loads(path.read_text('utf-8-sig'))
    except (OSError, ValueError) as error:
        fail(f'{path} can\'t be read: {error}')


def write_json(path, value):
    """Replaces the file in one step, so that a crash can't leave half of it."""
    new = path.with_suffix('.new')
    new.write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n', 'utf-8')
    new.replace(path)


def fingerprint(value):
    text = json.dumps(value, ensure_ascii=False, sort_keys=True)
    return hashlib.sha256(text.encode()).hexdigest()[:16]


def slug(text):
    return re.sub(r'[^a-z0-9]+', '-', text.lower()).strip('-')[:64].strip('-')


class Pack:
    """One pack in the making: a folder in packs/."""

    def __init__(self, name):
        self.folder = PACKS / name
        if not (self.folder / 'job.json').is_file():
            known = ', '.join(names()) or 'none yet'
            fail(f'there is no pack "{name}". Packs: {known}')
        self.job = read_json(self.folder / 'job.json')
        self._document = None
        self._pages = {}

    def file(self, name):
        return self.folder / name

    @property
    def document(self):
        from pdf_text import open_pdf
        if self._document is None:
            self._document = open_pdf(self.file('source.pdf'))
        return self._document

    def page(self, number):
        """Text with positions, read again from the PDF."""
        from pdf_text import Page
        if number not in self._pages:
            self._pages[number] = Page(self.document[number - 1])
        return self._pages[number]

    def page_text(self, number):
        """(first reading, second reading) of a page, see check_question."""
        if not self.job['first_page'] <= number <= self.job['last_page']:
            return None
        stem = f'pages/p{number:04d}'
        seen = self.file(stem + '.seen.txt')
        if seen.exists():
            return seen.read_text('utf-8-sig'), None
        return (self.file(stem + '.txt').read_text('utf-8'),
                self.file(stem + '.second.txt').read_text('utf-8'))

    def plan(self):
        """chapters.json with its problems."""
        plan = read_json(self.file('chapters.json'))
        problems = []
        chapters = plan.get('chapters') if isinstance(plan, dict) else None
        if not isinstance(chapters, list) or not chapters:
            return {'chapters': []}, ['chapters.json has no "chapters"']
        titles = set()
        for chapter in chapters:
            title = str(chapter.get('title', '')).strip()
            where = f'chapter "{title}"'
            if not title or len(title) > 80 or title in titles:
                problems.append(f'{where}: the title must be there once, '
                                'with 80 characters at most')
            titles.add(title)
            pages = chapter.get('pages')
            if not (isinstance(pages, list) and len(pages) == 2
                    and all(type(p) is int for p in pages)
                    and self.job['first_page'] <= pages[0] <= pages[1]
                    <= self.job['last_page']):
                problems.append(f'{where}: "pages" must be [first, last] within '
                                f'{self.job["first_page"]} to {self.job["last_page"]}')
                continue
            if type(chapter.get('questions')) is not int or chapter['questions'] < 0:
                problems.append(f'{where}: "questions" must be a number')
                continue
            from checks import numbers_missing
            points = chapter.get('key_points', [])
            if not isinstance(points, list):
                problems.append(f'{where}: "key_points" must be a list')
                continue
            intro = ' '.join([chapter.get('summary', ''), *points, chapter.get('why', '')])
            texts = [self.page_text(p)[0] for p in range(pages[0], pages[1] + 1)]
            missing = numbers_missing(intro, [*texts, title])
            if missing:
                problems.append(f'{where}: the introduction has numbers that its '
                                f'pages don\'t: {", ".join(missing)}')
        if not problems:
            total = sum(c['questions'] for c in chapters)
            if total > self.job['questions']:
                problems.append(f'the chapters plan {total} questions, '
                                f'the limit is {self.job["questions"]}')
        return plan, problems

    def questions(self):
        found = []
        for path in sorted(self.file('questions').glob('*.json')):
            part = read_json(path)
            if not isinstance(part, list) or not all(isinstance(q, dict) for q in part):
                fail(f'{path} must be a list of questions')
            found += part
        return found


def names():
    return sorted(p.parent.name for p in PACKS.glob('*/job.json'))


def examine(pack):
    """All questions with their problems and flags, and what needs a review."""
    from checks import check_question
    plan, plan_problems = pack.plan()
    titles = {c.get('title') for c in plan['chapters']}
    built = read_json(pack.file('built.json'), {'version': 0, 'ids': {}})
    approved = read_json(pack.file('approved.json'), {'trial': False, 'ids': {}})
    rejected = read_json(pack.file('rejected.json'), {})
    results, ids, stems, per_chapter = [], set(), {}, {}
    for number, question in enumerate(pack.questions()):
        name = question.get('id')
        problems, flags = check_question(question, pack.page_text,
                                         translated=pack.job['translated'])
        if not isinstance(name, str) or not re.fullmatch(r'[A-Za-z0-9_-]{1,64}', name):
            problems.append('"id" must have letters, digits, - and _ only')
            name = f'(number {number + 1})'
        elif name in ids:
            problems.append('another question has the same id')
        ids.add(name)
        chapter = question.get('chapter')
        if chapter not in titles:
            problems.append(f'"chapter" {chapter!r} is not in chapters.json')
        per_chapter[chapter] = per_chapter.get(chapter, 0) + 1
        mark = fingerprint(question)
        old = built['ids'].get(name)
        if old and old['right'] != question.get('right') and old['quote'] != question.get('quote'):
            problems.append('this id was another question in the last pack, where it '
                            'has progress. Give the new question a new id')
        twin = (str(question.get('question', '')).strip().lower(),
                fingerprint(question.get('picture')))
        if twin in stems:
            problems.append(f'the same question as {stems[twin]}')
        stems.setdefault(twin, name)
        if rejected.get(name, {}).get('mark') == mark:
            problems.append(f'rejected in the review: {rejected[name]["reason"] or "no reason given"}')
        if not problems and question.get('picture'):
            from pictures import Problem, picture_places
            try:
                flags += picture_places(pack, question)[2]
            except Problem as error:
                problems.append(f'picture: {error}')
        sample = int(hashlib.sha256(name.encode()).hexdigest(), 16) % ONE_IN == 0
        review = (not approved['trial'] or bool(flags) or sample) \
            and approved['ids'].get(name) != mark
        results.append({'id': name, 'question': question, 'problems': problems,
                        'flags': flags, 'mark': mark, 'review': review})
    for chapter in plan['chapters']:
        made = per_chapter.get(chapter.get('title'), 0)
        if type(chapter.get('questions')) is int and made > chapter['questions']:
            plan_problems.append(f'chapter "{chapter["title"]}" has {made} questions, '
                                 f'{chapter["questions"]} are planned')
    return plan, plan_problems, results, approved, per_chapter


def report(plan_problems, results):
    """Prints the problems. True if there are none."""
    for problem in plan_problems:
        print(f'PROBLEM chapters.json: {problem}')
    for result in results:
        for problem in result['problems']:
            print(f'PROBLEM {result["id"]}: {problem}')
    for result in results:
        if result['flags'] and not result['problems']:
            print(f'FLAG {result["id"]}: {"; ".join(result["flags"])}')
    singles = [r['question'] for r in results if not r['problems']
               and r['question'].get('type', 'single') == 'single']
    longest = sum(len(q['right'][0]) > 1.2 * max(map(len, q['wrong'])) for q in singles)
    if len(singles) >= 10 and longest * 3 > len(singles):
        print(f'NOTE the right answer is clearly the longest in {longest} of '
              f'{len(singles)} questions, so it can be guessed. Even them out.')
    return not plan_problems and not any(r['problems'] for r in results)


# Commands


def new(args):
    from pdf_text import Page, open_pdf, second_reading
    source = Path(args.pdf).expanduser()
    if not source.is_file():
        fail(f'there is no file {source}')
    name = args.id or slug(args.title)
    if not re.fullmatch(r'[a-z0-9-]{3,64}', name):
        fail('give --id with 3 to 64 small letters, digits and -')
    if not 1 <= len(args.title) <= 120:
        fail('the title must have 1 to 120 characters')
    if not re.fullmatch(r'[a-z]{2,3}(-[A-Za-z0-9-]+)?', args.language):
        fail('--language must be a code such as en, ru or de')
    if len(args.exam) > 60:
        fail('the exam name must have 60 characters at most')
    if not 1 <= args.questions <= 50000:
        fail('--questions must be 1 to 50000')
    folder = PACKS / name
    if folder.exists():
        fail(f'the pack "{name}" is already there. Go on with it: '
             f'python pack.py status {name}')
    try:
        document = open_pdf(source)
    except Exception as error:
        fail(f'the PDF can\'t be opened: {error}')
    first, last = 1, len(document)
    if args.pages:
        match = re.fullmatch(r'(\d+)-(\d+)', args.pages)
        if not match or not 1 <= int(match[1]) <= int(match[2]) <= last:
            fail(f'--pages must be such as 5-20, within 1-{last}')
        first, last = int(match[1]), int(match[2])

    work = folder.with_name(name + '.new')
    shutil.rmtree(work, ignore_errors=True)
    (work / 'pages').mkdir(parents=True)
    (work / 'questions').mkdir()
    shutil.copyfile(source, work / 'source.pdf')
    lengths, pictures = {}, []
    wanted = range(first, last + 1)
    print(f'Reading {len(wanted)} pages twice.', flush=True)
    for number, second in zip(wanted, second_reading(source, wanted)):
        text = Page(document[number - 1]).text
        readable = len(re.findall(r'[^\W_]', text))
        unknown = len(re.findall(r'[\ufffd\ue000-\uf8ff]', text))
        if readable < 20 or unknown > readable / 5:
            pictures.append(number)
        lengths[number] = readable
        stem = work / 'pages' / f'p{number:04d}'
        stem.with_suffix('.txt').write_text(text, 'utf-8')
        stem.with_suffix('.second.txt').write_text(second, 'utf-8')
    marks = []
    for mark in document.get_toc(max_depth=1):
        place = mark.get_dest()
        index = place.get_index() if place else None
        if index is not None and first <= index + 1 <= last and mark.get_title().strip():
            if not marks or marks[-1][1] < index + 1:
                marks.append((mark.get_title().strip()[:80], index + 1))
    if not marks or marks[0][1] > first:
        marks.insert(0, (args.title[:80], first))
    chapters, titles = [], set()
    for i, (title, start) in enumerate(marks):
        end = marks[i + 1][1] - 1 if i + 1 < len(marks) else last
        while title in titles:
            title = f'{title[:74]} ({i + 1})'
        titles.add(title)
        share = sum(lengths[p] for p in range(start, end + 1))
        chapters.append({'title': title, 'pages': [start, end],
                         'questions': args.questions * share // (sum(lengths.values()) or 1),
                         'summary': '', 'key_points': [], 'why': '', 'done': False})
    write_json(work / 'chapters.json', {'ready': False, 'overview': '', 'chapters': chapters})
    write_json(work / 'job.json', {
        'title': args.title, 'exam': args.exam, 'questions': args.questions,
        'language': args.language, 'translated': args.translated,
        'first_page': first, 'last_page': last, 'source': source.name,
        'picture_pages': pictures})
    work.replace(folder)
    print(f'Created packs/{name} from {source.name}, pages {first} to {last}.')
    if pictures:
        print(f'{len(pictures)} pages have no text to copy: '
              + ', '.join(map(str, pictures[:40])) + (' ...' if len(pictures) > 40 else ''))
    status(argparse.Namespace(name=name))


def status(args):
    name = getattr(args, 'name', None)
    if not name:
        if len(names()) != 1:
            print('Packs: ' + (', '.join(names()) or 'none yet'))
            print('NEXT: python pack.py status <pack>, or python pack.py new for another PDF '
                  '(python pack.py new --help).')
            return
        name = names()[0]
    pack = Pack(name)
    folder = f'packs/{name}'
    plan, plan_problems, results, approved, per_chapter = examine(pack)
    planned = sum(c.get('questions', 0) for c in plan['chapters']
                  if type(c.get('questions')) is int)
    print(f'Pack {name}: {len(results)} questions written, {planned} planned, '
          f'limit {pack.job["questions"]}.')
    if not plan.get('ready'):
        for problem in plan_problems:
            print('PROBLEM chapters.json: ' + problem)
        unread = [p for p in pack.job['picture_pages']
                  if not pack.file(f'pages/p{p:04d}.seen.txt').exists()]
        if unread:
            print(f'Pages without text: {", ".join(map(str, unread[:20]))}. See "Pages without '
                  'text" in the instructions.')
        print(f'NEXT: read the pages in {folder}/pages and finish {folder}/chapters.json '
              '(Step 2). Then set "ready": true.')
        return
    if not report(plan_problems, results):
        print('NEXT: repair the problems above, then run status again.')
        return
    waiting = [r for r in results if r['review']]
    open_chapters = [c for c in plan['chapters'] if not c.get('done')
                     and per_chapter.get(c['title'], 0) < c['questions']]
    trial_full = len(results) >= TRIAL or not open_chapters
    if not results and not open_chapters:
        print('NEXT: plan some questions in chapters.json.')
    elif not approved['trial'] and not trial_full:
        chapter = open_chapters[0]
        print(f'NEXT: write questions for "{chapter["title"]}" (Step 3), pages '
              f'{chapter["pages"][0]} to {chapter["pages"][1]}. Stop at {TRIAL} questions '
              f'in all: {TRIAL - len(results)} to go.')
    elif not approved['trial']:
        print(f'NEXT: STOP for the trial (Step 4). Run: python pack.py review {name}')
    elif open_chapters:
        chapter = open_chapters[0]
        made = per_chapter.get(chapter['title'], 0)
        print(f'NEXT: write questions for "{chapter["title"]}" (Step 3), pages '
              f'{chapter["pages"][0]} to {chapter["pages"][1]}: {made} of '
              f'{chapter["questions"]} are there. If the pages hold no more facts worth '
              'asking, set "done": true for the chapter.')
    elif waiting:
        print(f'NEXT: STOP for the review of {len(waiting)} questions (Step 4). '
              f'Run: python pack.py review {name}')
    else:
        print(f'NEXT: python pack.py build {name}')


def check(args):
    pack = Pack(args.name)
    _, plan_problems, results, _, _ = examine(pack)
    good = report(plan_problems, results)
    print(f'{len(results)} questions, {sum(bool(r["problems"]) for r in results)} with '
          f'problems, {sum(bool(r["flags"]) for r in results)} flagged.')
    if not good:
        sys.exit(1)


def show_page(args):
    """Makes a picture of a page, for the agent to look at."""
    pack = Pack(args.name)
    if pack.page_text(args.number) is None:
        fail(f'page {args.number} is not part of this pack')
    from pictures import draw_page
    target = pack.file(f'pages/p{args.number:04d}.png')
    draw_page(pack, args.number)[0].save(target)
    print(target)


def review(args):
    from pictures import review_page
    pack = Pack(args.name)
    _, plan_problems, results, _, _ = examine(pack)
    if not report(plan_problems, results):
        fail('repair the problems above first')
    waiting = [r for r in results if r['review']]
    if not waiting:
        print('Nothing is waiting for a review.')
        return
    page = review_page(pack, waiting)
    write_json(pack.file('shown.json'), {r['id']: r['mark'] for r in waiting})
    print(f'{len(waiting)} questions to review: {page}')
    print('Ask the person to open it in a browser. Wait for their answer.')


def approve(args):
    """Records what the person decided about the questions last shown."""
    pack = Pack(args.name)
    shown = read_json(pack.file('shown.json'), {})
    if not shown:
        fail('no review page was made yet')
    unknown = [i for i in args.reject if i not in shown]
    if unknown:
        fail('not on the review page: ' + ', '.join(unknown))
    now = {q.get('id'): fingerprint(q) for q in pack.questions()}
    approved = read_json(pack.file('approved.json'), {'trial': False, 'ids': {}})
    rejected = read_json(pack.file('rejected.json'), {})
    for name, mark in shown.items():
        if name in args.reject:
            rejected[name] = {'mark': mark, 'reason': args.reason}
        elif now.get(name) == mark:
            approved['ids'][name] = mark
    approved['trial'] = True
    approved.setdefault('words', []).append(args.words)
    write_json(pack.file('rejected.json'), rejected)
    write_json(pack.file('approved.json'), approved)
    pack.file('shown.json').unlink()
    print(f'{len(shown) - len(args.reject)} approved, {len(args.reject)} rejected.')
    status(args)


def build(args):
    from pictures import question_pictures
    pack = Pack(args.name)
    plan, plan_problems, results, _, _ = examine(pack)
    if not report(plan_problems, results):
        fail('no zip was made. Repair the problems above')
    if not results:
        fail('there are no questions yet')
    waiting = [r['id'] for r in results if r['review']]
    if waiting:
        fail(f'no zip was made. {len(waiting)} questions wait for a review: '
             f'python pack.py review {args.name}')
    built = read_json(pack.file('built.json'), {'version': 0, 'ids': {}})
    version = built['version'] + 1
    chapters = {c['title']: c for c in plan['chapters']}
    order = {title: i for i, title in enumerate(chapters)}
    results.sort(key=lambda r: order[r['question']['chapter']])

    def line(key, value):
        # A quote mark or line break would end the # line early.
        value = ' '.join(str(value).replace('"', "'").split())
        return f'# {key}: {value}\n' if value else ''

    job = pack.job
    text = io.StringIO()
    text.write('# schema: qe-csv/3\n' + line('pack_id', args.name) + line('title', job['title'])
               + line('version', version) + line('language', job['language'])
               + line('certification', job['exam']) + line('source', job['source'])
               + line('overview', plan.get('overview', '')))
    rows = csv.DictWriter(text, COLUMNS, restval='', lineterminator='\n')
    rows.writeheader()
    media, introduced = {}, set()
    for result in results:
        question, name = result['question'], result['id']
        title = question['chapter']
        row = {'id': name, 'type': question.get('type', 'single'),
               'question': question['question'].strip(),
               'explanation': question['explanation'].strip(), 'topic': title,
               'difficulty': question.get('difficulty', 3),
               'tags': ';'.join(question.get('tags', [])),
               'reference': reference(pack, question)}
        if row['type'] == 'truefalse':
            row['correct'] = question['right'][0].lower()
        else:
            # Mixed, always in the same way, so that A isn't always right.
            options = sorted([*question['right'], *question['wrong']],
                             key=lambda o: fingerprint([name, o]))
            for letter, option in zip('abcdef', options):
                row[f'option_{letter}'] = option.strip()
            row['correct'] = ';'.join(letter.upper() for letter, option
                                      in zip('abcdef', options) if option in question['right'])
        if title not in introduced:
            introduced.add(title)
            chapter = chapters[title]
            row['chapter_summary'] = chapter.get('summary', '')
            row['chapter_key_points'] = '; '.join(
                p.replace(';', ',') for p in chapter.get('key_points', []))
            row['chapter_why'] = chapter.get('why', '')
        if question.get('picture'):
            for column, data in question_pictures(pack, question).items():
                file = f'media/{name}-{"q" if column == "image" else "e"}.png'
                media[file] = data
                row[column] = file
        rows.writerow(row)
    content = fingerprint([text.getvalue().replace(f'# version: {version}\n', '', 1),
                           {f: hashlib.sha256(d).hexdigest() for f, d in media.items()}])
    last = pack.file(f'{args.name}-v{version - 1}.zip')
    if content == built.get('content') and last.exists():
        print(f'Nothing changed since the last zip: {last}')
        return
    target = pack.file(f'{args.name}-v{version}.zip')
    new_file = target.with_suffix('.new')
    with zipfile.ZipFile(new_file, 'w', zipfile.ZIP_DEFLATED) as archive:
        archive.writestr('pack.csv', text.getvalue())
        for file, data in media.items():
            archive.writestr(file, data)
    new_file.replace(target)
    ids = {**built['ids'], **{r['id']: {'right': r['question']['right'],
                                       'quote': r['question']['quote']} for r in results}}
    write_json(pack.file('built.json'), {'version': version, 'ids': ids,
                                         'content': content})
    print(f'{len(results)} questions, {len(media)} pictures: {target}')
    gone = len(set(built['ids']) - {r['id'] for r in results})
    if gone:
        print(f'{gone} questions of an earlier pack are left out. The app hides them '
              'and keeps their progress.')


def reference(pack, question):
    """Where the fact stands, with the page number printed on the page."""
    number = question['page']
    label = pack.document.get_page_label(number - 1)
    page = f'page {label} (PDF page {number})' if label and label != str(number) \
        else f'page {number}'
    clause = question.get('clause', '').strip()
    return f'{clause}, {page}' if clause else page


def main():
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding='utf-8')
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    commands = parser.add_subparsers(required=True, metavar='command')

    def command(name, run, text, needs_pack=True):
        sub = commands.add_parser(name, help=text, description=text)
        sub.set_defaults(run=run)
        if needs_pack:
            sub.add_argument('name', help='the pack, a folder in packs/')
        return sub

    sub = command('new', new, 'start a pack from a PDF', needs_pack=False)
    sub.add_argument('pdf')
    sub.add_argument('--title', required=True, help='shown in the app')
    sub.add_argument('--questions', required=True, type=int, help='at most this many')
    sub.add_argument('--exam', default='', help='the exam the pack is for, as named in the app')
    sub.add_argument('--language', default='en', help='of the questions, such as en or ru')
    sub.add_argument('--translated', action='store_true',
                     help='the questions are in another language than the PDF')
    sub.add_argument('--pages', help='only these PDF pages, such as 5-20')
    sub.add_argument('--id', help='small letters, digits and -; made from the title if left out')
    sub = command('status', status, 'say what to do next', needs_pack=False)
    sub.add_argument('name', nargs='?')
    command('check', check, 'check all questions')
    sub = command('page', show_page, 'make a picture of a PDF page')
    sub.add_argument('number', type=int)
    command('review', review, 'make the review page')
    sub = command('approve', approve, 'record the decision of the person, never your own')
    sub.add_argument('--words', required=True, help='what the person wrote')
    sub.add_argument('--reject', nargs='*', default=[], metavar='ID')
    sub.add_argument('--reason', default='', help='why these were rejected')
    command('build', build, 'make the zip for the app')
    args = parser.parse_args()
    use_libraries()
    args.run(args)


if __name__ == '__main__':
    main()
