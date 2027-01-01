"""Checks a question against the text of the PDF.

Every check returns texts: problems stop the build, flags only put a question
on the review page.
"""
import re

from pdf_text import NUMBER, disagreements, find, normal

TYPES = ('single', 'multi', 'truefalse')
MIN_QUOTE = 12

# Each unit as (kind, size in the unit of that kind).
UNITS = {
    'mm': ('length', 1), 'cm': ('length', 10), 'm': ('length', 1000),
    'km': ('length', 1e6), 'µm': ('length', 1e-3), 'in': ('length', 25.4),
    'inch': ('length', 25.4), 'inches': ('length', 25.4),
    'ft': ('length', 304.8), 'MPa': ('pressure', 1), 'kPa': ('pressure', 1e-3),
    'Pa': ('pressure', 1e-6), 'bar': ('pressure', 0.1),
    'psi': ('pressure', 0.00689476), 'ksi': ('pressure', 6.89476),
    'g': ('mass', 1), 'mg': ('mass', 1e-3), 'kg': ('mass', 1000),
    'lb': ('mass', 453.592), 's': ('time', 1), 'seconds': ('time', 1),
    'min': ('time', 60), 'minutes': ('time', 60), 'h': ('time', 3600),
    'hours': ('time', 3600), 'days': ('time', 86400), 'N': ('force', 1),
    'kN': ('force', 1000), 'J': ('energy', 1), 'kJ': ('energy', 1000),
    'V': ('voltage', 1), 'kV': ('voltage', 1000), 'A': ('current', 1),
    'mA': ('current', 1e-3), 'W': ('power', 1), 'kW': ('power', 1000),
    'Hz': ('frequency', 1), 'kHz': ('frequency', 1e3),
    'MHz': ('frequency', 1e6), '°C': ('temperature', 1),
    '°F': ('temperature', None), 'K': ('temperature', None),
    '%': ('share', 1), 'dB': ('level', 1), 'rpm': ('speed', 1),
}
# normal() writes µ as the Greek letter.
UNITS = {normal(name): value for name, value in UNITS.items()}
_UNIT = '|'.join(re.escape(u) for u in sorted(UNITS, key=len, reverse=True))
_AMOUNT = re.compile(
    rf'(?<![\w.,/])(?:(\d+)[ -])?(\d+(?:[.,]\d+)*(?:/\d+)?)(?:\s*({_UNIT})(?![\w^]))?')
# "10 to 15 mm" gives 10 its unit too.
_NEXT_UNIT = re.compile(
    rf'[\d.,/ ±+-]*(?:\b(?:to|and|or)\b)?[\d.,/ ±+-]*({_UNIT})(?![\w^])')
_SIGNS = '≤≥<>±≠'
# Powers of units, where a raised digit is nothing unusual.
_POWER = re.compile(r'(?<![\w])(?:mm|cm|m|km|in|ft|s)\^-?\d')


def _value(text):
    if '/' in text:
        top, bottom = text.split('/')
        return _value(top) / (float(bottom) or 1)
    if re.fullmatch(r'\d{1,3}(,\d{3})+(\.\d+)?', text):
        text = text.replace(',', '')
    try:
        return float(text.replace(',', '.'))
    except ValueError:  # 4.2.1
        return None


def amounts(text):
    """The amounts of [text] as (kind, size, unit), and the text without them."""
    text = normal(text)
    found = []
    for whole, number, unit in _AMOUNT.findall(text):
        value = _value(number)
        if value is None:
            continue
        if whole:
            if '/' in number:
                value += int(whole)
            else:
                found.append((None, float(whole), None))
        kind, size = UNITS.get(unit, (None, 1))
        if unit == normal('°F'):
            value, size = (value - 32) / 1.8, 1
        elif unit == 'K':
            value, size = value - 273.15, 1
        found.append((kind, value * size, unit or None))
    return found, ' '.join(re.findall(r'[^\W\d_]+|[≤≥<>±-]', _AMOUNT.sub(' ', text))).lower()


def same_answer(a, b):
    """Whether two options say the same, also in another unit."""
    if normal(a).lower().strip(' .') == normal(b).lower().strip(' .'):
        return True
    (first, rest_a), (second, rest_b) = amounts(a), amounts(b)
    if not first or not second or rest_a != rest_b:
        return False

    def close(x, y):
        if x[0] != y[0]:
            return False
        # 1/4 in is given as 6 mm: 6 % apart.
        part = 0.001 if x[2] == y[2] else 0.06
        return abs(x[1] - y[1]) <= part * max(abs(x[1]), abs(y[1]))

    def values(found):
        """Each value once: "1/4 in (6 mm)" is one value in two units."""
        groups = []
        for amount in found:
            if groups and all(amount[2] != other[2] and close(amount, other)
                              for other in groups[-1]):
                groups[-1].append(amount)
            else:
                groups.append([amount])
        return groups

    # In order, because "80 S to 84 N" is not "84 S to 80 N".
    first, second = values(first), values(second)
    return len(first) == len(second) and all(
        any(close(x, y) for x in one for y in other)
        for one, other in zip(first, second))


def _units_after(number, text):
    """The unit that follows each place of [number] in [text], None for none."""
    found = []
    for match in re.finditer(rf'(?<![\w.,/]){re.escape(number)}(?![\d/]|[.,]\d)', text):
        unit = _NEXT_UNIT.match(text, match.end())
        found.append(unit[1] if unit else None)
    return found


def _check_answer(answer, quote, problems, flags):
    answer, quote = normal(answer), normal(quote)
    for match in NUMBER.finditer(answer):
        number = match[0]
        units = _units_after(number, quote)
        if not units:
            problems.append(f'the right answer says {number}, the quote doesn\'t')
            continue
        unit = re.match(rf'\s*({_UNIT})(?![\w^])', answer[match.end():])
        if not unit or unit[1] in units:
            continue
        other = [u for u in units if u]
        if other:
            problems.append(f'the right answer says {number} {unit[1]}, '
                            f'the quote says {number} {other[0]}')
        else:
            flags.append(f'the quote gives no unit for {number} {unit[1]}')
    for sign in _SIGNS:
        if sign in answer and sign not in quote:
            problems.append(f'the right answer has the sign {sign}, the quote doesn\'t')


def _words(text):
    return [w[:5] for w in re.findall(r'[^\W\d_]{4,}', normal(text).lower())]


def _text(question, key, limit, problems, needed=True):
    value = question.get(key, '')
    if not isinstance(value, str):
        problems.append(f'"{key}" must be a text')
        return ''
    if needed and not value.strip():
        problems.append(f'"{key}" is missing')
    if len(value) > limit:
        problems.append(f'"{key}" is longer than {limit} characters')
    return value


def _options(question, key, problems):
    value = question.get(key, [])
    if not isinstance(value, list) or not all(
            isinstance(v, str) and v.strip() for v in value):
        problems.append(f'"{key}" must be a list of texts')
        return []
    if any(len(v) > 500 for v in value):
        problems.append(f'"{key}" has an option longer than 500 characters')
    return value


def check_question(question, page_text, *, translated=False):
    """(problems, flags) of one question.

    [page_text] gives (first reading, second reading) of a PDF page, None when
    the document has no such page. The second reading is None for a page whose
    text the agent read from its picture.
    """
    problems, flags = [], []
    kind = question.get('type', 'single')
    if kind not in TYPES:
        return [f'"type" must be one of {", ".join(TYPES)}'], flags
    stem = _text(question, 'question', 2000, problems)
    explanation = _text(question, 'explanation', 4000, problems)
    quote = _text(question, 'quote', 2000, problems)
    _text(question, 'clause', 120, problems, needed=False)
    right = _options(question, 'right', problems)
    wrong = _options(question, 'wrong', problems)
    if question.get('difficulty', 3) not in (1, 2, 3, 4, 5):
        problems.append('"difficulty" must be 1 to 5')
    tags = question.get('tags', [])
    if not isinstance(tags, list) or not all(
            isinstance(t, str) and len(t) <= 40 and ';' not in t for t in tags):
        problems.append('"tags" must be a list of short texts')

    if kind == 'truefalse':
        if wrong or [r.lower() for r in right] not in (['true'], ['false']):
            problems.append('"right" must be ["true"] or ["false"], without "wrong"')
    else:
        if kind == 'single' and len(right) != 1:
            problems.append('a single question has one right answer')
        if not right or not wrong or len(right) + len(wrong) > 6:
            problems.append('give right and wrong answers, six at most together')
        options = [*right, *wrong]
        for i, a in enumerate(options):
            for j, b in enumerate(options[:i]):
                if same_answer(a, b):
                    problems.append('two right answers: ' if j < len(right) <= i
                                    else 'the same answer twice: ')
                    problems[-1] += f'"{b}" and "{a}"'

    number = question.get('page')
    pages = page_text(number) if type(number) is int else None
    if pages is None:
        problems.append(f'"page" {number!r} is not a page of this pack')
    if problems:
        return problems, flags

    first, second = pages
    if len(normal(quote)) < MIN_QUOTE:
        problems.append(f'the quote is shorter than {MIN_QUOTE} characters')
    elif not find(quote, first):
        following = page_text(number + 1)
        if following and find(quote, first.rstrip() + '\n' + following[0]):
            flags.append('the quote goes on to the next page')
            first += '\n' + following[0]
            if second is not None and following[1] is not None:
                second += '\n' + following[1]
        else:
            problems.append(f'the quote is not on page {number}')
    if problems:
        return problems, flags

    if kind != 'truefalse':
        for answer in right:
            _check_answer(answer, quote, problems, flags)
        words = [w for answer in right for w in _words(answer)]
        known = _words(quote)
        if not translated and len(words) > 2 and sum(w in known for w in words) * 2 < len(words):
            flags.append('the right answer uses other words than the quote')
    elif right[0].lower() == 'true':
        _check_answer(stem, quote, problems, flags)

    on_page = set(NUMBER.findall(normal(first)))
    given = {n for o in [*right, *wrong] for n in NUMBER.findall(normal(o))}
    for name, text, known in (('question', stem, on_page),
                              ('explanation', explanation,
                               on_page | given | set(NUMBER.findall(normal(stem))))):
        for n in dict.fromkeys(NUMBER.findall(normal(text))):
            if n not in known:
                flags.append(f'the {name} says {n}, page {number} doesn\'t')

    if second is None:
        flags.append('the page has no text that can be copied, the AI read it from a picture')
    else:
        differ = disagreements(quote, first, second)
        if differ:
            flags.append('the two PDF readers disagree on ' + ' and '.join(differ))
        if re.search(r'[\^_]', _POWER.sub('', normal(quote))):
            flags.append('the quote has raised or lowered characters')
    if re.search(r'[\ufffd\ue000-\uf8ff]|\(cid:', quote):
        flags.append('the quote has characters that the PDF doesn\'t explain')
    return problems, list(dict.fromkeys(flags))


def numbers_missing(text, pages):
    """Numbers of a chapter introduction that its pages don't have."""
    known = set()
    for page in pages:
        known.update(NUMBER.findall(normal(page)))
    return [n for n in dict.fromkeys(NUMBER.findall(normal(text))) if n not in known]
