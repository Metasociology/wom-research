# SPDX-License-Identifier: Apache-2.0
"""Read H15 Table 2 from the two text-bearing journal layouts, without OCR."""
from collections import Counter


class TableError(ValueError):
    """Only page, column and numeric diagnostics, never local paths or interview text."""


PLACES = {'Public park': 'park', 'Park (in high-rise)': 'high',
          'Senior center': 'center', 'Neighborhood street': 'street'}


def digits(t):
    # isdecimal also takes full-width digits, which int() then reads as numbers.
    return t.isascii() and t.isdecimal()


def header(words):
    """Use A → SUM as the column axis and its perpendicular as the row axis.

    One unit is the average activity-column spacing. The continuation page
    shares the first page's column centres and has no second header.
    """
    def unique(label):
        hits = [(x, y) for x, y, t in words if t == label]
        if len(hits) != 1:
            raise TableError(f'p.258: header {label!r} occurs {len(hits)} times, expected 1')
        return hits[0]

    x0, y0 = unique('A')
    x1, y1 = unique('SUM')
    u, v = (x1-x0)/6, (y1-y0)/6
    scale = u*u + v*v
    if not scale:
        raise TableError('p.258: A and SUM headings overlap')

    def project(x, y):
        dx, dy = x-x0, y-y0
        return (dx*u+dy*v)/scale, (dy*u-dx*v)/scale

    columns = {}
    for i, label in enumerate(('A','B','C','D','E','F','SUM')):
        x, y = project(*unique(label))
        if abs(x-i) > .2 or abs(y) > .15:
            raise TableError(f'p.258: header {label!r} outside the A–SUM grid')
        columns[label] = x
    columns['count'] = project(*unique('Participants'))[0]
    columns['place'] = project(*unique('Gathering/interview'))[0]
    # "location" also appears above the gathering-place column.
    left = [project(x,y)[0] for x,y,t in words if t=='location' and
            project(x,y)[0] < columns['count']]
    if (len(left)!=1 or not left[0] < columns['count']-1 < -2
            or columns['place'] < columns['SUM']+2):
        raise TableError('p.258: interview location, participants or gathering column is ambiguous')
    columns['id'] = left[0]
    return project, columns


def extract(pages):
    """Return rows as (location number, place category, participants or None, sum)."""
    if type(pages) is not list or len(pages) != 2:
        raise TableError('both printed pages 258 and 259 are required')
    for page, words in enumerate(pages,258):
        if not words:
            raise TableError(f'p.{page}: no word coordinates; a searchable PDF is required')
        if type(words) is not list or not all(type(w) in (list,tuple) and len(w)==3 and type(w[2]) is str and all(
                type(v) in (int,float) and abs(v)<=1e6 for v in w[:2]) for w in words):
            raise TableError(f'p.{page}: a word needs two coordinates and its text')
    project, col = header(pages[0])
    result = []
    for page, words in enumerate(pages,258):
        grid = [(*project(x,y),t) for x,y,t in words]
        anchors = [(y,int(t)) for x,y,t in grid if digits(t) and abs(x-col['id'])<.2
                   and (page==259 or y>.2)]
        if not anchors:
            raise TableError(f'p.{page}: 0 site rows from {len(words)} words; '
                             'check page orientation and alignment with p.258')
        for y, site in anchors:
            where = f'p.{page} site {site}'
            if site >= 10**9:
                raise TableError(f'{where}: not a site number')
            row = sorted((x,t) for x,r,t in grid if abs(r-y)<.16)

            def cell(label, optional=False):
                tokens = [t for x,t in row if abs(x-col[label])<.2]
                if not tokens and optional:
                    return None
                if len(tokens)!=1 or not digits(tokens[0]):
                    raise TableError(f'{where}: {label} needs one numeric token, found {len(tokens)} token(s)')
                return int(tokens[0])

            n = cell('count',optional=True)
            if n is not None and not 1 <= n <= 50:
                raise TableError(f'{where}: participant count {n} outside 1–50')
            items = [cell(label,optional=True) for label in 'ABCDEF']
            if any(v not in (None,1) for v in items):
                raise TableError(f'{where}: expected 1 or blank in A–F')
            count = sum(v==1 for v in items)
            total = cell('SUM')
            if count != total:
                raise TableError(f'{where}: A–F count {count} disagrees with SUM {total}')
            name = ' '.join(t for x,t in row if abs(x-col['place']) < 1.28)
            if name not in PLACES:
                raise TableError(f'{where}: cannot identify gathering-place label')
            result.append((site,PLACES[name],n,total))
    return sorted(result, key=lambda r:r[0])


def checked(rows):
    whole = lambda x,low,high: type(x) in (int,float) and low<=x<=high and x==int(x)
    if type(rows) is not list or not all(type(r) in (list,tuple) and len(r)==4 and whole(r[0],0,10**9-1) and type(r[1]) is str and
            r[1] in PLACES.values() and (r[2] is None or whole(r[2],1,50)) and whole(r[3],0,6) for r in rows):
        raise ValueError('invalid')
    return [r[0] for r in rows]


def compare(actual, expected):
    ids, saved = checked(actual), checked(expected)
    # 1.0 is the whole number 1. The message below prints it, so it is written as one.
    actual, expected = ([[int(r[0]), r[1], None if r[2] is None else int(r[2]), int(r[3])] for r in rows] for rows in (actual, expected))
    if ids!=sorted(ids) or len(set(saved))!=len(saved):
        raise ValueError('invalid')
    counts = Counter(row[0] for row in actual)
    if counts != Counter(row[0] for row in expected):
        ids = {row[0] for row in expected}
        raise TableError(f'pp.258–259: found {len(actual)}/{len(expected)} sites; '
                         f'missing={sorted(ids-counts.keys())}, unexpected={sorted(counts.keys()-ids)}, '
                         f'duplicate={sorted(k for k,n in counts.items() if n>1)}')
    for source, saved in zip(actual,sorted(expected,key=lambda r:r[0])):
        for label,a,b in zip(('site','place','participants','SUM'),source,saved):
            if a!=b:
                raise TableError(f'site {source[0]}: {label} PDF={a}, sites.json={b}')


def read_pdf(path):
    try:
        import pymupdf as fitz
    except ImportError:
        try:
            import fitz
        except ImportError as exc:
            raise TableError('--pdf requires PyMuPDF; omit --pdf for the offline checks') from exc
    if not path.is_file():
        raise TableError('the supplied PDF is not a readable file')
    try:
        with fitz.open(path) as doc:
            if doc.needs_pass:
                raise TableError('the supplied PDF is locked')
            if not doc.is_pdf or len(doc)!=30:
                raise TableError(f'expected the 30-page H15 article, got {len(doc)} pages')
            pages = []
            for i in (9,10):
                words = doc[i].get_text('words')
                if words and not any(w[4]==str(i+249) for w in words):
                    raise TableError(f'PDF page {i+1}: expected printed page {i+249}')
                pages.append([((x+a)/2,(y+b)/2,t) for x,y,a,b,t,*_ in words])
    except TableError:
        raise
    except (OSError, ValueError, RuntimeError) as exc:
        raise TableError(f'cannot read the PDF ({type(exc).__name__})') from exc
    return extract(pages)
