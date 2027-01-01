"""Reads the text of a PDF with two readers, and finds quotes on its pages."""
import re
import unicodedata

import pypdfium2 as pdfium
import pypdfium2.raw as raw
from pdfminer.high_level import extract_pages
from pdfminer.layout import LTTextContainer

NUMBER = re.compile(r'\d+(?:[.,]\d+)*(?:/\d+)?')
_DASHES = '\u2010\u2011\u2012\u2013\u2014\u2212'
_SAME = {**dict.fromkeys(_DASHES, '-'), '\u2044': '/', '\u2215': '/',
         '\u2018': "'", '\u2019': "'", '\u201c': '"', '\u201d': '"'}
# Marks whose misreading doesn't change a fact.
_PLAIN_MARKS = set('.,;:\'"()[]{}-/^_&!?\u2022*|')


def normal_with_map(text, join_words=True):
    """[text] in one spelling, and for each character where it came from.

    10² becomes 10^2 and 1¾ becomes 1 3/4, so that neither turns into another
    number. Words split at the end of a line are joined with [join_words].
    """
    out, places = [], []

    def add(piece, place):
        for char in piece:
            if char.isspace():
                if not out or out[-1] == ' ':
                    continue
                char = ' '
            out.append(char)
            places.append(place)

    i, raised = 0, None
    while i < len(text):
        char = text[i]
        shape = unicodedata.decomposition(char).split(' ')
        level = {'<super>': '^', '<sub>': '_'}.get(shape[0])
        if char == '\u00ad':
            pass
        elif shape[0] == '<fraction>' and char != '\u215f':
            if out and out[-1].isdigit():
                add(' ', i)
            add(unicodedata.normalize('NFKC', char).replace('\u2044', '/'), i)
        elif level and char not in 'ªº™℠':
            if raised != level:
                add(level, i)
            value = unicodedata.normalize('NFKC', char)
            add(''.join(_SAME.get(c, c) for c in value), i)
        else:
            value = _SAME.get(char) or unicodedata.normalize('NFKC', char)
            if value == '-' and i and text[i - 1].islower():
                rest = re.match(r'[ \t]*\r?\n\s*(?=[^\W\d_])', text[i + 1:i + 40])
                if rest:
                    if not join_words:
                        add('-', i)
                    i += 1 + rest.end()
                    raised = None
                    continue
            add(value, i)
        raised = level
        i += 1
    while out and out[-1] == ' ':
        out.pop()
        places.pop()
    return ''.join(out), places


def normal(text, join_words=True):
    return normal_with_map(text, join_words)[0]


def find(quote, text):
    """Where [quote] stands in [text]: a list of (start, end) in [text]."""
    for join_words in (True, False):
        page, places = normal_with_map(text, join_words)
        wanted = normal(quote, join_words)
        if not wanted:
            return []
        found, start = [], page.find(wanted)
        while start >= 0:
            end = start + len(wanted)
            # "9 mm" isn't found in "19 mm", nor "1/4" in "1/45".
            before = page[start - 1] if start else ' '
            after = page[end] if end < len(page) else ' '
            if not (before.isalnum() and wanted[0].isalnum()) and not (
                    after.isalnum() and wanted[-1].isalnum()):
                found.append((places[start], places[end - 1] + 1))
            start = page.find(wanted, start + 1)
        if found:
            return found
    return []


class Page:
    """The text of one page as the first reader sees it, with positions."""

    def __init__(self, page):
        self.text = ''
        self.boxes = []
        reader = page.get_textpage()
        normal_size = None  # box of the last character of normal size
        right = 0  # where the last character ends
        level = None
        for i in range(reader.count_chars()):
            char = chr(raw.FPDFText_GetUnicode(reader, i) or 0xFFFD)
            if char in '\x02\ufffe':  # a hyphen that splits a word at a line end
                self._add('-', None)
                self._add('\n', None)
                continue
            if char == '\r':
                continue
            if char.isspace():
                self._add(char, None)
                level = None
                continue
            box = reader.get_charbox(i, loose=True)
            new = None
            if normal_size:
                size = normal_size[3] - normal_size[1]
                shift = (box[1] - normal_size[1]) / size
                if box[3] - box[1] < 0.85 * size and -1 < box[0] - right < size:
                    if 0.2 < shift < 0.9 and (char.isalnum() or char in '+-\u2212'):
                        new = '^'
                    elif -0.6 < shift < 0 and char.isdigit():
                        new = '_'
            if new and new != level:
                self._add(new, None)
            level = new
            if new is None:
                normal_size = box
            right = box[2]
            self._add(char, box)
        self._join_fractions()

    def _add(self, char, box):
        self.text += char
        self.boxes.append(box)

    def _join_fractions(self):
        """^3/_4, a fraction set in small digits, is 3/4."""
        pattern = re.compile(r'\^(\d+)\s*([/\u2044])\s*_(\d+)')
        match = pattern.search(self.text)
        while match:
            keep = [match.start(), *range(*match.span(1)), match.start(2),
                    *range(*match.span(3))]
            self.boxes[match.start():match.end()] = [self.boxes[i] for i in keep]
            fraction = f' {match[1]}/{match[3]}'
            self.text = self.text[:match.start()] + fraction + self.text[match.end():]
            match = pattern.search(self.text)

    def rectangles(self, start, end):
        """One box (left, bottom, right, top) for each line of a passage."""
        lines = []
        for box in self.boxes[start:end]:
            if box is None:
                continue
            middle = (box[1] + box[3]) / 2
            if lines and lines[-1][1] <= middle <= lines[-1][3]:
                old = lines[-1]
                lines[-1] = (min(old[0], box[0]), min(old[1], box[1]),
                             max(old[2], box[2]), max(old[3], box[3]))
            else:
                lines.append(box)
        return lines


def second_reading(path, numbers):
    """The text of pages by another reader, which decodes fonts itself."""
    for page in extract_pages(path, page_numbers=[n - 1 for n in numbers]):
        yield ''.join(item.get_text() for item in page
                      if isinstance(item, LTTextContainer))


def disagreements(quote, first, second):
    """Numbers and signs of [quote] that the two readings of a page don't share."""
    quote = normal(quote)
    first = normal(first)
    # The second reader doesn't mark raised digits.
    second = normal(second)
    numbers = set(NUMBER.findall(second.replace('^', '').replace('_', '')))
    unmarked = re.sub(r'(?<=\w)[\^_](?=[\w+-])', '', quote)
    found = [n for n in NUMBER.findall(unmarked) if n not in numbers]
    for sign in sorted(set(quote)):
        if sign.isalnum() or sign.isspace() or sign in _PLAIN_MARKS:
            continue
        if first.count(sign) != second.count(sign):
            found.append(sign)
    return list(dict.fromkeys(found))


def open_pdf(path):
    return pdfium.PdfDocument(path)
