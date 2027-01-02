"""Batch 23, the three programs that compare two languages: compare, exposure and twins, opened up so that they take inputs.

A request is [operation, parameters]. The targets come from counting rules, fractions and set operations, apart from the programs."""
import random
from collections import Counter
from itertools import product
from common import *

BIG = Count(2**53 - 1); W = lambda x: Q(repr(x))
ROLES = ["coordinator", "representative", "itinerant", "gatekeeper", "liaison", "unknown"]
HOME = {"role": "1/compare", "tally": "1/compare", "pairs": "1/compare", "matrix": "1/compare", "choices": "1/compare", "claims": "1/compare",
        "measures": "1/exposure", "table": "1/exposure", "story": "1/twins", "world": "1/twins"}
IDS = set(HOME.values())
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


GROUP, PERSON, SCENE = Opt(NAME), Row(NAME, NAME), (BIG,) * 4


@op("role", Row(GROUP, GROUP, GROUP))
def _(t):
    # The number of different groups settles all but the case of two.
    if None in t: return "unknown"
    n = len(set(t)); return "coordinator" if n == 1 else "liaison" if n == 3 else {t[2]: "representative", t[1]: "itinerant", t[0]: "gatekeeper"}[Counter(t).most_common()[-1][0]]


@op("tally", List(GROUP, 0, 8))
def _(x):
    # Closed forms: n groups, three seats, an empty seat allowed when null is among the labels.
    inside(distinct(x)); n = sum(v is not None for v in x); two = n * (n - 1)
    return dict(coordinator=n, representative=two, itinerant=two, gatekeeper=two, liaison=two * (n - 2) if n > 1 else 0, unknown=len(x)**3 - n**3)


@op("pairs", List(Row(PERSON, PERSON)))
def _(rows):
    kinds = Counter((a[0] == b[0], a[1] == b[1]) for a, b in rows); n = len(rows); same, differ = kinds[True, True] + kinds[True, False], kinds[True, False] + kinds[False, False]
    return dict(same_area=share(same, n), different_job=share(differ, n), both=share(kinds[True, False], n))


@op("matrix", List(List(BIT), 1, 30), Count(29))
def _(m, who):
    n = len(m); inside(all(len(r) == n for r in m) and who < n); who = int(who); seen = {(i, j) for i in range(n) for j in range(n) if m[i][j] == 1}; inside(not any(i == j for i, j in seen))
    return {"in": sum(j == who for _, j in seen), "out": sum(i == who for i, _ in seen)}


@op("choices", List(NAME), List(Row(NAME, NAME)), NAME)
def _(names, ties, who):
    inside(distinct(names) and who in names); e = edges(names, ties, True); return {"in": len({a for a, b in e if b == who}), "out": len({b for a, b in e if a == who})}


@op("claims", List(Row(NAME, NAME, BIG)))
def _(rows):
    inside(distinct([(p, c) for p, c, _ in rows])); by = {}
    for _, c, n in rows: by.setdefault(c, set()).add(int(n))
    return [[c, max(v) - min(v)] for c, v in sorted(by.items()) if len(v) > 1]


def scene(m, h, f, g):
    # Friends are drawn from h high-SES members and from the m-h-1 others left after the focal member.
    inside(g <= h and g <= f and f - g <= m - h - 1); m, h, f, g = map(int, (m, h, f, g)); p = Q(g, f) if f else None; e = Q(h, m)
    return dict(p=num(p), e=float(e), twice_p=num(None if p is None else 2 * p), bias=None if p is None or not e else float((e - p) / e))


op("measures", *SCENE)(scene)


@op("table", List(Row(NAME, *SCENE)))
def _(rows): keyed(rows); return [dict(scenario=k, **scene(*r)) for k, *r in sorted(rows)]


@op("world", Row(Row(SHARE, SHARE), Row(SHARE, SHARE)))
def world(t):
    # t[u][a] is attendance on the second day, given the invitation u and attendance a on the first.
    half = lambda *x: float(sum(map(W, x)) / 2); (a, b), (c, d) = t
    return dict(observed_AB=[[0, float(a)], [1, float(d)]], B_rate_if_A_0=half(a, c), B_rate_if_A_1=half(b, d), difference=float((W(b) + W(d) - W(a) - W(c)) / 2))


STORIES = {"common_cause": [[0, 0], [1, 1]], "influence": [[0, 1], [0, 1]]}


@op("story", Enum(*STORIES))
def _(name): return world(STORIES[name])


CONTRACT = {i: Calls(i) for i in IDS}
ORACLE = guard(CONTRACT, {i: lambda a: OPS[a[0]](*a[1]) for i in IDS})
def published(): return {}


ROWS = [["quarter", 20, 5, 4, 1], ["half", 20, 10, 4, 1], ["no_high_members", 20, 0, 4, 0], ["no_friends", 20, 5, 0, 0], ["above_exposure", 20, 5, 4, 2], ["no_high_friends", 20, 5, 4, 0]]
PAIRS = [[["East", "cook"], ["East", "driver"]], [["West", "artist"], ["West", "cook"]], [["West", "driver"], ["East", "driver"]]]
NAMES, TIES = list("MABC"), [["M", "A"], ["M", "B"], ["C", "M"]]
CLAIMS = [["C23.156", "survey", 8782], ["C23.168", "survey", 8732], ["C08.919", "survey", 8782], ["C08.note21", "complete", 7729]]
BASE = [*(("role", list(t)) for t in product(("X", "Y", "Z", None), repeat=3)), ("tally", ["X", "Y", "Z", None]), ("pairs", PAIRS), ("matrix", [[0, 1, 1, 0], [0] * 4, [0] * 4, [1, 0, 0, 0]], 0), ("choices", NAMES, TIES, "M"), ("claims", CLAIMS),
        *(("measures", *r[1:]) for r in ROWS), ("table", ROWS), *(("story", s) for s in STORIES), *(("world", t) for t in STORIES.values())]


def cases():
    copy = lambda x: json.loads(json.dumps(x)); K = lambda k, name, *a: (HOME[k], f"{k} {name}", "new", copy([k, list(a)]))
    for k, *a in BASE: yield (*K(k, "as printed", *a)[:2], "references", copy([k, a]))
    first = {}
    for k, *a in BASE: first.setdefault(k, copy(a))
    first["measures"] = [20, 10, 4, 1]; first["world"] = [[[.25, .5], [.75, 1]]]
    assert set(first) == set(OPS)
    for k, a in first.items():
        for name, p in probes(a, FOR[k]): yield HOME[k], f"{k} {name}", "probe", [k, p]
        for path, t, v in nodes(FOR[k], a):
            if type(v) is str: yield HOME[k], f"{k} probe word in a list at " + ".".join(map(str, path)), "probe", [k, put(a, path, [v])]
    for i in sorted(IDS):
        for a in (["constructor", []], ["__proto__", [1]], ["", []], [None, []], [["role"], [[None] * 3]], [7, []]): yield i, "not an operation " + dump(a), "new", a
        k = next(o for o in OPS if HOME[o] != i); yield i, "an operation of another item", "new", [k, first[k]]
    yield from more(K)


def more(K):
    for t in (["?", "?", None], ["?", "?", "?"], ["null", None, "null"], ["0", "0", "00"], ["1", "01", "1"], ["a", "A", "a"], ["a", "a ", "a"], ["\u00e9", "e\u0301", "\u00e9"], ["constructor", "__proto__", "constructor"], ["NA", "NA", "NaN"], ["true", "1", "true"], ["\uff61", "\U0001f600", "\U0001f600"]): yield K("role", f"names {dump(t)}", t)
    for x in ([], [None], ["X"], ["X", None], ["X", "Y"], list("abcdefgh"), [*"abcdefg", None], ["null", None, "?"], ["a", "A", "a "], [None, None], ["X", "X"], list("abcdefghi"), ["constructor", "__proto__", "toString"]): yield K("tally", f"labels {dump(x)}", x)
    yield K("pairs", "none", []); yield K("pairs", "two halves that never meet", [[["E", "a"], ["E", "a"]], [["E", "a"], ["W", "b"]]]); yield K("pairs", "the same pair twice", [PAIRS[0]] * 2)
    yield K("pairs", "a name used as area and job", [[["x", "y"], ["y", "x"]], [["x", "x"], ["x", "x"]]]); yield K("pairs", "names that differ by a space", [[["E", "a"], ["E ", "a "]], [["1", "01"], ["1", "1"]]]); yield K("pairs", "one of seven", [PAIRS[0]] + [PAIRS[2]] * 6)
    for n in (1, 2, 5, 30): yield K("matrix", f"everybody chooses everybody, {n}", [[int(i != j) for j in range(n)] for i in range(n)], n - 1)
    yield K("matrix", "a self choice", [[1, 0], [0, 0]], 1); yield K("matrix", "a stranger", [[0, 1], [0, 0]], 2); yield K("matrix", "no people", [], 0); yield K("matrix", "a short row", [[0, 1], [0]], 0); yield K("matrix", "a long row", [[0, 1], [0, 0, 0]], 0)
    yield K("matrix", "thirty-one people", [[0] * 31] * 31, 0); yield K("matrix", "ones as floats", [[0.0, 1.0], [0, 0.0]], 1.0); yield K("matrix", "a self choice further on", [[0, 1, 0], [0, 0, 0], [0, 0, 1]], 0)
    for w in NAMES: yield K("choices", f"counted for {w}", NAMES, TIES, w)
    yield K("choices", "both ways", ["a", "b"], [["a", "b"], ["b", "a"]], "a"); yield K("choices", "the same choice twice", ["a", "b"], [["a", "b"], ["a", "b"]], "a"); yield K("choices", "a self choice", ["a", "b"], [["a", "a"]], "a"); yield K("choices", "a stranger chosen", ["a"], [["a", "b"]], "a")
    yield K("choices", "a stranger chooses", ["a"], [["b", "a"]], "a"); yield K("choices", "nobody chosen", ["a"], [], "a"); yield K("choices", "a stranger counted", ["a"], [], "b"); yield K("choices", "names of properties", ["constructor", "__proto__"], [["constructor", "__proto__"]], "__proto__"); yield K("choices", "names twice", ["a", "a"], [], "a")
    yield K("claims", "none", []); yield K("claims", "the largest numbers", [["a", "c", 2**53 - 1], ["b", "c", 0], ["a", "d", 2**53 - 1], ["b", "d", 2**53 - 2]]); yield K("claims", "too large", [["a", "c", 2**53]]); yield K("claims", "the same place and claim twice", [["a", "c", 1], ["a", "c", 2]])
    yield K("claims", "one place with two claims", [["a", "c", 1], ["a", "d", 2], ["b", "d", 5], ["b", "c", 1]]); yield K("claims", "whole numbers as floats", [["a", "c", 1.0], ["b", "c", 1], ["a", "d", 3.0], ["b", "d", 1]]); yield K("claims", "names that a separator would join", [["a", "b c", 1], ["a b", "c", 2], ["a", "c", 5]])
    yield K("claims", "order of code points", [[p, c, n] for c in ("\U0001f600", "\uff61", "b", "a", "B", "10", "9") for p, n in (("p", 1), ("q", 4))]); yield K("claims", "names of properties", [["a", "__proto__", 1], ["b", "__proto__", 2], ["a", "constructor", 1], ["b", "constructor", 9]])
    top = 2**53 - 1
    for r in ((1, 0, 0, 0), (0, 0, 0, 0), (1, 1, 0, 0), (2, 1, 1, 1), (2, 1, 0, 0), (2, 0, 1, 0), (2, 1, 1, 0), (20, 19, 19, 19), (20, 19, 20, 19), (20, 5, 15, 1), (20, 5, 16, 1), (20, 5, 4, 5), (20, 5, 9, 6), (20, 5, 19, 5), (20, 5, 20, 5), (3, 1, 3, 1), (7, 3, 6, 3), (10, 3, 3, 1), (49, 7, 21, 3),
              (top, top - 1, top - 1, top - 1), (top, 1, top - 1, 1), (top, 1, 1, 1), (top, top // 3, 3, 1), (top + 1, 1, 1, 1), (top, 0, top - 1, 0), (top, 0, top, 0), (top, 2**52, 2**51, 2**50 + 1), (10**9, 1, 1, 1)): yield K("measures", f"{r}", *r)
    yield K("table", "none", []); yield K("table", "the same scenario twice", [ROWS[0], ROWS[0]]); yield K("table", "one row outside", [ROWS[0], ["x", 2, 1, 1, 2]]); yield K("table", "order of code points", [[k, 20, 5, 4, i] for i, k in enumerate(("\U0001f600", "\uff61", "a", "B"))]); yield K("table", "names of properties", [["constructor", 20, 5, 4, 1], ["__proto__", 20, 5, 0, 0]])
    for t in product((0, 1), repeat=4): yield K("world", f"every rule of yes and no, {t}", [t[:2], t[2:]])
    for t in ([[.1, .2], [.2, .1]], [[.1, .7], [.2, .1]], [[.3, .1], [0, .2]], [[1e-9, 0], [0, 1e-9]], [[1.0, 0.0], [0.0, 1.0]], [[1, 1], [1, 1.0000001]], [[0, -1e-9], [0, 0]], [[.1, .3], [.2, 0]], [[0, 0], [1, 1], [1, 1]]): yield K("world", f"rates {dump(t)}", t)
    for s in ("Influence", "influence ", "common cause"): yield K("story", f"not a story, {s}", s)
    rng = random.Random(23); pick = rng.randint
    for i in range(60):
        yield K("role", f"random {i}", [rng.choice([None, "a", "b", "c", "a"]) for _ in range(3)])
        yield K("pairs", f"random {i}", [[[rng.choice("EW"), rng.choice("abc")] for _ in range(2)] for _ in range(pick(1, 12))])
        n = pick(1, 7); yield K("matrix", f"random {i}", [[int(a != b and rng.random() < .4) for b in range(n)] for a in range(n)], pick(0, n - 1))
        who = [f"p{k}" for k in range(n)]; rng.shuffle(who); yield K("choices", f"random {i}", who, [[a, b] for a in who for b in who if a != b and rng.random() < .4], rng.choice(who))
        yield K("claims", f"random {i}", [[f"p{a}", c, pick(1, 4)] for a in range(pick(1, 5)) for c in "zyx" if rng.random() < .7])
        m = pick(1, 40); h = pick(0, m - 1); g = pick(0, h); r = [m, h, g + pick(0, m - h - 1), g]; yield K("measures", f"random {i}", *r); yield K("measures", f"random {i}, one friend too many", m, h, g + m - h, g)
        yield K("world", f"random {i}", [[rng.choice([0, 1, .5, round(rng.random(), pick(1, 6))]) for _ in range(2)] for _ in range(2)])
        rows = []
        for k in rng.sample("abcdefg", pick(1, 5)): m = pick(1, 30); h = pick(0, m - 1); g = pick(0, h); rows.append([k, m, h, g + pick(0, m - h - 1), g])
        yield K("table", f"random {i}", rows)
