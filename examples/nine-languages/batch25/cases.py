"""Batch 25, fourteen comparisons from the health studies. A request is [operation, parameters].

Targets come from fractions of the printed decimals, sets and enumeration, not from the formulas of the tested programs."""
import csv, random
from itertools import product
from common import *

O = INPUT / "references/health-networks/contrasts"
LEVELS = {"H01": ["marks"], "H03": ["deficit", "family"], "H07": ["means", "lost"], "H10": ["dimensions"], "H13": ["single", "pairs"], "H15": ["sites", "figure", "people", "layout", "agree"], "H16": ["visits"],
          "H22": ["domains", "tally", "groups"], "H24": ["age", "facets"], "H26": ["comparison", "labels", "direction"], "H27": ["care"], "H28": ["margin"], "H29": ["printed", "strata", "risk_gap", "rest"], "H30": ["classes"]}
IDS = {"2/contrast." + g for g in LEVELS}
HOME = {k: "2/contrast." + g for g, ks in LEVELS.items() for k in ks}
OPS, FOR = {}, {}


def op(name, *ts):
    def add(f): FOR[name], OPS[name] = Row(*ts), f; return f
    return add


class Calls(T):
    """The operation decides which parameters are allowed."""
    def __init__(self, home): self.names = [k for k in FOR if HOME[k] == home]; self.first = Enum(*self.names)
    def pick(self, a): return Row(self.first, FOR[a[0]] if type(a) is list and a and type(a[0]) is str and a[0] in self.names else Row())
    def ok(self, v): return self.pick(v).ok(v)
    def swaps(self, v): return self.pick(v).swaps(v)
    def walk(self, v): return self.pick(v).walk(v)


class Loose(T):
    """A parameter for which every value has an answer. Values outside t give null."""
    def __init__(self, t): self.t = t
    def ok(self, v): return True
    def swaps(self, v): return self.t.swaps(v)
    def walk(self, v): return self.t.walk(v) if self.t.ok(v) else []


class Range(Count):
    """Whole numbers that may be negative."""
    def ok(self, v): return type(v) in (int, float) and self.lo <= v <= self.hi and v == int(v)


class Decimals(Real):
    """A number that is printed with at most k decimals."""
    def __init__(self, k, top=1e6): super().__init__(-top, top); self.k = k
    def ok(self, v): return super().ok(v) and (w(v) * 10**self.k).denominator == 1
    def swaps(self, v): return super().swaps(v) + [10.0**-self.k, 5 * 10.0**-(self.k + 1), .1 + .2]


class Text(T):
    def ok(self, v): return type(v) is str
    def swaps(self, v): return [None, 7, True, "", v + " "]


class Map(T):
    """An object with free keys."""
    def __init__(self, t, key=lambda k: k != "", near=()): self.t, self.key, self.near = t, key, near
    def ok(self, v): return type(v) is dict and all(map(self.key, v)) and all(map(self.t.ok, v.values()))
    def swaps(self, v): k = next(iter(v)); return [None, [], "x", {}, {a: b for a, b in v.items() if a != k}, {**v, "": v[k]}, *[{**v, a: v[k]} for a in self.near]]
    def walk(self, v): return [(k, self.t) for k in list(v)[:2]]


w = lambda x: Q(repr(x))       # the printed decimal
F = lambda x: float(x)
code = lambda lo, hi: Range(hi, lo)
STARS = Enum("", "*", "**", "***")
def tidy(v): return [int(x) if type(x) is float else x for x in v]
def half_up(x): return (2 * x.numerator + x.denominator) // (2 * x.denominator)
def strict(t, v): return t.ok(v)


# ---- marks beside estimates
@op("marks", Row(*[Row(Real(), STARS)] * 4))
def _(rows):
    size, *deep = [(w(x), len(m)) for x, m in rows]; up = [x > 0 < m for x, m in deep]
    return [size[1] > 0, *up, None, {"1a": True, "1b": False} if up[0] and up[1] else {"1a": None, "1b": None}]


@op("deficit", Row(*[Decimals(5)] * 6))
def _(v): a, b, c, d, e, f = map(w, v); return [max(a, b) < 0 < c, F(c + d), e < 0, f > 0]


@op("family", Row(WHOLE, WHOLE))
def _(v): return int(v[1]) - int(v[0])


@op("means", Row(*[Decimals(6)] * 4))
def _(v): a, b, c, d = map(w, v); x, y = b - a, d - c; return [F(x), F(y), y * y > x * x]


@op("lost", Row(Count(10**7), Real(0, 100), Real(0, 100)))
def _(v): return [int(v[0]), F(v[1]), F(v[2]), None]


@op("dimensions", Row(WHOLE, WHOLE, WHOLE, Real(-1e9, 1e9), Real(-1e9, 1e9)))
def _(v):
    *n, p, q = v; n = tidy(n)
    return [sum(n), q < 0 < p, all(-1 < x < 1 for x in (p, q)), None, "PRQ NRQ shared_activities".split() if n == [5, 3, 5] else None]


UNIT = Enum("IRR", "B")
@op("single", Loose(Row(Real(), STARS)), Loose(UNIT))
def _(pair, unit):
    if not (strict(Row(Real(), STARS), pair) and strict(UNIT, unit)) or unit == "IRR" and pair[0] <= 0: return None
    d = w(pair[0]) - (unit == "IRR"); return [unit, F(pair[0]), pair[1], ["equal", "above", "below"][(d > 0) - (d < 0)], None]


def model_key(k): return k[:2] in ("M/", "F/") and k[2:].rsplit("/", 1)[-1] in ("IRR", "B")
@op("pairs", Map(Row(Real(), STARS), model_key, ("M/x", "m/B", "M/a/irr", "F/new/B", "M/new/B")))
def _(t):
    inside(all(x > 0 for k, (x, _) in t.items() if k.endswith("IRR"))); men, women = ({k[2:]: v[1] for k, v in t.items() if k[0] == s} for s in "MF"); inside(set(men) <= set(women))
    return {k: [men[k], women[k], None] for k in men}


# ---- H15, sites
PLACE, JOIN = Enum("street", "park", "high", "center"), Flag()
SITES, TOTAL = List(Row(code(1, 26), PLACE, Opt(code(1, 50)), code(0, 6)), 1), Opt(code(1, 50))


def by_site(rows, join, total):
    inside(distinct([r[0] for r in rows])); rows = [("high" if join and p == "center" else p, *tidy([n, k])) for _, p, n, k in rows]; park = [n for p, n, _ in rows if p == "park"]
    if total is not None: known = sum(n for n in park if n); inside(park and total >= known + park.count(None) and (None in park or total == known))
    # Preserve the published JSON field order regardless of Python's randomized set iteration.
    order = ("park", "center", "street", "high")
    present = {r[0] for r in rows}
    return {p: ([k for q, _, k in rows if q == p], [n for q, n, _ in rows if q == p])
            for p in order if p in present}


def sites(rows, join, total):
    out = {}
    for p, (k, n) in by_site(rows, join, total).items():
        people = int(total) if p == "park" and total is not None else None if None in n else sum(n)
        out[p] = [len(k), sum(k), Q(sum(k), len(k)), len([x for x in k if x > 2]), sum(filter(None, n)), n.count(None), None if people is None else Q(people, len(k))]
    return out


@op("sites", SITES, JOIN, TOTAL)
def _(*a): return {p: [F(x) if type(x) is Q else x for x in v] for p, v in sites(*a).items()}


@op("figure", SITES, JOIN, TOTAL)
def _(*a): return {p: [half_up(v[2] * 100) / 100, None if v[6] is None else half_up(v[6] * 10) / 10] for p, v in sites(*a).items()}


@op("people", SITES, TOTAL)
def _(rows, total):
    t = by_site(rows, True, total)
    if total is not None: inside(t["park"][1].count(None) == 1); k, n = t["park"]; t["park"] = k, [int(total) - sum(filter(None, n)) if x is None else x for x in n]
    return {p: [None, None] if None in n else [sum(a * b for a, b in zip(k, n)), sum(n)] for p, (k, n) in t.items()}


# Words of two printed pages with their positions. One unit is the mean distance between the columns A to SUM.
WORDS = List(Row(Real(-1e6, 1e6), Real(-1e6, 1e6), Text()))
PLACES = {"Public park": "park", "Park (in high-rise)": "high", "Senior center": "center", "Neighborhood street": "street"}
def digits(t): return int(t) if t and all(c in "0123456789" for c in t) else None
def below(a, b): assert abs(a - b) > 1e-9 or a == b == 0, (float(a), float(b)); return a < b       # no case sits on a limit


@op("layout", Row(WORDS, WORDS))
def _(pages):
    inside(pages[0] and pages[1]); pages = [[(complex_(x, y), t) for x, y, t in p] for p in pages]; first = pages[0]
    head = {}
    for t in ("A", "B", "C", "D", "E", "F", "SUM", "Participants", "Gathering/interview"): hit = [z for z, u in first if u == t]; inside(len(hit) == 1); head[t] = hit[0]
    zero, unit = head["A"], tuple((a - b) / 6 for a, b in zip(head["SUM"], head["A"])); size = unit[0]**2 + unit[1]**2; inside(size)
    def turn(z): p, q = z[0] - zero[0], z[1] - zero[1]; return (p * unit[0] + q * unit[1]) / size, (q * unit[0] - p * unit[1]) / size       # z divided by the unit, as complex numbers
    col = {t: turn(z) for t, z in head.items()}
    for i, t in enumerate(("A", "B", "C", "D", "E", "F", "SUM")): inside(below(abs(col[t][0] - i), Q(1, 5)) and below(abs(col[t][1]), Q(3, 20)))
    count, place = col["Participants"][0], col["Gathering/interview"][0]; left = [turn(z)[0] for z, t in first if t == "location"]; left = [x for x in left if below(x, count)]
    inside(len(left) == 1 and below(left[0], count - 1) and below(count, -1) and below(col["SUM"][0] + 2, place)); found = []
    for later, page in enumerate(pages):
        grid = [(*turn(z), t) for z, t in page]; anchors = [(y, digits(t)) for x, y, t in grid if digits(t) is not None and below(abs(x - left[0]), Q(1, 5)) and (later or below(Q(1, 5), y))]; inside(anchors)
        for y0, site in anchors:
            inside(site < 10**9); row = [(x, t) for x, y, t in grid if below(abs(y - y0), Q(4, 25))]
            def cell(at, empty=True):
                t = [t for x, t in row if below(abs(x - at), Q(1, 5))]
                if not t and empty: return None
                inside(len(t) == 1 and digits(t[0]) is not None); return digits(t[0])
            n, marks, total = cell(count), [cell(col[c][0]) for c in "ABCDEF"], cell(col["SUM"][0], False)
            inside((n is None or 1 <= n <= 50) and set(marks) <= {None, 1} and marks.count(1) == total); name = sorted((x, t) for x, t in row if below(abs(x - place), Q(32, 25)))
            assert all(below(a[0], b[0]) for a, b in zip(name, name[1:])); name = " ".join(t for _, t in name); inside(name in PLACES); found.append([site, PLACES[name], n, total])
    return [r for s in sorted({r[0] for r in found}) for r in found if r[0] == s]
def complex_(x, y): return w(x), w(y)


READ = List(Row(Count(10**9 - 1), PLACE, Opt(code(1, 50)), code(0, 6)))
@op("agree", READ, READ)
def _(a, b):
    a, b = ([tidy(r) for r in x] for x in (a, b)); i, j = ([r[0] for r in x] for x in (a, b)); inside(distinct(j) and i == sorted(i))
    if i != sorted(j): return ["sites", len(i), len(j), sorted(set(j) - set(i)), sorted(set(i) - set(j)), [k for k in sorted(set(i)) if i.count(k) > 1]]
    both = {r[0]: r for r in b}
    return next((["cell", r[0], name, x, y] for r in a for name, x, y in zip(("site", "place", "participants", "SUM"), r, both[r[0]]) if x != y), None)


# ---- signs and marks again
@op("visits", Row(Real(), STARS, Enum("2weeks", "12months")))
def _(v): return [v[0] < 0, "*" in v[1], v[2]]


FIVE, ANSWER = Row(*[Row(Real(), Enum("", "+", "*", "**", "***"))] * 5), Flag()
def signs(rows, more): s = {(x > 0) - (x < 0) for x, m in rows if m not in ("", *["+"][more:])}; return [-1 in s, 1 in s]


@op("domains", Loose(FIVE), Loose(Flag()))
def _(rows, more): return signs(rows, more) if strict(FIVE, rows) and type(more) is bool else None


@op("tally", Map(ANSWER))
def _(t): return [list(t.values()).count(x) for x in (True, False)]


@op("groups", Map(FIVE), Map(ANSWER))
def _(rows, answers): return {k: [signs(v, False), signs(v, True), dict(answers).get(k)] for k, v in rows.items()}


@op("age", *[Enum("lower", "higher")] * 2)
def _(a, b): return [len({a, b}) == 2, None]


@op("facets", Map(List(Row(NAME, Real(), STARS))))
def _(t): return {k: [n for n, _, m in keyed(v) if m != ""] for k, v in t.items()}


# ---- H26 in ten-thousandths of the coefficients
RETIRED = {("main_FE", "nonretired"): (0, 0, 0), ("main_FE", "not_retired"): (0, 0, 0), ("main_FE", "retired"): (1457, 4622, 1525), ("restricted_three", "worker"): (0, 0, 0), ("restricted_three", "retired"): (1515, 3513, 1418), ("restricted_three", "seeker"): (1063, 9380, 1501)}


@op("comparison", Loose(Enum("main_FE", "restricted_three")), *[Loose(Enum("retired", "nonretired", "not_retired", "worker", "seeker"))] * 2)
def _(model, a, b):
    if not all(type(x) is str for x in (model, a, b)) or not {(model, a), (model, b)} <= set(RETIRED): return None
    return [F(Q(x - y, 10**4)) for x, y in zip(RETIRED[model, a], RETIRED[model, b])]


@op("labels", Row(*[Real()] * 3))
def _(v): return [["exercise_not_up", "exercise_up"][v[0] > 0], ["depression_not_up", "depression_up"][v[1] > 0], ["unchanged", "health_worse", "health_better"][(v[2] > 0) - (v[2] < 0)]]


@op("direction", Real(-1e9, 1e9), Real(-1e9, 1e9), Real(-1e9, 1e9))
def _(b, good, bad): inside(good != bad); return "unchanged" if b == 0 else "health_worse" if (b > 0) is (bad > good) else "health_better"


HOURS = Row(Real(0, 168), Real(0, 168))
@op("care", HOURS, HOURS)
def _(before, after):
    (f, m), (g, n) = (map(w, x) for x in (before, after)); part = lambda x, y: F(x / y) if y else None
    return dict(gap=[F(m - f), F(n - g)], change=[F(g - f), F(n - m)], growth=[part(g - f, f), part(n - m, m)], ratio=[part(m, f), part(n, g)])


GAPS = List(Row(*[code(-1000, 1000)] * 4), 1, 2)
@op("margin", Loose(GAPS))
def _(rows):
    if not strict(GAPS, rows): return None
    for a, b, c, d in rows:
        # The least and the largest of the four averages that these gaps imply must fit a scale of ten points.
        at = [0, a, c, c + b]
        if b - a != d - c or max(x - y for x in at for y in at) > 1000: return None
    m = [Q(int(sum(x)), len(rows)) for x in zip(*rows)]; a, b, c, d = map(abs, m); each = [x - y for x in (a, b) for y in (c, d)]
    return [[F(x) for x in m], F(sum(each) / 4), min(each) > 0]


SCORE = Opt(code(1, 5))
@op("printed", *[Loose(Opt(Flag()))] * 2, *[Loose(SCORE)] * 2)
def _(rested, blocked, x, y):
    if not all(v is None or type(v) is bool for v in (rested, blocked)) or not (strict(SCORE, x) and strict(SCORE, y)): return None
    k = None if None in (x, y) else [x in (1, 2, 3), y in (1, 2, 3)].count(True)
    return [k, {(0, False): "risk", (1, False): "border", (2, False): "insufficient"}.get((k, rested)) if rested is False and blocked is True else "rested" if rested else None]


TENTHS = Row(code(0, 100), code(0, 100))
@op("strata", Loose(TENTHS), Loose(TENTHS), Loose(code(0, 100)))
def _(low, high, mean):
    if not (strict(TENTHS, low) and strict(TENTHS, high) and strict(code(0, 100), mean)): return None
    (a, b), (c, d), m = tidy(low), tidy(high), int(mean); return [a - m, d - m, d - a, c - a, d - b]


SHARES = Row(code(0, 1000), code(0, 1000))
@op("risk_gap", Loose(SHARES))
def _(v): return int(v[0]) - int(v[1]) if strict(SHARES, v) else None


@op("rest", Row(*[Row(WHOLE, WHOLE, WHOLE)] * 2))
def _(t): n = [sum(tidy(t[0])), *tidy(t[1])]; inside(sum(n)); return [*n, *[half_up(Q(1000 * x, sum(n))) for x in n]]


CLASS = Row(Real(1, 5), Real(), STARS, NAME, NAME, Count(lo=1))
@op("classes", Loose(CLASS), Loose(CLASS))
def _(a, b):
    if not (strict(CLASS, a) and strict(CLASS, b)) or a[3:] != b[3:]: return None
    inside(Decimals(8).ok(a[1]) and Decimals(8).ok(b[1])); return [a[0] < b[0] and a[1] < b[1], a[2] != "", b[2] != "", F(w(a[1]) - w(b[1])), None]


CONTRACT = {i: Calls(i) for i in IDS}
ORACLE = guard(CONTRACT, {i: lambda a: OPS[a[0]](*a[1]) for i in IDS})
K = lambda name, case, *p, src="made here": (HOME[name], f"{name}: {case}", src, [name, list(p)])


# ---- earlier cases
SAVED = json.loads((O / "models/results.json").read_text("utf8")); IN, OUT = SAVED["inputs"], SAVED["outputs"]
ROWS = json.loads((O / "primary/sites.json").read_text("utf8")); REST = json.loads((O / "trends/rest.json").read_text("utf8"))
GAP = [[int(x) for x in list(r.values())[-4:]] for r in csv.DictReader((O / "trends/gaps.tsv").read_text("utf8").splitlines(), delimiter="\t")]
HEAD = [(-8, 0, "location"), (-6, 0, "Participants"), (10, 0, "Gathering/interview"), (10, -.5, "location"), (6, 0, "SUM"), *[(i, 0, t) for i, t in enumerate("ABCDEF")]]
LEFT = [(-8, .5, "9"), (0, .51, "1"), (6, .5, "1"), (9.5, .5, "Public"), (10.5, .5, "park")]
RIGHT = [(-8, -2, "3"), (-6, -2, "4"), (0, -2, "1"), (5, -2, "1"), (6, -2, "2"), (9.6, -2, "Neighborhood"), (11, -2, "street")]
TWO = [[3, "street", 4, 2], [9, "park", None, 1]]
def turned(a, b, *pages): return [[[17 + a * x - b * y, 41 + b * x + a * y, t] for x, y, t in reversed(p)] for p in pages]
def plain(*pages): return [[list(z) for z in p] for p in pages]
BAD = [([], RIGHT), (HEAD[:-1] + LEFT, RIGHT), (HEAD + LEFT, RIGHT[1:]), (HEAD + LEFT, RIGHT + [RIGHT[1]]), (HEAD + LEFT, RIGHT[:3] + RIGHT[4:]), (HEAD + LEFT, RIGHT[:4] + RIGHT[5:]), (HEAD + LEFT, RIGHT[:-1]), (HEAD + LEFT, RIGHT[:1] + [(-6, -2, "0")] + RIGHT[2:])]
OTHER = [HEAD + LEFT + [LEFT[0]], HEAD + LEFT + [(-6, .5, "1")]]       # read without an error, then different from the saved rows


def early():
    """Requests of the original checks with the answers that those checks demand."""
    yield "marks", [IN["H01"]], OUT["H01"]; yield "family", [IN["H03"]["family"]], OUT["H03"][-1]; yield "lost", [IN["H07"]["lost"]], OUT["H07"][-1]; yield "dimensions", [IN["H10"]], OUT["H10"]
    for a, z in zip(IN["H03"]["groups"], OUT["H03"]): yield "deficit", [a], z
    for a, z in zip(IN["H07"]["means"], OUT["H07"]): yield "means", [a], z
    for k, a in IN["H13"].items(): yield "single", [a, k.split("/")[-1]], OUT["H13"][k]
    yield "pairs", [IN["H13"]], OUT["H13_pairs"]
    for k, a in IN["H16"].items(): yield "visits", [a], OUT["H16"][k]
    d = IN["H22"]; yield "tally", [d["printed"]], OUT["H22"][:2]; yield "groups", [d["data"], d["printed"]], OUT["H22"][2]
    for k, a in d["data"].items(): yield "domains", [a, False], OUT["H22"][2][k][0]; yield "domains", [a, True], OUT["H22"][2][k][1]
    d = IN["H24"]; yield "age", [d["predicted"], d["observed"]], OUT["H24"][:2]; yield "facets", [d["facets"]], OUT["H24"][2]
    for a, z in zip(IN["H30"], OUT["H30"]): yield "classes", a, z
    a, b = IN["H30"][0]
    yield from [("single", [[0, "*"], "IRR"], None), ("single", [[.8, ""], "IRR"], ["IRR", .8, "", "below", None]), ("single", [[.8, ""], "B"], ["B", .8, "", "above", None]), ("domains", [[[1, ""]] * 4, False], None), ("domains", [[[-1, "+"], [1, "*"]] + [[0, ""]] * 3, False], [False, True]),
                ("classes", [a, b[:3] + ["other", *b[4:]]], None), ("classes", [a, b[:-1] + [1]], None), ("classes", [a, IN["H30"][1][1]], None)]
    raw = {"street": [10, 39, 3.9, 8, 27, 0, 2.7], "park": [11, 23, 23 / 11, 3, 14, 1, None], "high": [4, 8, 2, 1, 5, 0, 1.25], "center": [1, 3, 3, 1, 3, 0, 3]}; joined = {k: v for k, v in raw.items() if k != "center"} | {"park": [11, 23, 23 / 11, 3, 14, 1, 15 / 11], "high": [5, 11, 2.2, 2, 8, 0, 1.6]}
    yield from [("sites", [ROWS, False, None], raw), ("sites", [ROWS[::-1], True, 15], joined), ("sites", [ROWS, True, 14], "invalid"), ("sites", [ROWS + [ROWS[0]], True, 15], "invalid"), ("sites", [[[9, "park", 0, 1]], False, None], "invalid"),
                ("sites", [[[1.0, "street", 4, 1], [2, "street", 1.0, 5.0]], False, None], {"street": [2, 6, 3, 1, 5, 0, 2.5]}), ("sites", [[[1, "park", 1, 7]], False, None], "invalid"), ("sites", [[r for r in ROWS if r[0] in (19, 23)], True, None], {"high": [2, 5, 2.5, 1, 2, 0, 1]}),
                ("figure", [ROWS, True, 15], {"street": [3.9, 2.7], "park": [2.09, 1.4], "high": [2.2, 1.6]}), ("people", [ROWS, 15], {"street": [112, 27], "park": [32, 15], "high": [19, 8]}),
                ("care", [[3, 18], [6, 23]], {"gap": [15, 17], "growth": [1, 5 / 18], "ratio": [6, 23 / 6], "change": [3, 5]}), ("care", [[0, 0], [2, 1]], {"gap": [0, -1], "growth": [None, None], "ratio": [None, .5], "change": [2, 1]}), ("care", [[3, 18], [4, -1]], "invalid"), ("care", [[3, 18], [4, None]], "invalid")]
    for a, b in ((1, 0), (0, -.25), (0, .5), (-2, 0)): yield "layout", [turned(a, b, HEAD + LEFT, RIGHT)], TWO
    for p in BAD: yield "layout", [plain(*p)], "invalid"
    yield "agree", [TWO, TWO], None; yield "agree", [[TWO[0], [9, "park", 1, 1]], TWO], ["cell", 9, "participants", 1, None]; yield "agree", [[[3, "street", None, 2], TWO[1]], TWO], ["cell", 3, "participants", None, 4]; yield "agree", [TWO + [TWO[1]], TWO], ["sites", 3, 2, [], [], [9]]
    m = [.1457, .4622, .1525]; yield "comparison", ["main_FE", "retired", "not_retired"], m; yield "comparison", ["main_FE", "seeker", "nonretired"], None; yield "comparison", ["main_FE", None, "retired"], None; yield "comparison", ["restricted_three", "seeker", "retired"], [-.0452, .5867, .0083]
    yield "labels", [m], ["exercise_up", "depression_up", "health_worse"]
    yield from [("direction", [.1525, 1, 5], "health_worse"), ("direction", [-.1525, 1, 5], "health_better"), ("direction", [.1525, 5, 1], "health_better"), ("direction", [0, 1, 5], "unchanged")]
    yield "rest", [REST["by_capacity"]], [355, 690, 264, 191, *REST["by_group_tenths"]]; yield "risk_gap", [REST["low_high_risk_tenths"]], 185
    yield "strata", REST["by_outcome_tenths"]["happiness"], [-5, 0, 5, 23, 23]; yield "strata", REST["by_outcome_tenths"]["satisfaction"], [-5, 3, 8, 25, 28]; yield "strata", [[70, 60], [68, 50], 65], [5, -15, -20, -2, -10]
    for i in range(0, 30, 6):       # printed means of the three indicators of satisfaction
        if not i:
            for j, z in zip((0, 2, 4), ([22, 23.5, 3, 4.5], [97, 56.5, 42, 1.5], [81.5, 45, 38, 1.5])): a, b, c, d = map(abs, z); yield "margin", [GAP[j:j + 2]], [z, (a + b - c - d) / 2, True]
    yield "margin", [[[5, 5, 10, 10]]], [[5, 5, 10, 10], -5, False]; yield "margin", [[[5, 5, 0, 0], [-5, -5, 0, 0]]], [[0, 0, 0, 0], 0, False]
    for a in (None, [], [[1, 2, 3]], [[1, 2, 3, 3]], [[0, 0, None, None]], [[0, 0, True, True]], [[1, 1, 1000, 1000]], [[0, 0, 0, 0]] * 3): yield "margin", [a], None
    for v in (0, 6, 2.5, True, "3"): yield "printed", [False, True, v, 1], None
    yield "printed", [1, True, 3, 3], None
    for a in ([1, None], [-1, 1], [1, 2, 3], [True, 1], [1001, 1]): yield "risk_gap", [a], None; yield "strata", [a, [20, 30], 50], None


def published(): return {(HOME[k], dump([k, a])): dict(s="reject") if z == "invalid" else dict(s="ok", v=z) for k, a, z in early()}


def pages_of(rng, rows, a, b, wobble=.05):
    """Prints rows on two pages, turned and moved."""
    I = rng.randint; shake = lambda: round(rng.uniform(-wobble, wobble), 3); at = {i: i + shake() for i in range(1, 6)} | {0: 0, 6: 6}; words = [[(-8, 0, "location"), (-6, .3, "Participants"), (10, .1, "Gathering/interview"), (10, -.5, "location"), *[(at[i], 0, t) for i, t in enumerate(["A", "B", "C", "D", "E", "F", "SUM"])], (-7, -1, "Table"), (-6.5, -1, "2")], []]; cut = I(1, len(rows) - 1); label = {v: k for k, v in PLACES.items()}
    for i, (site, place, n, k) in enumerate(rows):
        y = 1 + i if i < cut else i - cut - 2; page = words[i >= cut]; put_ = lambda x, t: page.append((x + shake(), y + shake(), t)); put_(-8, str(site))
        if n is not None: put_(-6, str(n))
        for c in rng.sample(range(6), k): put_(at[c], "1")
        put_(6, str(k)); parts = label[place].split(" "); [put_(10 + (j - (len(parts) - 1) / 2) * .8, t) for j, t in enumerate(parts)]
    for p in words: rng.shuffle(p)
    return [[[round(300 + a * x - b * y, 4), round(200 + b * x + a * y, 4), t] for x, y, t in p] for p in words]


def cases():
    rng = random.Random(25); r, I = rng.random, rng.randint; dec = lambda lo, hi, d=2: round(rng.uniform(lo, hi), d); star = lambda *more: rng.choice(["", "*", "**", "***", *more])
    for k, a, _ in early(): yield K(k, "checked before", *a, src="earlier checks")
    for g in GAP: yield K("margin", "checked before", [g], src="earlier checks")
    for i in range(0, 30, 2): yield K("margin", "checked before, two groups", GAP[i:i + 2], src="earlier checks")
    for a in product([True, False, None], [True, False, None], *[[1, 2, 3, 4, 5, None]] * 2): yield K("printed", "checked before", *a, src="earlier checks")
    for m, g, b in product(("main_FE", "restricted_three"), *[("retired", "nonretired", "not_retired", "worker", "seeker")] * 2): yield K("comparison", "checked before", m, g, b, src="earlier checks")
    old = lambda name, *p: K(name, "checked before", *p, src="earlier checks")
    for a in ([ROWS, True, None], [ROWS, False, 15], [ROWS + [ROWS[0]], False, None], [[[1, "park", None, 1]], False, None]): yield old("sites", *a)
    for a in ([[2, 0], [0, 0]], [[5, 5], [4, 7]], [[3, None], [5, 4]], [[2, 3], [-1, 2]], [[5, 5], [0, 4]]): yield old("care", *a)
    yield old("margin", [[900] * 4]); yield old("margin", [[0, 0, 0, 1]]); yield old("printed", True, False, 0, 3); yield old("rest", [[333, 19, 0], [690, 264, 191]]); yield old("rest", [[333, 19, None], [690, 264, 191]]); yield old("strata", [1, 5], [4, 20], None)
    for p in OTHER: yield old("layout", plain(p, RIGHT))
    yield old("layout", plain(HEAD + LEFT, RIGHT[:1] + RIGHT[2:]))
    H = IN; first = dict(marks=[H["H01"]], deficit=[H["H03"]["groups"][0]], family=[[65, 73]], means=[H["H07"]["means"][0]], lost=[H["H07"]["lost"]], dimensions=[H["H10"]], single=[[1.516, "***"], "IRR"], pairs=[{k: H["H13"][k] for k in ("M/in/within/IRR", "F/in/within/IRR", "M/in/within/B", "F/in/within/B")}],
        sites=[ROWS[7:11], False, 5], figure=[ROWS[7:11], True, 5], people=[ROWS[7:11], 5], layout=[plain(HEAD + LEFT, RIGHT)], agree=[TWO, TWO], visits=[[-.488, "**", "12months"]], domains=[H["H22"]["data"]["no/grandchild_no_child"], True], tally=[{"a": True, "b": False}], groups=[{k: v for k, v in list(H["H22"]["data"].items())[:2]}, {"yes/child": True, "x": False}],
        age=["lower", "higher"], facets=[{"a": H["H24"]["facets"]["60plus/depressive_symptoms"], "b": []}], comparison=["restricted_three", "seeker", "retired"], labels=[[.1457, .4622, .1525]], direction=[.1525, 1, 5], care=[[3, 18], [6, 23]], margin=[GAP[:2]], printed=[False, True, 3, 4], strata=[[57, 39], [80, 62], 62], risk_gap=[[231, 46]], rest=[REST["by_capacity"]], classes=H["H30"][0])
    assert set(first) == set(FOR)
    for name, a in first.items():
        for case, p in probes([name, a], CONTRACT[HOME[name]]): yield HOME[name], f"{name}: {case}", "probe", p
    # signs and marks
    for x, m in product((0, -0.0, 1e-9, -1e-9, 2), ("", "*")): yield K("marks", "around zero", [[-1, m], [x, m], [1, "*"], [x, "***"]]); yield K("marks", "around zero", [[0, ""], [1, "*"], [x, m], [0, "*"]])
    for _ in range(25): yield K("marks", "random", [[dec(-1, 1), star()] for _ in "abcd"])
    for i in range(6):
        for x in (0, 1e-5, -1e-5): v = [-1, -1, 1, -1, -1, 1]; v[i] = x; yield K("deficit", "around zero", v)
    for a in ([-1, -1, .1, .2, 0, 0], [-1, -1, .3, -.3, 0, 0], [-1, -1, .1, .7, 1, 1], [-1, -1, 1.1, 2.2, 0, 0], [-1, -1, .00001, .00002, 0, 0], [-1e6, -1e6, 999999.99999, -1e6, -1e6, 1e6], [0, 0, 1e6, 1e6, 0, 0], [0, 0, 123456.78901, -.00001, 0, 0]): yield K("deficit", "decimals", a)
    for d in (2, 5): yield from (K("deficit", "random", [dec(-2, 2, d) for _ in range(6)]) for _ in range(15))
    for a in ([0, 0], [73, 65], [10**6, 0], [0, 10**6], [65.0, 73.0]): yield K("family", str(a), a)
    # equal changes that binary fractions tell apart
    for a in ([.1, .2, .2, .3], [.2, .3, .1, .2], [.3, .2, .1, .2], [3.32, 3.29, 2.84, 2.87], [2.84, 2.87, 3.32, 3.29], [7.07, 7.02, 6.36, 6.31], [6.36, 6.31, 7.07, 7.02], [0, 0, 0, 0], [1e6, -1e6, 1e6, -1e6], [.000001, .000002, 999999.999998, 999999.999999], [999999.999998, 999999.999999, .000001, .000002], [5, 5, 5, 5.000001], [-1, -.9, -.9, -1]): yield K("means", "equal or nearly equal changes", a)
    for _ in range(40): a, c, x = dec(0, 10), dec(0, 10), dec(-1, 1); yield K("means", "the same change twice", [a, round(a + x, 2), c, round(c + rng.choice([-1, 1]) * x, 2)])
    for d in (2, 6): yield from (K("means", "random", [dec(0, 10, d) for _ in range(4)]) for _ in range(12))
    for a in ([0, 0, 0], [10**7, 100, 100], [3193.0, 17, 15.0], [1, .1, 99.999]): yield K("lost", str(a), a)
    for a in ([5, 3, 5, 0, -1], [5, 3, 5, .1, 0], [5, 3, 5, 1, -1], [5, 3, 5, .999, -1], [5, 3, 5, 1, -.5], [5, 5, 3, .4, -.2], [5.0, 3.0, 5.0, .4, -.2], [0, 0, 0, -.1, .1], [3, 5, 5, 1e9, -1e9], [10**6] * 3 + [.1, .1], [5, 3, 5, -.4, -.2]): yield K("dimensions", str(a), a)
    for x, u in product((1, 1.0, .9999999999999999, 1.0000000000000002, 0, -0.0, -1, 1e-300, -1e-300, 1e299), ("IRR", "B")): yield K("single", "around one and zero", [x, "*"], u)
    for a in ([[1, "****"], "B"], [[1, "+"], "B"], [["1", ""], "B"], [[1, ""], "irr"], [[1], "B"], [[1, "", None], "B"], [None, "B"], [{"0": 1, "1": ""}, "B"], ["1*", "B"], [[1, ""], None], [[1, ""], ["B"]], [[1, 0], "B"], [[1, None], "B"], [[1, ["*"]], "B"], [[True, "*"], "B"]): yield K("single", "another shape", *a)
    for _ in range(10): yield K("single", "random", [dec(-2, 3, 3), star()], rng.choice(["IRR", "B"]))
    row = lambda: [dec(.01, 3, 3), star()]
    for t in ({"M/B": [0, ""], "F/B": [1, "*"]}, {"M/a//B": [0, ""], "F/a//B": [1, "*"]}, {"M/IRR": [1, "**"], "F/IRR": [1, ""]}, {"M/IRR": [0, "**"], "F/IRR": [1, ""]}, {"F/x/IRR": [-1, ""]}, {"F/x/IRR": [1, ""]}, {"M/x/IRR": [1, ""]}, {"M/__proto__/B": row(), "F/__proto__/B": row()}, {"M/\u00e9/B": row(), "F/e\u0301/B": row()}, {"M/\u00e9 \"q\" \\ '/B": row(), "F/\u00e9 \"q\" \\ '/B": row()}, {"M/\n/B": row(), "F/\n/B": row()}, {"M/a/B/IRR/": row(), "F/a/B/IRR/": row()}, {"M/a/B\n": row(), "F/a/B\n": row()}, {"M/a/xB": row(), "F/a/xB": row()}, {"X/a/B": row()}, {"M": row()}, {"B": row()}, {"M/F/a/B": row(), "F/F/a/B": row(), "F/M/a/B": row()}): yield K("pairs", "names", t)
    for _ in range(12): n = I(1, 5); names = [f"{x}/{rng.choice(['IRR', 'B'])}" for x in rng.sample(["a", "b", "c/d", "Z", "\uff61", "\U0001f600", "10", "9"], n)]; both = [s + "/" + x for x in names for s in "MF"]; rng.shuffle(both); yield K("pairs", "random", {k: row() for k in both})
    for a in ([0, "*", "2weeks"], [-0.0, "", "12months"], [-1e-300, "***", "2weeks"], [3, "", "12months"], [-1, "*", "6months"], [-1, "+", "2weeks"]): yield K("visits", str(a), a)
    # sites
    town = lambda n: [[i, rng.choice(["street", "park", "high", "center"]), None if r() < .15 else I(1, 50) if r() < .2 else I(1, 4), I(0, 6)] for i in rng.sample(range(1, 27), n)]
    known = lambda t: sum(n for _, p, n, _ in t if p == "park" and n) + sum(p == "park" and n is None for _, p, n, _ in t)
    for i in range(60):
        t = town(I(1, 26)); k = known(t); total = None if i % 3 == 0 or not 1 <= k <= 50 else k if i % 3 == 1 else min(50, k + I(0, 3)); yield K("sites", "random", t, i % 2 == 0, total); yield K("figure", "random", t, i % 4 < 2, total); yield K("people", "random", t, total)
    one = lambda n, *more: [[1, "park", n, 3], *more]
    for name, a in (("no blank and the wrong total", [one(3), False, 4]), ("no blank and the total", [one(3), False, 3]), ("a total below the least", [one(None, [2, "park", 4, 0]), False, 4]), ("the least total", [one(None, [2, "park", 4, 0]), False, 5]), ("two blanks", [one(None, [2, "park", None, 0]), False, 9]), ("two blanks, the least total", [one(None, [2, "park", None, 0]), False, 1]), ("a total and no park", [[[1, "high", 3, 3]], True, 3]),
                    ("blank at the center", [[[1, "center", None, 2], [2, "high", 2, 3]], True, None]), ("blank at the center, apart", [[[1, "center", None, 2], [2, "high", 2, 3]], False, None]), ("the same number twice as 1 and 1.0", [[[1, "park", 1, 1], [1.0, "high", 1, 1]], False, None]), ("total 50", [one(50), False, 50.0]), ("total 51", [one(50, [2, "park", 1, 0]), False, 51]), ("sum above 50", [one(50, [2, "park", 1, 0]), False, None])):
        yield K("sites", name, *a); yield K("figure", name, *a); yield K("people", name, a[0], a[2])
    ties = lambda n, k, m: [[i + 1, "street", 1 + (i < m), int(i < k)] for i in range(n)]
    for n, k, m in ((8, 1, 0), (8, 3, 2), (8, 5, 6), (16, 2, 4), (16, 6, 12), (24, 3, 6), (24, 9, 18), (4, 1, 1), (4, 3, 3), (12, 3, 3), (20, 1, 1), (20, 5, 3), (3, 1, 1), (3, 2, 2), (7, 5, 3)): yield K("figure", "a mean halfway or not", ties(n, k, m), False, None)
    # pages
    for i in range(30):
        t = town(I(2, 9)); t = [[I(1, 26) if r() < .1 else a, *b] for a, *b in t]; ang = rng.choice([(1, 0), (12, 0), (0, 15), (0, -9.5), (-20, 0), (30, .4), (17, 21), (-3, 8)]); p = pages_of(rng, t, *ang); yield K("layout", "random", p)
        if i < 20:
            q = json.loads(json.dumps(p)); side = I(0, 1); j = I(0, len(q[side]) - 1); how = i % 4
            if how == 0: del q[side][j]
            elif how == 1: q[side].append(q[side][j])
            elif how == 2: q[side][j][2] = rng.choice(["1", "0", "7", "x", "", "51", "Park"])
            else: q = q[::-1]
            yield K("layout", "random, one word spoiled", q)
    base = lambda **d: plain(d.get("head", HEAD) + d.get("left", LEFT), d.get("right", RIGHT)); swap = lambda p, i, z: p[:i] + [z] + p[i + 1:]
    for name, p in (("007", base(left=swap(LEFT, 0, (-8, .5, "007")))), ("a full-width digit", base(left=swap(LEFT, 0, (-8, .5, "\uff19")))), ("a superscript", base(left=swap(LEFT, 0, (-8, .5, "\u00b9")))), ("+9", base(left=swap(LEFT, 0, (-8, .5, "+9")))), ("9.0", base(left=swap(LEFT, 0, (-8, .5, "9.0")))), ("nine digits", base(left=swap(LEFT, 0, (-8, .5, "123456789")))), ("ten digits", base(left=swap(LEFT, 0, (-8, .5, "1234567890")))), ("a line break", base(left=swap(LEFT, 0, (-8, .5, "9\n")))),
                    ("a site above the first row", base(left=LEFT + [(-8, .1, "8")])), ("50 people", base(right=swap(RIGHT, 1, (-6, -2, "50")))), ("51 people", base(right=swap(RIGHT, 1, (-6, -2, "51")))), ("01 as a mark", base(right=swap(RIGHT, 2, (0, -2, "01")))), ("2 as a mark", base(right=swap(RIGHT, 2, (0, -2, "2")))), ("0 as a mark", base(right=swap(RIGHT, 2, (0, -2, "0")))), ("sum 02", base(right=swap(RIGHT, 4, (6, -2, "02")))),
                    ("other words", base(right=RIGHT + [(8, -2, "x")])), ("a third word in the place", base(right=RIGHT + [(10.5, -2, "x")])), ("place words the other way round", base(right=swap(swap(RIGHT, 5, (11, -2, "Neighborhood")), 6, (9.6, -2, "street")))), ("a high-rise park", base(right=RIGHT[:5] + [(9.2, -2, "Park"), (10, -2.05, "(in"), (10.9, -2, "high-rise)")])), ("no marks and sum 0", base(right=[(-8, -2, "3"), (6, -2, "0"), (9.6, -2, "Senior"), (10.6, -2, "center")])),
                    ("a site twice", base(right=RIGHT + [(x, y - 1, t) for x, y, t in RIGHT])), ("two sites in one row", base(right=RIGHT + [(-8.1, -2.1, "4")])), ("A and SUM together", base(head=[z for z in HEAD if z[2] != "SUM"] + [(0, 0, "SUM")])), ("B far off", base(head=[z for z in HEAD if z[2] != "B"] + [(1.3, 0, "B")])), ("B near", base(head=[z for z in HEAD if z[2] != "B"] + [(1.1, .1, "B")])), ("B too low", base(head=[z for z in HEAD if z[2] != "B"] + [(1, .3, "B")])), ("A twice", base(head=HEAD + [(0, 0, "A")])),
                    ("no location at the left", base(head=HEAD[1:])), ("two locations at the left", base(head=HEAD + [(-9, 0, "location")])), ("location near the count", base(head=[(-6.5, 0, "location")] + HEAD[1:])), ("count near A", base(head=[z for z in HEAD if z[2] != "Participants"] + [(-.5, 0, "Participants")])), ("place near SUM", base(head=[z for z in HEAD if z[2] != "Gathering/interview"] + [(7.5, 0, "Gathering/interview")])), ("second page empty", base(right=[])), ("both pages alike", plain(HEAD + LEFT, HEAD + LEFT)), ("rows a little apart", base(right=[(x, y + .12 * (i % 2), t) for i, (x, y, t) in enumerate(RIGHT)])), ("rows too far apart", base(right=[(x, y + .2 * (i % 2), t) for i, (x, y, t) in enumerate(RIGHT)]))):
        yield K("layout", name, p)
    S = [r[:] for r in ROWS]; edit = lambda i, j, x: [r if r[0] != i else [*r[:j], x, *r[j + 1:]] for r in S]
    for name, a, b in (("all alike", S, S), ("the saved rows in another order", S, S[::-1]), ("the read rows in another order", S[::-1], S), ("nothing", [], []), ("nothing read", [], TWO), ("nothing saved", TWO, []), ("a place", edit(5, 1, "high"), S), ("a count", edit(9, 2, 3), S), ("a blank", edit(5, 2, None), S), ("a sum", edit(26, 3, 0), S), ("two differences", [r if r[0] not in (4, 20) else [r[0], "street", 7, 0] for r in S], S), ("floats", edit(5, 2, 2.0), S), ("a number twice", S[:3] + [S[2]] + S[4:], S), ("saved twice", S, S + [S[0]]), ("twice in both", S[:1] * 2, S[:1] * 2), ("other sites", [[30, "park", 1, 1]], TWO), ("sites like words", [[9, "park", 1, 1], [10, "park", 1, 1]], [[2, "park", 1, 1], [10, "park", 1, 1], [100, "park", 1, 1]])): yield K("agree", name, a, b)
    for _ in range(20):
        a = sorted(town(I(1, 8))); a = [x for x in a]; b = [[*x[:2], *(x[2:] if r() < .85 else [I(1, 50), I(0, 6)])] for x in a if r() < .97]; rng.shuffle(b); yield K("agree", "random", a, b)
    # five domains
    for x, m in product((0, -0.0, 1, -1), ("", "+", "*")):
        for f in (True, False): yield K("domains", "one value", [[x, m]] + [[0, "*"]] * 4, f)
    for a in ([[[1, "****"]] * 5, True], [[[1, "*"]] * 6, True], [[[1, "*"]] * 5, 1], [[[1, "*"]] * 5, None], [[[1, "*", 0]] * 5, True], [None, True], ["abcde", True], [[[1, "*"]] * 4 + [None], False], [{}, False]): yield K("domains", "another shape", *a)
    five = lambda: [[dec(-3, 3), star("+", "+")] for _ in range(5)]
    for i in range(30): yield K("domains", "random", five(), i % 2 == 0)
    odd = ["constructor", "__proto__", "toString", "a.b", "a\"b", "10", "9", "$", "\u00e9", "e\u0301", "a b", "[0]"]
    for a in ({k: True for k in odd}, {"x": False}, {k: i % 3 == 0 for i, k in enumerate(odd)}): yield K("tally", "names", a); yield K("groups", "names", {k: five() for k in odd}, a); yield K("groups", "nobody in common", {"p": five()}, a)
    yield K("tally", "empty", {}); yield K("groups", "empty", {}, {}); yield K("groups", "nothing printed", {k: five() for k in odd}, {})
    for _ in range(10): yield K("groups", "random", {k: five() for k in rng.sample(odd, I(1, 6))}, {k: r() < .5 for k in rng.sample(odd, I(1, 6))}); yield K("facets", "random", {k: [[n, dec(-1, 1), star()] for n in rng.sample(odd, I(0, 6))] for k in rng.sample(odd, I(1, 4))})
    for a in product(("lower", "higher"), repeat=2): yield K("age", str(a), *a)
    yield K("facets", "empty", {}); yield K("facets", "a name twice", {"a": [["x", 1, ""], ["x", 1, "*"]]}); yield K("facets", "a name twice, apart", {"a": [["x", 1, ""]], "b": [["x", 1, "*"]]}); yield K("facets", "a marked zero", {"a": [["x", 0, "*"]]})
    # retirement
    for a in (["main_FE", "Retired", "nonretired"], ["Main_FE", "retired", "nonretired"], ["constructor", "retired", "retired"], ["main_FE", "constructor", "constructor"], [["main_FE"], "retired", "retired"], ["main_FE", ["retired"], "retired"], [None] * 3, [1, 2, 3], ["", "", ""]): yield K("comparison", "another name", *a)
    for v in product((-1, 0, 1), repeat=3): yield K("labels", str(v), list(v))
    for a in product((-.2, -0.0, 0, 3), ((1, 5), (5, 1), (1, 1), (1, 1.0), (-1, 0), (0, -1e-9))): yield K("direction", str(a), a[0], *a[1])
    # hours
    for a in ([[0, 0], [0, 0]], [[168, 168], [168, 0]], [[168.0, .1], [.3, .2]], [[.1, .3], [.3, .1]], [[1e-5, 168], [168, 1e-5]], [[7.7, 1.1], [.7, 3.3]], [[0.0, 3], [-0.0, 3]], [[168.1, 1], [1, 1]], [[5, 5], [5, 5]]): yield K("care", str(a), *a)
    for d in (0, 1, 2): yield from (K("care", "random", *[[dec(0, 40, d) for _ in "fm"] for _ in "ab"]) for _ in range(12))
    # gaps
    def gap_row(): a, b, c = I(-500, 500), I(-500, 500), I(-500, 500); return [a, b, c, c + b - a]
    for v in ([0, 0, 0, 0], [1000, 1000, 0, 0], [1000, 0, 0, -1000], [0, 1000, 0, 1000], [500, 500, 500, 500], [501, 500, 500, 499], [500, 500, 501, 501], [-1000, -1000, 0, 0], [-500, 500, -500, 500], [10, 20, 10, 20], [10, 20, 9, 19], [21, 20, 20, 19], [1001, 1001, 0, 0], [5.0, 5, 0, 0], [5, -5, 0, -10], [-20, -21, 19, 18], [0.0, -0.0, 0, 0]): yield K("margin", str(v), [v]); yield K("margin", "twice " + str(v), [v, v])
    for a in ([[[1, 2, 1, 2], [2, 2, 1, 1]]], [[[1, 1, 0, 0], [0, 0, 1, 1]]], [[[3, 3, 1, 1], [-4, -4, 1, 1]]], [[[1, 1, 0, 0], [1, 1, 0, 1]]], [[[1, 1, 0, 0], None]], ["ab"], [{}], [[None]], [[[1, 2, 3, 4]]], [[[1, 1, "0", 0]]]): yield K("margin", "two rows or another shape", *a)
    for i in range(50): yield K("margin", "random", [gap_row() for _ in range(1 + i % 2)])
    for a in ([True, None, 1.0, 5.0], [False, True, 3.0, 4], [None, True, 1, 1], [0, 1, 1, 1], ["true", True, 1, 1], [False, True, None, 6], [False, True, [1], 1]): yield K("printed", "another shape", *a)
    for a in ([[0, 0], [0, 0], 0], [[100, 0], [0, 100], 100], [[0, 100], [100, 0], 50.0], [[1.0, 2], [3, 4], 5], [[1, 2], [3, 4], 5.5], [[1, 2], [3, 4], 101], [None, None, None], [[1, 2], [3, 4], "5"], [{}, [1, 2], 3]): yield K("strata", str(a), *a)
    for a in ([0, 1000], [1000, 0], [5.0, 5], [5.5, 5], None, {}, "ab", [], [[1], 2]): yield K("risk_gap", str(a), a)
    for t in ([[0, 0, 0], [0, 0, 0]], [[0, 0, 1], [0, 0, 0]], [[1, 0, 0], [3, 5, 1991]], [[0, 0, 0], [1, 3, 1996]], [[1, 1, 1], [3, 397, 0]], [[10**6] * 3] * 2, [[1, 0, 0], [1, 1, 0]], [[1.0, 2, 3], [4, 5, 6.0]], [[1, 0, 0], [0, 0, 1999]], [[1, 0, 0], [0, 0, 2000]]): yield K("rest", str(t), t)
    for _ in range(25): yield K("rest", "random", [[I(0, 10**I(1, 6)) for _ in "abc"] for _ in "ab"])
    # classes
    A, B = [1.41, -.45, "*", "children", "1", 2333], [3.88, -.3, "", "children", "1", 2333]; new = lambda v, **d: [d.get("abcdef"[i], x) for i, x in enumerate(v)]
    for name, a, b in (("the same class", A, A), ("the other order", B, A), ("equal sizes", new(A, a=2), new(B, a=2.0)), ("equal effects", new(A, b=-.3), B), ("sizes 1 and 5", new(A, a=1), new(B, a=5)), ("below 1", new(A, a=.99), B), ("above 5", A, new(B, a=5.01)), ("nobody", new(A, f=0), new(B, f=0)), ("one person", new(A, f=1), new(B, f=1.0)), ("half a person", new(A, f=1.5), new(B, f=1.5)), ("no reference", new(A, d=""), new(B, d="")), ("a number as reference", new(A, d=3), new(B, d=3)), ("a number as model", new(A, e=1), new(B, e=1)), ("no model", new(A, e=None), new(B, e=None)), ("another mark", new(A, c="+"), B), ("no mark", new(A, c=None), B),
                       (".3 and .1", new(A, b=.3), new(B, b=.1)), ("eight decimals", new(A, b=.12345678), new(B, b=-.00000001)), ("nine decimals", new(A, b=.123456785), B), ("half of the ninth", new(A, b=.001953125), new(B, b=0)), ("a million", new(A, b=1e6), new(B, b=-1e6)), ("above a million", new(A, b=1000000.5), B), ("tiny", new(A, b=1e-9), B), ("tiny and another reference", new(A, b=1e-9, d="x"), B), ("short rows", A[:5], B[:5]), ("one long row", A + [0], B), ("two long rows", A + [0], B + [0]), ("nothing", None, None), ("objects", {}, {}), ("words", "abcdef", "abcdef"), ("no size", new(A, a=None), B), ("flags", new(A, a=True), B)): yield K("classes", name, a, b)
    for _ in range(30): m = dict(d=rng.choice(["children", "spouse"]), e="1", f=I(1, 9999)); d = rng.choice([2, 3, 8]); yield K("classes", "random", new(A, a=dec(1, 5), b=dec(-1, 1, d), c=star(), **m), new(B, a=dec(1, 5), b=dec(-1, 1, d), c=star(), **(m if r() < .85 else m | dict(d="other"))))
