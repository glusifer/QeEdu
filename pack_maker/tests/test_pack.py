"""Run from pack_maker: .venv/bin/python -m unittest discover tests
(on Windows .venv\\Scripts\\python)."""
import contextlib
import csv
import io
import json
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

import pack  # noqa: E402
from checks import check_question, same_answer  # noqa: E402
from pdf_text import find, normal  # noqa: E402

ROW = 't < 3/4 in (19 mm) 1/4 in (6 mm)'


def question(name='c01q001', **changes):
    """A question that passes, unless [changes] break it."""
    return {'id': name, 'chapter': '1 Pores', 'type': 'single',
            'question': f'How far apart must pores be to count as two? ({name})',
            'right': ['At least 12 mm'], 'wrong': ['At least 8 mm', 'At least 20 mm'],
            'explanation': 'Pores closer together than 12 mm count as one.',
            'page': 1, 'clause': '1.1',
            'quote': 'Pores closer together than 12 mm count as one pore.', **changes}


class PackTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        old = pack.PACKS
        pack.PACKS = Path(folder.name)
        self.addCleanup(lambda: setattr(pack, 'PACKS', old))
        # Nothing of a real run: the script would start itself again.
        old_start = pack.use_libraries
        pack.use_libraries = lambda: None
        self.addCleanup(lambda: setattr(pack, 'use_libraries', old_start))
        self.run_pack('new', ROOT / 'tests/sample.pdf', '--title', 'Sample rules',
                      '--exam', 'Test "A" exam', '--questions', '20')
        self.folder = pack.PACKS / 'sample-rules'
        plan = json.loads((self.folder / 'chapters.json').read_text('utf-8'))
        for chapter, count in zip(plan['chapters'], (12, 6, 2)):
            chapter['questions'] = count
            chapter['done'] = True
        plan['chapters'][0]['summary'] = 'Pores, and the 12 mm between them.'
        plan['ready'] = True
        pack.write_json(self.folder / 'chapters.json', plan)

    def run_pack(self, *args):
        """(what it printed, the problem it stopped with)."""
        out, old = io.StringIO(), sys.argv
        out.reconfigure = lambda **_: None
        sys.argv = ['pack.py', *map(str, args)]
        try:
            with contextlib.redirect_stdout(out):
                pack.main()
        except SystemExit as stop:
            return out.getvalue(), str(stop.code or '')
        finally:
            sys.argv = old
        return out.getvalue(), ''

    def write(self, *questions):
        pack.write_json(self.folder / 'questions/01.json', list(questions))

    def approve_all(self):
        self.run_pack('review', 'sample-rules')
        return self.run_pack('approve', 'sample-rules', '--words', 'yes')

    def rows(self, version=1):
        with zipfile.ZipFile(self.folder / f'sample-rules-v{version}.zip') as archive:
            text = archive.read('pack.csv').decode('utf-8')
            lines = text.split('\n')
            head = [x for x in lines if x.startswith('#')]
            return head, list(csv.DictReader(lines[len(head):])), archive.namelist()

    # The spec's test: four faults are refused and the fifth is flagged.

    def test_faulty_questions(self):
        self.write(
            question('wrong-number', right=['At least 21 mm']),
            question('not-there', quote='Pores must be at least 12 mm apart.'),
            question('two-right', wrong=['At least 1.2 cm', 'At least 8 mm']),
            question('same-id'), question('same-id', question='Another one?'),
            question('sign', right=['1/3 t'], wrong=['1/2 t'],
                     quote='3/4 in ≤ t ≤ 2 in 1/3 t',
                     explanation='The second row of Table 1.'))
        text, _ = self.run_pack('check', 'sample-rules')
        self.assertIn('PROBLEM wrong-number: the right answer says 21', text)
        self.assertIn('PROBLEM not-there: the quote is not on page 1', text)
        self.assertIn('PROBLEM two-right: two right answers', text)
        self.assertIn('PROBLEM same-id: another question has the same id', text)
        self.assertIn('FLAG sign: the two PDF readers disagree on ≤', text)
        _, stop = self.run_pack('build', 'sample-rules')
        self.assertIn('no zip was made', stop)
        self.assertEqual(list(self.folder.glob('*.zip')), [])

    def test_pack_needs_a_review_and_keeps_rejected_questions_out(self):
        self.write(question('a'), question('b'))
        self.assertIn('wait for a review', self.run_pack('build', 'sample-rules')[1])
        self.run_pack('review', 'sample-rules')
        page = (self.folder / 'review/index.html').read_text('utf-8')
        self.assertIn('id="b"', page)
        self.assertTrue((self.folder / 'review/b.jpg').exists())
        self.run_pack('approve', 'sample-rules', '--words', 'b is odd', '--reject', 'b',
                      '--reason', 'odd')
        self.assertIn('PROBLEM b: rejected in the review: odd',
                      self.run_pack('check', 'sample-rules')[0])
        self.write(question('a'))
        self.assertEqual(self.run_pack('build', 'sample-rules')[1], '')
        self.assertIn('Nothing changed', self.run_pack('build', 'sample-rules')[0])
        self.assertEqual([r['id'] for r in self.rows()[1]], ['a'])

    def test_a_question_changed_after_the_review_page_is_not_approved(self):
        self.write(question('a'), question('b'))
        self.run_pack('review', 'sample-rules')
        self.write(question('a'), question('b', explanation='Changed.'))
        self.run_pack('approve', 'sample-rules', '--words', 'all good')
        approved = json.loads((self.folder / 'approved.json').read_text('utf-8'))
        self.assertEqual(list(approved['ids']), ['a'])

    def test_after_the_trial_only_flags_and_a_sample_are_reviewed(self):
        self.write(question('a'))
        self.approve_all()
        later = [question(f'later-{c}') for c in 'bcdefghijk']
        self.write(question('a'), *later, question('flagged', explanation='See 77.'))
        text, _ = self.run_pack('review', 'sample-rules')
        shown = json.loads((self.folder / 'shown.json').read_text('utf-8'))
        self.assertIn('flagged', shown)
        self.assertLess(len(shown), 6, text)

    def test_the_pack(self):
        self.write(
            question('q1'),
            question('q2', type='truefalse', right=['false'], wrong=[],
                     question='Pores 9 mm apart count as two.'),
            question('q3', right=['1/4 in (6 mm)'], wrong=['1/3 t', '5/8 in (16 mm)'],
                     quote=ROW, explanation='The first row of Table 1.',
                     picture={'around': ['Thickness t', '5/8 in (16 mm)'],
                              'cover': '1/4 in (6 mm)'}))
        self.approve_all()
        text, stop = self.run_pack('build', 'sample-rules')
        self.assertEqual(stop, '', text)
        head, rows, files = self.rows()
        self.assertIn("# certification: Test 'A' exam", head)
        self.assertEqual([r['id'] for r in rows], ['q1', 'q2', 'q3'])
        first = rows[0]
        right = first['option_' + first['correct'].lower()]
        self.assertEqual(right, 'At least 12 mm')
        self.assertEqual(first['chapter_summary'], 'Pores, and the 12 mm between them.')
        self.assertEqual(rows[1]['chapter_summary'], '')
        self.assertEqual(rows[1]['correct'], 'false')
        self.assertEqual(first['reference'], '1.1, page 1')
        self.assertEqual(files, ['pack.csv', 'media/q3-q.png', 'media/q3-e.png'])

    def test_a_used_id_is_not_given_to_another_question(self):
        self.write(question('a'))
        self.approve_all()
        self.run_pack('build', 'sample-rules')
        self.write(question('a', right=['twice'], wrong=['once'],
                            quote='The inspector measures each pore twice.'))
        self.assertIn('this id was another question', self.run_pack('check', 'sample-rules')[0])
        # A better wording of the same fact keeps the id.
        self.write(question('a', right=['12 mm or more']))
        self.approve_all()
        self.assertEqual(self.run_pack('build', 'sample-rules')[1], '')
        self.assertIn('# version: 2', self.rows(2)[0])

    def test_introduction_with_a_number_that_the_chapter_does_not_have(self):
        path = self.folder / 'chapters.json'
        plan = json.loads(path.read_text('utf-8'))
        plan['chapters'][0]['key_points'] = ['Keep 14 mm between pores']
        pack.write_json(path, plan)
        self.write(question())
        self.assertIn('numbers that its pages don\'t: 14',
                      self.run_pack('check', 'sample-rules')[0])

    def test_more_questions_than_the_limit(self):
        path = self.folder / 'chapters.json'
        plan = json.loads(path.read_text('utf-8'))
        plan['chapters'][0]['questions'] = 13
        pack.write_json(path, plan)
        self.assertIn('the limit is 20', self.run_pack('check', 'sample-rules')[0])

    def test_picture_problems(self):
        def problem(**picture):
            self.write(question(picture=picture))
            return self.run_pack('check', 'sample-rules')[0]
        self.assertIn('not on page 1', problem(around='nowhere'))
        self.assertIn('2 times in the picture',
                      problem(around=['Thickness t', '5/8 in (16 mm)'], cover='3/4 in'))
        self.assertNotIn('PROBLEM', problem(around=['Thickness t', '5/8 in (16 mm)'],
                                            cover='3/4 in', nth=2))
        self.assertIn('percent', problem(box=[10, 10, 5, 20]))
        self.assertNotIn('PROBLEM', problem(page=4, box=[10, 10, 90, 40]))

    def test_a_picture_cuts_no_cell(self):
        from pictures import _whole_cells

        class Table:
            boxes = [(0, 0, 9, 10), (9, 0, 20, 10), (50, 0, 60, 10), (62, 0, 90, 10),
                     (50, 14, 90, 24), (200, 0, 210, 10)]

        # Widened to the end of the second cell, and it stops before the next line.
        self.assertEqual(_whole_cells(Table, (0, 0, 55, 10)), (-10, -10, 100, 13))

    def test_page_without_text_is_read_from_its_picture_and_flagged(self):
        scan = question('s', chapter='3 Storage', page=4, right=['120 °C'],
                        wrong=['90 °C'], quote='Store electrodes at 120 °C.',
                        explanation='Given on the page.')
        self.write(scan)
        self.assertIn('quote is not on page 4', self.run_pack('check', 'sample-rules')[0])
        (self.folder / 'pages/p0004.seen.txt').write_text('Store electrodes at 120 °C.', 'utf-8')
        self.assertIn('FLAG s: the page has no text that can be copied',
                      self.run_pack('check', 'sample-rules')[0])


class TextTest(unittest.TestCase):
    def test_raised_digits_and_fractions_stay_what_they_are(self):
        self.assertEqual(normal('10² mm, 1¾ in, 10⁻³, H₂O'), '10^2 mm, 1 3/4 in, 10^-3, H_2O')
        self.assertEqual(normal('a – b “c” ﬁne\n  x'), 'a - b "c" fine x')

    def test_words_split_at_a_line_end(self):
        text = 'the inspec-\ntor made a non-\ndestructive test'
        self.assertTrue(find('the inspector made', text))
        self.assertTrue(find('a non-destructive test', text))

    def test_a_number_is_not_found_inside_another(self):
        self.assertEqual(find('9 mm', 'of 19 mm'), [])

    def test_same_answer_in_another_unit(self):
        for a, b in [('3/4 in', '19 mm'), ('1/4 in (6 mm)', '6 mm'), ('100 °C', '212 °F'),
                     ('1,000 N', '1 kN'), ('Two days', 'two days.')]:
            self.assertTrue(same_answer(a, b), (a, b))
        for a, b in [('19 mm', '20 mm'), ('10 to 15 mm', '10 to 20 mm'), ('1/3 t', '1/2 t'),
                     ('t < 19 mm', 't > 19 mm'), ('5', '5 mm'),
                     ('80° S to 84° N', '84° S to 80° N'), ('1950, 1979', '1950'),
                     ('-180 (180W) to +360', '-180 (180W) to +180')]:
            self.assertFalse(same_answer(a, b), (a, b))

    def check(self, right, quote, **changes):
        text = f'Some page. {quote} More of it.'
        return check_question(question(right=[right], quote=quote, explanation='Yes.',
                                       question='What?', wrong=['none'], **changes),
                              lambda n: (text, text) if n == 1 else None)

    def test_units_of_the_right_answer(self):
        self.assertEqual(self.check('10 mm', 'The gap is 10 to 15 mm wide.')[0], [])
        self.assertIn('the quote says 10 mm',
                      self.check('10 cm', 'The gap is 10 to 15 mm wide.')[0][0])
        problems, flags = self.check('95 °C', 'Grade A 95 B 150 C 205')
        self.assertEqual(problems, [])
        self.assertIn('the quote gives no unit for 95 °C', flags)

    def test_sign_of_the_right_answer(self):
        self.assertIn('sign ≥', self.check('≥ 5 mm', 'The leg length is > 5 mm here.')[0][0])


if __name__ == '__main__':
    unittest.main()
