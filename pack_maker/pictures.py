"""Pictures: parts of a page, covered cells and the review page."""
import html
import io
import shutil

from PIL import Image, ImageChops, ImageDraw, ImageFont

from pdf_text import find, normal

MARGIN = 10  # around a picture, in points
WIDTH = 1600  # of the widest picture in a pack, in pixels


class Problem(Exception):
    """What is wrong with the "picture" of a question."""


def draw_page(pack, number, width=2200):
    """A page as a picture, and a function from PDF boxes to its pixels."""
    page = pack.document[number - 1]
    bitmap = page.render(scale=width / page.get_width())
    place = bitmap.get_posconv(page)
    image = bitmap.to_pil().convert('RGB')

    def pixels(box):
        a, b = place.to_bitmap(box[0], box[1]), place.to_bitmap(box[2], box[3])
        return (min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1]))

    return image, pixels


def _union(boxes):
    return (min(b[0] for b in boxes), min(b[1] for b in boxes),
            max(b[2] for b in boxes), max(b[3] for b in boxes))


def _inside(box, region):
    x, y = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
    return region[0] <= x <= region[2] and region[1] <= y <= region[3]


def _whole_cells(page, region):
    """[region] widened so that it cuts no cell or line, with a margin."""
    cells, last = [], None
    for box in page.boxes:
        if box is None or box[2] <= box[0]:
            continue
        height = box[3] - box[1]
        if last and abs(box[1] - last[1]) < height and -height < box[0] - last[2] < height:
            cells[-1] = _union([cells[-1], box])
        else:
            cells.append(box)
        last = box
    within = [c for c in cells if region[1] <= (c[1] + c[3]) / 2 <= region[3]
              and c[0] < region[2] and c[2] > region[0]]
    region = _union([region, *within])
    margins = [MARGIN] * 4
    for cell in cells:
        if cell in within:
            continue
        gaps = (region[0] - cell[2], region[1] - cell[3], cell[0] - region[2], cell[1] - region[3])
        side = max(range(4), key=gaps.__getitem__)
        if gaps[side] < margins[side]:
            margins[side] = max(1, gaps[side] - 1)
    return (region[0] - margins[0], region[1] - margins[1],
            region[2] + margins[2], region[3] + margins[3])


def _texts(value, key):
    value = [value] if isinstance(value, str) else value
    if not isinstance(value, list) or not value or not all(
            isinstance(v, str) and v.strip() for v in value):
        raise Problem(f'"{key}" must be a text or a list of texts')
    return value


def picture_places(pack, question):
    """(region, covered boxes, flags) of a question's picture.

    The region is in PDF points, or None when "box" gives it in percent.
    """
    picture = question['picture']
    if not isinstance(picture, dict):
        raise Problem('must be an object')
    unknown = set(picture) - {'page', 'around', 'box', 'cover', 'nth'}
    if unknown:
        raise Problem('unknown: ' + ', '.join(sorted(unknown)))
    number = picture.get('page', question['page'])
    if type(number) is not int or pack.page_text(number) is None:
        raise Problem(f'page {number!r} is not a page of this pack')
    if 'box' in picture:
        box = picture['box']
        if not (isinstance(box, list) and len(box) == 4
                and all(type(v) in (int, float) and 0 <= v <= 100 for v in box)
                and box[0] < box[2] and box[1] < box[3]):
            raise Problem('"box" must be [left, top, right, bottom] in percent of the page')
        if 'cover' in picture:
            raise Problem('"cover" needs "around", not "box"')
        return None, [], ['look at the picture']
    page = pack.page(number)
    boxes = []
    for phrase in _texts(picture.get('around'), 'around'):
        places = find(phrase, page.text)
        if len(places) != 1:
            raise Problem(f'"{phrase}" is {len(places) or "not"} '
                          f'{"times " if places else ""}on page {number}. Use a longer '
                          'text that is there once')
        boxes += page.rectangles(*places[0])
    if not boxes:
        raise Problem('the text in "around" has no place on the page')
    region = _whole_cells(page, _union(boxes))
    if 'cover' not in picture:
        return region, [], []

    nth = picture.get('nth')
    covered, phrases = [], _texts(picture['cover'], 'cover')
    for phrase in phrases:
        places = [page.rectangles(*p) for p in find(phrase, page.text)]
        places = [p for p in places if p and all(_inside(b, region) for b in p)]
        if nth is None and len(places) != 1 or nth is not None and not (
                type(nth) is int and 1 <= nth <= len(places)):
            raise Problem(f'"{phrase}" is {len(places)} times in the picture. '
                          'Add "nth": 1 for the first, 2 for the second')
        covered += places[(nth or 1) - 1]
    flags = []
    hidden = normal(' '.join(phrases)).lower()
    answers = question.get('right', [])
    if question.get('type', 'single') != 'truefalse' and not any(
            normal(a).lower() in hidden or hidden in normal(a).lower() for a in answers):
        flags.append('the covered text is not the right answer')
    return region, covered, flags


def _png(image):
    if image.width > WIDTH:
        image = image.resize((WIDTH, round(image.height * WIDTH / image.width)),
                             Image.Resampling.LANCZOS)
    data = io.BytesIO()
    image.save(data, 'PNG', optimize=True)
    return data.getvalue()


def question_pictures(pack, question):
    """The PNG files of a question by column of the pack."""
    region, covered, _ = picture_places(pack, question)
    image, pixels = draw_page(pack, question['picture'].get('page', question['page']))
    if region is None:
        box = question['picture']['box']
        region = (box[0] * image.width / 100, box[1] * image.height / 100,
                  box[2] * image.width / 100, box[3] * image.height / 100)
    else:
        region = pixels(region)
    region = (max(0, round(region[0])), max(0, round(region[1])),
              min(image.width, round(region[2])), min(image.height, round(region[3])))
    full = image.crop(region)
    if not covered:
        return {'image': _png(full)}
    draw = ImageDraw.Draw(image)
    for i, box in enumerate(map(pixels, covered)):
        box = (box[0] - 6, box[1] - 2, box[2] + 6, box[3] + 2)
        draw.rectangle(box, fill='#2f6fde')
        if i == 0:
            draw.text(((box[0] + box[2]) / 2, (box[1] + box[3]) / 2), '?', fill='white',
                      anchor='mm', font=ImageFont.load_default((box[3] - box[1]) * 0.8))
    return {'image': _png(image.crop(region)), 'explanation_image': _png(full)}


def _source(pack, question):
    """The part of the page around the quote, with the quote marked."""
    number = question['page']
    image, pixels = draw_page(pack, number, 1400)
    boxes = []
    if pack.page_text(number)[1] is not None:
        page = pack.page(number)
        places = find(question['quote'], page.text)
        if places:
            boxes = [pixels(b) for b in page.rectangles(*places[0])]
    if not boxes:
        return image
    shade = Image.new('RGB', image.size, 'white')
    draw = ImageDraw.Draw(shade)
    for box in boxes:
        draw.rectangle((box[0] - 4, box[1] - 2, box[2] + 4, box[3] + 2), fill='#ffe45c')
    image = ImageChops.multiply(image, shade)
    area = _union(boxes)
    return image.crop((0, max(0, area[1] - 260), image.width,
                       min(image.height, area[3] + 260)))


_PAGE = """<!doctype html><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Review: {title}</title><style>
:root{{color-scheme:light dark}}
body{{font:16px/1.5 system-ui,sans-serif;max-width:1000px;margin:0 auto;padding:16px 16px 220px}}
article{{border:1px solid #8886;border-radius:12px;padding:16px;margin:20px 0}}
article:has(.no:checked){{border:2px solid #d33}}
img{{max-width:100%;border:1px solid #8886;background:#fff}}
li.right{{font-weight:600}} .flag{{color:#b45309}} small{{opacity:.75}}
footer{{position:fixed;inset:auto 0 0;background:Canvas;border-top:1px solid #8886;padding:12px 16px}}
footer>div{{max-width:1000px;margin:auto}} textarea{{width:100%;height:64px;box-sizing:border-box}}
button{{font:inherit;padding:8px 16px}} input[type=text]{{font:inherit;width:60%}}
</style><h1>{title}</h1>
<p>{count} questions. Compare each right answer with the marked place in the PDF. Is it the
right value for the case that the question asks about? Could a wrong answer also be true?</p>
{items}
<footer><div><textarea id="out" readonly></textarea>
<button id="copy">Copy for the AI</button> <span id="done"></span></div></footer>
<script>
const out=document.getElementById('out');
function update(){{
  const bad=[...document.querySelectorAll('article')].filter(a=>a.querySelector('.no').checked);
  out.value=bad.length?'I reviewed all {count} questions. Reject: '+bad.map(a=>{{
    const why=a.querySelector('.why').value.trim();return a.id+(why?' ('+why+')':'')}}).join(', ')
    +'. I approve the others.':'I reviewed all {count} questions and approve them.';}}
document.addEventListener('input',update);update();
document.getElementById('copy').onclick=()=>{{out.select();document.execCommand('copy');
  document.getElementById('done').textContent='Copied. Paste it into the chat with the AI.';}};
</script>"""


def review_page(pack, results):
    """Writes review/index.html with the questions of [results]."""
    folder = pack.file('review')
    shutil.rmtree(folder, ignore_errors=True)
    folder.mkdir()
    esc, items = html.escape, []
    for result in results:
        question, name = result['question'], result['id']
        _source(pack, question).save(folder / f'{name}.jpg', quality=85)
        pictures = ''
        if question.get('picture'):
            for column, data in question_pictures(pack, question).items():
                if column == 'image':
                    (folder / f'{name}-q.png').write_bytes(data)
                    pictures = f'<p><img src="{name}-q.png" alt="Picture of the question"></p>'
        if question.get('type') == 'truefalse':
            right = question['right'][0].lower()
            options = [(o, o.lower() == right) for o in ('True', 'False')]
        else:
            options = [(o, True) for o in question['right']] + \
                      [(o, False) for o in question['wrong']]
        flags = ''.join(f'<p class="flag">Look closer: {esc(f)}</p>' for f in result['flags'])
        items.append(
            f'<article id="{name}"><small>{name} · {esc(question["chapter"])}</small>'
            f'<h3>{esc(question["question"])}</h3>{pictures}<ul>'
            + ''.join(f'<li{" class=right" if ok else ""}>{esc(o)}{" ✓" if ok else ""}</li>'
                      for o, ok in options)
            + f'</ul><p>{esc(question["explanation"])}</p>{flags}'
            f'<p><small>PDF page {question["page"]}</small><br>'
            f'<img loading="lazy" src="{name}.jpg" alt="The place in the PDF"></p>'
            f'<label><input type="checkbox" class="no"> Reject</label> '
            f'<input type="text" class="why" placeholder="Why? (optional)"></article>')
    target = folder / 'index.html'
    target.write_text(_PAGE.format(title=esc(pack.job['title']), count=len(results),
                                   items='\n'.join(items)), 'utf-8')
    return target
