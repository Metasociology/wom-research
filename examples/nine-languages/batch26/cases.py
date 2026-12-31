"""Batch 26, nineteen claims about citations and journals. A request is [operation, parameters]. Every parameter is a whole number, a word or a table of them.

Targets come from fractions, full enumeration and rows written out one by one, not from the formulas of the tested programs."""
import random
from collections import Counter
from decimal import Decimal as D, localcontext
from itertools import combinations, product
from math import comb, factorial, floor, ceil
from common import *

O = INPUT / "references"
LEVELS = {"FC-Q": ["cells", "ordered", "tables"], "FC-P": ["residual", "interval"], "FC-W": ["rows", "within", "margins"], "CR-U": ["contrast", "shares"], "CR-S": ["floor", "turning"], "CR-M": ["move", "least"], "PV-B": ["without"], "PV-C": ["compare", "splits"],
          "EC-U": ["units"], "EC-C": ["kept"], "EC-M": ["fewest", "most", "features", "roster", "rotate", "arrange"], "AM-N": ["sample"], "AM-R": ["higher"], "AM-K": ["kappa", "filled", "grades"], "R-F": ["scores", "fixed"], "R-P": ["extremes", "witness"],
          "V-L": ["matches", "band", "points", "gaps"], "V-K": ["bounds", "realize", "losses", "switch"], "V-J": ["project", "inspect", "proper", "decision"]}
IDS = {"3/" + g for g in LEVELS}
HOME = {k: "3/" + g for g, ks in LEVELS.items() for k in ks}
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


class Range(Count):
    """Whole numbers that may be negative."""
    def ok(self, v): return type(v) in (int, float) and self.lo <= v <= self.hi and v == int(v)


class Votes(T):
    """An object from words of 0 and 1 to counts."""
    def ok(self, v): return type(v) is dict and all(k and set(k) <= {"0", "1"} for k in v) and all(map(WHOLE.ok, v.values()))
    def swaps(self, v): k = next(iter(v)); return [None, [], "x", {}, {a: b for a, b in v.items() if a != k}, *[{**v, a: v[k]} for a in ("", k + "0", k[1:], k[:-1] + "2", "x" * len(k), k + "\n")]]
    def walk(self, v): return [(k, WHOLE) for k in list(v)[:2]]


def whole(v):
    """5.0 and 5 are the same number."""
    return int(v) if type(v) is float else [*map(whole, v)] if type(v) is list else {k: whole(x) for k, x in v.items()} if type(v) is dict else v


F = lambda x: float(x)
WHOLE, MILLI, SIGNED = Count(10**6), Count(1000), Range(1000, -1000)
Some = lambda n, lo=0: Count(n, lo)
def ratio(d, a, b):
    """d / sqrt(a b) of exact numbers."""
    with localcontext() as c: c.prec = 60; f = lambda x: D(Q(x).numerator) / D(Q(x).denominator); return float(f(d) / (f(a) * f(b)).sqrt())
def corr(xs, ys, ws):
    n = sum(ws); mx, my = (Q(sum(w * v for w, v in zip(ws, z)), n) for z in (xs, ys)); a, b, c = (sum(w * (p - mp) * (q - mq) for w, p, q in zip(ws, u, v)) for u, v, mp, mq in ((xs, xs, mx, mx), (ys, ys, my, my), (xs, ys, mx, my)))
    return (ratio(c, a, b) if a * b else None), a, b, c


# ---- author order
def near(top, bottom, target): return abs(2000 * top - 2 * target * bottom) <= bottom
def near_root(top, bottom, target): return max(0, 2 * target - 1)**2 * bottom <= 4_000_000 * top <= (2 * target + 1)**2 * bottom
@op("cells", Some(30000, 1), MILLI, MILLI, Bit())
def cells(n, mean, sd, dd): inside(n > dd); return [i for i in range(n + 1) if near(i, n, mean) and near_root(i * (n - i), n * (n - dd), sd)]


@op("ordered", List(WHOLE, 1, 7))
def ordered(x): inside(sum(x)); return str(sum(Q(k, factorial(j + 2)) for j, k in enumerate(x)) / sum(x))


@op("tables", Some(30000, 2), List(MILLI, 2, 7), List(MILLI, 2, 7), Some(7000), Some(3000))
def tables(n, means, sds, mean, sd):
    inside(len(means) == len(sds)); counts, found = [], []; opts = [[cells(n, m, s, dd) for m, s in zip(means, sds)] for dd in (0, 1)]
    for o in opts: size = 1; [size := size * len(z) for z in o[1:]]; inside(size <= 50000)
    for dd, o in enumerate(opts):
        k = 0
        for y in product(*o[1:]):
            x = (n - sum(y), *y)
            if x[0] not in o[0]: continue
            s = sum(j * c for j, c in enumerate(x, 1)); spread = sum(c * (n * j - s)**2 for j, c in enumerate(x, 1))
            if near(s, n, mean) and near_root(spread, n * n * (n - dd), sd): k += 1; found.append(sum(c * (40320 // factorial(j + 1)) for j, c in enumerate(x, 1)))
        counts.append(k)
    return [counts, *[str(Q(f(found), 40320 * n)) if found else None for f in (min, max)]]


PARTS = (List(Some(1000, 1), 1, 8), List(SIGNED, 1, 8), List(SIGNED, 1, 8), SIGNED)
def partition(p, a, c): inside(len(p) == len(a) == len(c) and 2 * abs(sum(p) - 1000) <= len(p))
@op("residual", *PARTS)
def residual(p, a, c, r):
    partition(p, a, c); t = lambda x: Q(x, 1000); b = lambda x, y: sum((1 - t(v)) * t(i) * t(j) for v, i, j in zip(p, x, y)); va, vc = 1 - b(a, a), 1 - b(c, c); inside(min(va, vc) > 0); return ratio(t(r) - b(a, c), va, vc)


@op("interval", *PARTS)
def interval(p, a, c, r):
    partition(p, a, c); U = 8 * 10**9; band = lambda x: [Q(2 * x + s, 2000) for s in (-1, 1)]
    def between(x, y): e = [[(1 - i) * j * k for i, j, k in product(band(q), band(u), band(v))] for q, u, v in zip(p, x, y)]; return [sum(map(min, e)), sum(map(max, e))]
    z, aa, cc = between(a, c), between(a, a), between(c, c); lo, hi = band(r); rest = [lo - z[1], hi - z[0]]; va, vc = [1 - aa[1], 1 - aa[0]], [1 - cc[1], 1 - cc[0]]; inside(min(va[0], vc[0]) > 0)
    end = lambda x, small: ratio(x, *((va[0], vc[0]) if small else (va[1], vc[1]))); ends = [end(rest[0], rest[0] < 0), end(rest[1], rest[1] > 0)]
    return dict(cross=[int(v * U) for v in z], rest=[int(v * U) for v in rest], va=[int(v * U) for v in va], vc=[int(v * U) for v in vc], ends=ends, outward=[floor(Q(ends[0]) * 1000), ceil(Q(ends[1]) * 1000)])


@op("rows", WHOLE, WHOLE, WHOLE, List(WHOLE, 1, 5), List(WHOLE, 1, 5), WHOLE)
def rows(n, a, c, hi, lo, d):
    inside(len(hi) == len(lo)); out = []
    for people, more, tail in ((a, d, hi), (n - a, c - n - d, lo)):
        second = more - sum(j * x for j, x in enumerate(tail, 2)); row = [people - second - sum(tail), second, *tail]; inside(min(row) >= 0); assert sum(row) == people and sum(j * x for j, x in enumerate(row)) == more; out.append(row)
    return out


GROUPS = List(List(List(WHOLE, 1, 7), 2, 2), 1, 8)
def people(t):
    inside(len({len(r) for f in t for r in f}) == 1 and all(sum(map(sum, f)) for f in t) and sum(sum(map(sum, f)) for f in t) <= 10**6)
    return [(f, 1 - g, j, k) for f, two in enumerate(t) for g, r in enumerate(two) for j, k in enumerate(r, 1) if k]
@op("within", GROUPS)
def within(t):
    z = people(t); per = [corr(*[[r[i] for r in z if r[0] == f] for i in (1, 2, 3)]) for f in range(len(t))]; a, b, c = (sum(q[i] for q in per) for i in (1, 2, 3))
    return dict(within=[q[0] for q in per], pooled=ratio(c, a, b) if a * b else None, scatter=[F(a), F(b), F(c)])


@op("margins", GROUPS)
def margins(t):
    z = people(t); w, A, S = ([r[i] for r in z] for i in (3, 1, 2)); is_ = [[int(r[0] == f) for r in z] for f in range(len(t))]; n = sum(w); r = lambda x, y: corr(x, y, w)[0]
    return dict(n=n, sizes=[sum(r[3] for r in z if r[2] == j + 1) for j in range(len(t[0][0]))], first=sum(a * k for a, k in zip(A, w)), total=sum(s * k for s, k in zip(S, w)), both=r(A, S),
                fields=[[F(Q(sum(i * k for i, k in zip(f, w)), n)), r(f, A), r(f, S)] for f in is_], pairs=[r(is_[i], is_[j]) for i in range(len(t)) for j in range(i)])


# ---- requests to cite
FOUR = (WHOLE, Some(10**6, 1), WHOLE, Some(10**6, 1))
def four(s, ns, i, ni): inside(s <= ns and i <= ni)
@op("contrast", *FOUR)
def contrast(s, ns, i, ni): four(s, ns, i, ni); return int((Q(s, ns) - Q(i, ni)) * ns * ni)


@op("shares", *FOUR, Some(2 * 10**6, 1))
def shares(s, ns, i, ni, n): inside(n >= max(ns, ni)); return [contrast(s, ns, i, ni), f"{s}/{ns}", f"{i}/{ni}", f"{s - i}/{n}", F(100 * (Q(s, ns) - Q(i, ni)))]


def floors(s, ns, i, ni, k, rule):
    """Every way to change exactly k records of the second group: x and y move to the first group, z and the rest change their answer."""
    four(s, ns, i, ni); best = []
    for x in range(min(k, i) + 1):
        for y in range(min(k - x, ni - i) + 1):
            q = x + y
            if ni - q < 1: continue
            for z in range(min(k - q, i - x) + 1):
                rest = k - q - z
                if rest > ni - i - y or rule == "one" and x + z < 1 or rule == "kept" and (q < k or x < 1): continue
                left = i - x - z + rest; best += [(s + keep) * (ni - q) - left * (ns + q) for keep in ([x] if rule == "kept" else range(q + 1) if k < 9 else (0, q))]
    return min(best, default=None)


RULE = Enum("any", "one", "kept")
@op("floor", *FOUR, Some(30), RULE)
def floor_(s, ns, i, ni, k, rule): return floors(s, ns, i, ni, k, rule)


@op("turning", *FOUR, RULE)
def turning(s, ns, i, ni, rule): four(s, ns, i, ni); return next((k for k in range(31) if (v := floors(s, ns, i, ni, k, rule)) is not None and v < 0), None)


@op("move", *FOUR, WHOLE)
def move(s, ns, i, ni, m): four(s, ns, i, ni); inside(m <= ni - i and m < ni); return [f"{s}/{ns + m}", f"{i}/{ni - m}", s * (ni - m) - i * (ns + m)]


@op("least", *FOUR)
def least(s, ns, i, ni):
    four(s, ns, i, ni); lo, hi = 0, min(ni - i, ni - 1); under = lambda m: Q(s, ns + m) < Q(i, ni - m)
    if not under(hi): return None
    while lo < hi: mid = (lo + hi) // 2; lo, hi = (lo, mid) if under(mid) else (mid + 1, hi)
    return lo


# ---- prestige
GAP = Range(4, -4)
@op("without", List(GAP, 2, 100))
def without(g): v = [Q(sum(g[:i] + g[i + 1:]), len(g) - 1) for i in range(len(g))]; return dict(mean=str(Q(sum(g), len(g))), without=list(map(str, v)), signs=[sum(x < 0 for x in v), v.count(0), sum(x > 0 for x in v)])


@op("compare", List(Row(Some(5, 1), Some(5, 1)), 2, 50), List(Flag(), 2, 50))
def compare(p, f): inside(len(p) == len(f) and 2 * sum(f) == len(f)); a, b = ([x - y for (x, y), z in zip(p, f) if z is w] for w in (True, False)); return str(Q(sum(a), len(a)) - Q(sum(b), len(b)))


@op("splits", List(GAP, 2, 50))
def splits(g):
    n = len(g); inside(n % 2 == 0); ways = Counter({(0, 0): 1})
    for v, m in Counter(g).items():
        new = Counter()
        for (k, s), c in ways.items():
            for j in range(min(m, n // 2 - k) + 1): new[k + j, s + j * v] += c * comb(m, j)
        ways = new
    v = sorted((Q(2 * s - sum(g), n // 2), c) for (k, s), c in ways.items() if k == n // 2); assert sum(c for _, c in v) == comb(n, n // 2); return dict(values=[[str(x), c] for x, c in v], all=comb(n, n // 2))


# ---- editors and reviewers
def places(x, k): t = 10**k; return F(Q(floor(x * t + Q(1, 2)), t))
@op("units", WHOLE, WHOLE, WHOLE, List(WHOLE, 1, 9))
def units(have, writers, total, sizes): papers = [i for i, k in enumerate(sizes, 1) if k]; reports = sum(i * k for i, k in enumerate(sizes, 1)); inside(papers and have <= reports and writers <= total > 0); return [f"{have}/{reports}", f"{writers}/{total}", places(Q(100 * sizes[0], sum(sizes)), 1)]


@op("kept", Some(10**6, 1), WHOLE, WHOLE)
def kept(a, b, c): inside(c <= a); return [f"{a + b - c}/{a + b}", f"{a - c}/{a}", places(Q(100 * (a + b - c), a + b), 2), places(Q(100 * (a - c), a), 2)]


@op("fewest", List(Some(10**5), 1, 9), WHOLE)
def fewest(sizes, need):
    inside(need <= sum(i * k for i, k in enumerate(sizes, 1))); papers = 0
    for size in [i for i in range(len(sizes), 0, -1) for _ in range(sizes[i - 1])]:
        if need <= 0: break
        need -= size; papers += 1
    return papers


@op("most", List(Row(WHOLE, WHOLE), 1, 20))
def most(r): return sum(sorted(x)[0] for x in r)


GROUP = List(Row(Some(2), Some(3), Some(5, 1), Some(5), Some(1000, 1)), 1, 60)
def papers(g): inside(all(r <= n and (d < 3 or n == r == 2) for _, d, n, r, _ in g) and distinct([tuple(x[:4]) for x in g])); return [x[:4] for x in g for _ in range(x[4])]
@op("features", GROUP)
def features(g):
    p = papers(g); three = lambda q: [len(q), sum(x[2] for x in q), sum(x[3] for x in q)]
    return {"with": sum(x[3] > 0 for x in p), "vector": [sum(x[2] == n for x in p) for n in range(1, 6)] + [v for i, m in ((0, 3), (1, 4)) for j in range(m) for v in three([x for x in p if x[i] == j])]}


@op("roster", Some(1000), Some(1000), Some(1000), List(Some(20), 0, 200))
def roster(both, start, count, extras):
    only = list(range(start, start + count)); inside(start >= both and len(extras) <= count); more = [v for k in range(20) for v, z in zip(only, extras) if z > k]; first = list(range(both)) + only; inside(len(more) <= len(first))
    return [y for j, x in enumerate(first) for y in [x, *more[j:j + 1]]]


PAIRS = List(Row(Some(1000), Some(1000)), 0, 1000)
@op("rotate", List(Some(1000), 1, 400), List(Some(1000), 1, 400), PAIRS)
def rotate(who, what, used):
    inside(len(who) == len(what)); n = len(who); used = {(a, b) for a, b in used}
    return next((s for s in range(n) if len(z := {(who[(j + s) % n], what[j]) for j in range(n)}) == n and not z & used), None)


@op("arrange", GROUP)
def arrange(g):
    p = papers(g); have, lack = ([i for i, x in enumerate(p) for _ in range(m(x))] for m in (lambda x: x[3], lambda x: x[2] - x[3])); inside([len(have), len(lack)] == [176, 182])
    a = roster(29, 29, 107, [8] + [2] * 13 + [1] * 6); b = roster(29, 136, 97, [3] * 4 + [2] * 22); s = rotate(a, have, [])
    if s is None: return None
    t = rotate(b, lack, [[a[(j + s) % 176], have[j]] for j in range(176)]); return None if t is None else {"with": sum(x[3] > 0 for x in p), "shifts": [s, t]}


# ---- agreement of reviews
@op("sample", List(Row(WHOLE, WHOLE), 1, 50), Some(10**8))
def sample(r, printed): inside(all(m <= s for s, m in r)); n, k = map(sum, zip(*r)); return [n, printed, printed - n, k]


@op("higher", List(Row(Range(10**6, -10**6), Range(10**6, -10**6)), 1, 50))
def higher(r): return [f"{len([x for x in c if x > 0])}/{len(r)}" for c in zip(*r)]


TWO = Row(Row(WHOLE, WHOLE), Row(WHOLE, WHOLE))
def agree(t):
    n = sum(map(sum, t))
    if not n: return None
    real = Q(t[0][0] + t[1][1], n); chance = sum(Q(sum(t[i]), n) * Q(t[0][i] + t[1][i], n) for i in (0, 1)); return None if chance == 1 else (real - chance) / (1 - chance)
text = lambda x: None if x is None else str(x)
@op("kappa", TWO)
def kappa(t): return text(agree(t))


@op("filled", TWO, Some(20))
def filled(t, m): return [text(agree(t)), *[text(agree([t[0], [t[1][0] + j, t[1][1] + m - j]])) for j in range(m + 1)]]


@op("grades", List(Row(Some(9, 1), Some(9, 1)), 0, 100))
def grades(p):
    if not p: return None
    n = len(p); x, y = map(Counter, zip(*p)); chance = sum(Q(x[g] * y[g], n * n) for g in x); return None if chance == 1 else F((Q(sum(a == b for a, b in p), n) - chance) / (1 - chance))


# ---- ranks of citations
TALLY = List(Row(Some(10**9), Some(10000, 1)), 1, 2000); MODE = Enum("mid", "min", "max", "dense")
def spread(c): inside(distinct([x for x, _ in c]) and sum(k for _, k in c) <= 10000); return sorted(x for x, k in c for _ in range(k))
@op("scores", TALLY, MODE)
def scores(c, mode):
    a = spread(c); n = len(a); one = {x: dict(mid=[i for i, y in enumerate(a, 1) if y == x], min=[a.index(x) + 1], max=[n - a[::-1].index(x)], dense=[len({y for y in a if y <= x})])[mode] for x in set(a)}
    v = {x: (z[0] + z[-1] if mode == "mid" else z[0]) for x, z in one.items()}; total = sum(v[x] for x in a); return [[x, n * v[x] - total] for x in sorted(v)]
def middle(a):
    """Twice the distance of each average rank from the middle rank."""
    first, last = {}, {}
    for i, x in enumerate(a, 1): first.setdefault(x, i); last[x] = i
    return {x: first[x] + last[x] - len(a) - 1 for x in first}
def judge(d, v, p): return -1 if d <= 0 or 4_000_000 * d * d < (2 * p - 1)**2 * v else int(4_000_000 * d * d >= (2 * p + 1)**2 * v)
def ranked(pairs, p):
    x, y = (sorted(z) for z in zip(*pairs)); u, v = middle(x), middle(y); a, b = sum(u[i]**2 for i in x), sum(v[i]**2 for i in y)
    if not a * b: return None
    d = sum(u[i] * v[j] for i, j in pairs); return [d, judge(d, a * b, p), ratio(d, a, b)]
CELLS, PART = List(Row(Some(10**9), Some(10**9), Some(10000, 1)), 1, 2000), Some(1000, 1)
def joined(c): inside(all(x <= y for x, y, _ in c) and sum(m for *_, m in c) <= 10000); return [(x, y) for x, y, m in c for _ in range(m)]
@op("fixed", CELLS, PART)
def fixed(c, p): return ranked(joined(c), p)


@op("extremes", TALLY, TALLY, PART)
def extremes(x, y, p):
    x, y = spread(x), spread(y); inside(len(x) == len(y) and all(a <= b for a, b in zip(x, y))); import bisect; left, pairs = y[:], []
    for a in reversed(x): pairs.append((a, left.pop(bisect.bisect_left(left, a))))
    low, high = ranked(pairs, p), ranked(list(zip(x, y)), p); return low and dict(low=low, high=high, open=low[1] <= 0 <= high[1])


@op("witness", CELLS, TALLY, TALLY, PART)
def witness(c, x, y, p): z = joined(c); inside(sorted(a for a, _ in z) == spread(x) and sorted(b for _, b in z) == spread(y)); return ranked(z, p)


# ---- sentences and votes
ALL, SCORE = Some(600000, 2), Row(*[Some(1000, 1)] * 4)
def fits(n, m, t, b, row):
    v = n - m - b; a = t + b; x = m + a; y = 2 * n - x
    return 0 < m < n and 0 < t <= m and 0 <= b <= n - m and near(t, a, row[0]) and near(t, m, row[1]) and near(2 * t, x, row[2]) and near(2 * m * t * y + 2 * (n - m) * v * x, n * x * y, row[3])
@op("matches", ALL, Range(10**6, -10**6), Range(10**6, -10**6), Range(10**6, -10**6), SCORE)
def matches(n, m, t, b, row): return fits(n, m, t, b, row)
def bands(n, m, row):
    out, (p, r, *_) = [], row
    for t in range(max(1, (2 * r - 1) * m // 2000), min(m, (2 * r + 1) * m // 2000 + 1) + 1):
        b = [b for b in range(max(0, 2000 * t // (2 * p + 1) - t - 1), min(n - m, 2000 * t // (2 * p - 1) - t + 1) + 1) if fits(n, m, t, b, row)]
        if b: out.append([t, b[0], b[-1], len(b)])
    return out
@op("band", ALL, Some(600000, 1), SCORE)
def band(n, m, row): inside(m < n); return bands(n, m, row)


@op("points", ALL, Some(600000, 1), List(SCORE, 2, 6))
def points(n, m, rows):
    inside(m < n); *others, h = z = [bands(n, m, r) for r in rows]
    if not all(z): return None
    inside(h[0][0] > max(g[-1][0] for g in others)); most = lambda q: q[0] / q[1]
    # The cost of a miss at which the last model loses to the best other one, for its best and its worst table. Whole numbers below 600000 have quotients that differ in the first 13 digits.
    low = min((max((min(((a - r, t - u) for u, _, r, _ in g), key=most) for g in others), key=most) for t, a, *_ in h), key=most); high = max((max((max(((b - l, t - u) for u, l, *_ in g), key=most) for g in others), key=most) for t, _, b, _ in h), key=most)
    return [str(Q(*low)), str(Q(*high)), [sum(b[3] for b in g) for g in z]]


@op("gaps", List(Row(WHOLE, WHOLE), 2, 10), Row(Some(10000), Some(10000, 1)))
def gaps(c, x): cost = [b - Q(*x) * t for t, b in c]; return [str(v - cost[-1]) for v in cost[:-1]]


COUNTS = List(WHOLE, 1, 8); N = Some(10**6, 1)
def shape(n, c, k): inside(max(c) <= n and 1 <= k <= len(c))
def possible(n, c, k):
    """A number y of positive cases is possible when they can take k votes each and the others at most k-1."""
    return [y for y in range(n + 1) if sum(min(v, y) for v in c) >= k * y and sum(max(v - y, 0) for v in c) <= (k - 1) * (n - y)]
KNOWN = {}
def reach(n, c, k):
    key = n, tuple(c), k
    if key not in KNOWN: y = possible(n, c, k); assert len(y) == y[-1] - y[0] + 1; KNOWN[key] = [y[0], y[-1]]
    return KNOWN[key]
@op("bounds", N, COUNTS, Some(8, 1))
def bounds(n, c, k): shape(n, c, k); return reach(n, c, k)


@op("realize", N, COUNTS, Some(8, 1), WHOLE)
def realize(n, c, k, y):
    shape(n, c, k); lo, hi = reach(n, c, k); inside(lo <= y <= hi); out = Counter()
    for size, row in ((y, [min(v, y) for v in c]), (n - y, [v - min(v, y) for v in c])):
        # Seats 0 to size-1 in a circle. Every model takes the seats after those of the model before it.
        seats = [bytearray(size) for _ in row]; at = 0
        for s, v in zip(seats, row):
            for i in range(v): s[(at + i) % size] = 1
            at = (at + v) % size if size else 0
        out.update(zip(*seats))
    return {"".join(map(str, k)): v for k, v in out.items()}


half = lambda m, t, f: str(Q(m - t, 2) + f)
@op("losses", N, N, COUNTS, COUNTS, Some(8, 1))
def losses(n, m, tp, fp, k): inside(m < n and len(tp) == len(fp)); shape(m, tp, k); shape(n - m, fp, k); (a, b), (c, d) = reach(m, tp, k), reach(n - m, fp, k); return [[b, c, half(m, b, c)], [a, d, half(m, a, d)]]


J = Some(6, 1)
def table(j, *ts): inside(all(len(k) == j for t in ts for k in t)); return [[(k.count("1"), v) for k, v in t.items()] for t in ts]
def won(t, k): return sum(v for c, v in t if c >= k)
@op("switch", J, Votes(), Votes(), Some(6, 1))
def switch(j, pos, neg, k): inside(k <= j); p, q = table(j, pos, neg); cost = lambda k: Q(sum(v for _, v in p) - won(p, k), 2) + won(q, k); return str(cost(k - 1) - cost(k))


words = lambda j: ["".join(w) for w in product("01", repeat=j)]
def seen(t, js): c = Counter(); [c.update({"".join(k[i] for i in js): v}) for k, v in t.items()]; return {w: c[w] for w in words(len(js))}
@op("project", J, Votes(), List(Some(5), 0, 6))
def project(j, t, js): table(j, t); inside(distinct(js) and all(i < j for i in js)); return seen(t, js)


@op("inspect", J, Votes())
def inspect(j, t):
    table(j, t); hist = [sum(v for k, v in t.items() if k.count("1") == i) for i in range(j + 1)]; S = [sum(v for k, v in t.items() for js in combinations(range(j), i) if all(k[a] == "1" for a in js)) for i in range(j + 1)]
    ok = lambda u: all(t.get(w, 0) + u * (-1)**(j - w.count("1")) >= 0 for w in words(j)); low = min(t.get(w, 0) for w in words(j) if (j - w.count("1")) % 2 == 0); high = min(t.get(w, 0) for w in words(j) if (j - w.count("1")) % 2)
    assert ok(-low) and ok(high) and not ok(-low - 1) and not ok(high + 1); return dict(hist=hist, S=S, u_range=[S[j] - low, S[j] + high])


@op("proper", J, Votes(), Votes())
def proper(j, a, b): table(j, a, b); full = "1" * j; return [all(seen(a, js) == seen(b, js) for i in range(j) for js in combinations(range(j), i)), b.get(full, 0) - a.get(full, 0)]


@op("decision", J, Votes(), Votes(), Some(6, 1), WHOLE, WHOLE)
def decision(j, pos, neg, k, t, f): inside(k <= j); p, q = table(j, pos, neg); m = sum(pos.values()); inside(t <= m and f <= sum(neg.values())); return str(Q(half(m, won(p, k), won(q, k))) - Q(half(m, t, f)))


CONTRACT = {i: Calls(i) for i in IDS}
ORACLE = guard(CONTRACT, {i: lambda a: OPS[a[0]](*whole(a[1])) for i in IDS})
K = lambda name, case, *p, src="made here": (HOME[name], f"{name}: {case}", src, [name, list(p)])


# ---- earlier cases
read = lambda f: json.loads((O / f).read_text("utf8"))
CLAIM = {c["id"]: c["expected"] for f in ("author-order", "citation-requests", "prestige-review", "editor-comments", "review-agreement") for c in read(f + "/claims.json")["claims"]}
EX, AM, RANK, HIST, PROOF, VOTE = read("editor-comments/examples.json"), read("review-agreement/claims.json")["inputs"], read("citation-ranks/inputs.json"), read("citation-ranks/histories.json"), read("citation-ranks/pairs.json"), read("citation-votes/results.json")
SIZES = [21362, [480, 378, 108, 25, 7, 2, 1], [500, 485, 310, 155, 85, 46, 24], 1711, 847]
PLUG = [[284, 188, 268, 260], [454, -129, -150, -200], [-67, 56, 15, 3], -307]
FIELDS = [(6067, 5568, 9835, [75, 25, 6, 2, 1], [30, 10, 2, 0, 0]), (4016, 1714, 7268, [55, 20, 6, 2, 0], [500, 110, 36, 10, 2]), (5725, 2501, 9916, [90, 30, 10, 2, 0], [760, 152, 45, 14, 4]), (5554, 2180, 9527, [80, 25, 8, 2, 1], [714, 155, 43, 14, 4])]
WORLD = [[rows(*f, d) for f, d in zip(FIELDS, x)] for x in ([3500, 600, 850, 797], [3300, 800, 850, 797])]
CITE, BASE, COST = [127, 195, 201, 386], VOTE["loss"]["fixed_m"]["possible"], VOTE["loss"]
SCORES = [[782, 496, 607, 921], [820, 562, 667, 932], [821, 635, 716, 940], [816, 643, 719, 940], [809, 654, 723, 941], [813, 662, 730, 942]]
NV, MV, TP, FP = VOTE["vote"]["N"], VOTE["vote"]["m"], VOTE["vote"]["tp"], VOTE["vote"]["fp"]
FIRST = [[4, -2] + [0] * 48, [[5, 1], [1, 3]] + [[3, 3]] * 48]
def year(h, t): c = Counter(); [c.update({r[t]: r[7]}) for r in h]; return [[x, c[x]] for x in sorted(c)]
def moves(h, t): c = Counter(); [c.update({(r[t], r[6]): r[7]}) for r in h]; return [[*x, c[x]] for x in sorted(c)]
def early():
    C = CLAIM; yield "contrast", CITE, int(C["CR-U"][0]); yield "floor", [*CITE, 29, "any"], int(C["CR-S"][0]); yield "floor", [*CITE, 30, "any"], int(C["CR-S"][1]); yield "floor", [*CITE, 30, "one"], int(C["CR-S"][2]); yield "floor", [*CITE, 30, "kept"], int(C["CR-S"][3])
    for k in range(29): yield "floor", [*CITE, k, "any"], 9827 - 328 * k                # the formula asserted in the first check
    yield "turning", [*CITE, "any"], 30; yield "move", [72, 94, 102, 149, 7], [*C["CR-M"][:2], int(C["CR-M"][2])]
    for a in ([0, 0, 2, 3], [1, 1, 3, 2], [1, 1, 1, 2.5], [1, 0, 0, 1]): yield "contrast", a, "invalid"
    for k in (-1, 31, True): yield "floor", [*CITE, k, "any"], "invalid"
    b = C["PV-B"]; yield "without", [FIRST[0]], dict(mean=b[0], without=b[1:] + [b[3]] * 47, signs=[1, 0, 49])
    for x, y in product((False, True), repeat=2): r = 25 - x - y; yield "compare", [FIRST[1], [x, y] + [True] * r + [False] * (48 - r)], C["PV-C"][2 * x + y]
    for f in ([False] * 50, ["0"] * 50): yield "compare", [FIRST[1], f], "invalid"
    yield "compare", [[[6, 1]] + FIRST[1][1:], [True] * 25 + [False] * 25], "invalid"
    yield "units", [176, 136, 233, [25, 106, 28, 8, 1]], [*C["EC-U"][:2], float(C["EC-U"][2])]; yield "kept", [48, 38, 17], [*C["EC-C"], 80.23, 64.58]
    yield "fewest", [[25, 106, 28, 8, 1], 176], int(C["EC-M"][0]); yield "most", [[[109, 106], [50, 64], [9, 6]]], int(C["EC-M"][1])
    F_ = [25, 106, 28, 8, 1, 109, 226, 106, 50, 114, 64, 9, 18, 6, 56, 121, 57, 88, 193, 99, 23, 42, 18, 1, 2, 2]
    for e in EX: yield "features", [e["groups"]], {"with": e["n_with"], "vector": F_}; yield "arrange", [e["groups"]], {"with": e["n_with"], "shifts": e["roster_shifts"]}
    n = C["AM-N"]; yield "sample", [AM["sample_missing"], AM["printed"]], list(map(int, n)); yield "higher", [list(AM["EXP1"].values())], C["AM-R"][:2]; yield "higher", [list(AM["EXP2"].values())], C["AM-R"][2:]
    k = C["AM-K"]; yield "kappa", [[[3, 1], [1, 3]]], k[0]; yield "filled", [[[3, 1], [1, 3]], 2], k
    for j in range(3): yield "kappa", [[[3, 1], [1 + j, 5 - j]]], k[1 + j]
    for t, z in (([[1, 0], [0, 0]], None), ([[0, 0], [0, 0]], None), ([[1, 1], [1, 1]], "0"), ([[1.5, 0], [0, 0]], "invalid"), ([[0, -1], [1, 1]], "invalid"), ([[1], [1, 2]], "invalid")): yield "kappa", [t], z
    both = [[1, 1], [1, 1], [1, 1], [1, 2], [2, 1], [2, 2], [2, 2], [2, 2]]; yield "grades", [[[1, 1]]], None; yield "grades", [both], .5
    for a, b in product((1, 2), repeat=2): yield "grades", [both + [[2, a], [2, b]]], float(Q(k[1 + (a == 1) + (b == 1)]))
    for i, x in ((0, "possible"), (1, "fails")): c = COST["fixed_m"][x]; yield "gaps", [c["tp_fp"], [1, 2]], COST["fixed_m"]["gaps"][i]
    for x in (COST["lower"], COST["upper"], COST["fixed_m"]["possible"], COST["fixed_m"]["fails"]):
        for c, r in zip(x["tp_fp"], SCORES): yield "matches", [NV, x["m"], *c, r], True
    yield "matches", [NV, 60945, 40374, -1, SCORES[-1]], False
    for k, z in VOTE["vote"]["rules"].items():
        k = int(k); yield "losses", [NV, MV, TP, FP, k], [[r["tp"], r["fp"], r["loss"]] for r in z]; yield "bounds", [MV, TP, k], [z[1]["tp"], z[0]["tp"]]; yield "bounds", [NV - MV, FP, k], [z[0]["fp"], z[1]["fp"]]
        for r in z: yield "realize", [MV, TP, k, r["tp"]], r["positive"]; yield "realize", [NV - MV, FP, k, r["fp"]], r["negative"]; yield "switch", [6, r["positive"], r["negative"], 4], r["loss3_minus_loss4"]
    for b in ([-1, 1], [1, 3], [True, 1], [1.5, 0]): yield "bounds", [2, b, 1], "invalid"
    o = VOTE["overlap"]
    for e in o["examples"].values(): yield "inspect", [6, e["positive"]], e["info"]; yield "decision", [6, e["positive"], o["negative"], 4, TP[5], FP[5]], e["loss_minus_H"]
    yield "inspect", [6, o["negative"]], o["neg_info"]; yield "proper", [6, o["examples"]["even"]["positive"], o["examples"]["odd"]["positive"]], [True, -1]
def published(): return {(HOME[k], dump([k, a])): dict(s="reject") if z == "invalid" else dict(s="ok", v=z) for k, a, z in early()}


def claims():
    """The answers that the claims print with fewer digits or that need many cases. Raises when one of them differs."""
    q = tables(*SIZES); assert q[0] == [1094, 1068] and [f"{float(100 * Q(x)):.4f}" for x in q[1:]] == CLAIM["FC-Q"]
    r = interval(*PLUG); assert [f"{residual(*PLUG):.6f}", *[f"{x / 1000:.3f}" for x in r["outward"]]] == CLAIM["FC-P"]
    w = [within(t) for t in WORLD]; assert [f"{x['within'][0]:+.5f}" for x in w] + [f"{w[0]['pooled']:.8f}"] == CLAIM["FC-W"] and w[0]["scatter"] == w[1]["scatter"]
    s = splits(FIRST[0]); assert sorted(x for x, _ in s["values"]) == sorted(CLAIM["PV-C"][:4]) and str(s["all"]) == CLAIM["PV-C"][4]
    first, reached = 0, [0, 0]
    for i, t, a, target in history():
        p = target[a]; z = fixed(moves(HIST[i], t), p); assert z[1]; first += a == 0; reached[a] += (e := extremes(year(HIST[i], t), year(HIST[i], 6), p))["open"]; assert e["open"] == (f"{i}-{2006 + t}-{p}" in PROOF)
    assert first == 72 and reached == [34, 36]
    b = [points(NV, m, SCORES) for m in range(60932, 61042)]; assert str(min(Q(x[0]) for x in b)) == COST["lower"]["bound"] and str(max(Q(x[1]) for x in b)) == COST["upper"]["bound"] and [sum(z) for z in zip(*(x[2] for x in b))] == COST["totals"]
def history():
    for i, t in product(range(12), range(6)): g = i // 6; p = RANK["table1"][g][t]; yield from ((i, t, a, (p, RANK["prose2007"][g] if t == 1 else p)) for a in (0, 1))


def cases():
    rng = random.Random(26); I = rng.randint; old = lambda name, *p: K(name, "checked before", *p, src="earlier checks")
    for k, a, _ in early(): yield old(k, *a)
    yield old("tables", *SIZES); yield old("residual", *PLUG); yield old("residual", [500, 500], [1000, -1000], [0, 0], 0); yield old("interval", *PLUG); yield old("splits", FIRST[0])
    for dd in (0, 1): yield from (old("cells", SIZES[0], m, s, dd) for m, s in zip(*SIZES[1:3]))
    for t in WORLD: yield old("within", t); yield old("margins", t)
    for f, *d in zip(FIELDS, [3500, 600, 850, 797], [3300, 800, 850, 797], [3100, 1000, 850, 797]): yield from (old("rows", *f, x) for x in d)
    for i, t, a, target in history():
        p = target[a]; x, y, key = year(HIST[i], t), year(HIST[i], 6), f"{i}-{2006 + t}-{p}"; yield old("fixed", moves(HIST[i], t), p); yield old("extremes", x, y, p)
        if key in PROOF: yield old("witness", PROOF[key], x, y, p)
    for a in ([[1, 0, 1]], [[0, 1, True]], [[0, 1, 2]]): yield old("witness", a, [[0, 1]], [[1, 1]], 500)
    for m in range(60932, 61042): yield old("points", NV, m, SCORES)
    for r in SCORES: yield old("band", NV, 60945, r)
    for a in EX:
        for at, v in ((3, 6), (4, 0), (2, 0), (0, 3), (1, 4)): bad = json.loads(json.dumps(a["groups"])); bad[0][at] = v; yield old("arrange", bad); yield old("features", bad)
    for a in ([29, 29, 107, [8] + [2] * 13 + [1] * 6], [29, 136, 97, [3] * 4 + [2] * 22]): yield old("roster", *a)
    for n in (1, 2, 3):
        for c in product(range(n + 1), repeat=3):
            for k in (1, 2, 3): yield old("bounds", n, list(c), k); yield from (old("realize", n, list(c), k, y) for y in range(n + 1))
    o = VOTE["overlap"]; t = o["examples"]["even"]["positive"]; yield from (old("project", 6, t, list(js)) for i in range(6) for js in combinations(range(6), i)); yield old("project", 6, o["negative"], [5])
    five = list(product((0, 1, 2), repeat=3)); ten = [sorted(x) for x in {tuple(sorted(x)) for x in product((0, 1, 2), repeat=4)}]; group = lambda x: [[v, x.count(v)] for v in sorted(set(x))]
    for a in sorted(ten):
        for m in ("mid", "min", "max", "dense"): yield old("scores", group(a), m)
        for b in sorted(ten):
            if all(x <= y for x, y in zip(a, b)): yield old("extremes", group(a), group(b), 500)
    # one change at a time
    t = {"00": 5, "01": 3, "10": 2, "11": 7}; first = dict(cells=[50, 480, 500, 1], ordered=[[3, 2, 1]], tables=[40, [500, 300, 200], [506, 464, 405], 1700, 791], residual=[[500, 300, 200], [100, -200, 300], [50, 60, -70], -300], interval=[[500, 300, 200], [100, -200, 300], [50, 60, -70], -300], rows=[60, 25, 95, [2, 1], [4, 2], 12], within=[[[[5, 3, 1], [2, 4, 2]], [[1, 6, 0], [3, 3, 3]]]], margins=[[[[5, 3, 1], [2, 4, 2]], [[1, 6, 0], [3, 3, 3]]]],
        contrast=[3, 10, 5, 20], shares=[3, 10, 5, 20, 25], floor=[8, 12, 9, 25, 3, "one"], turning=[8, 12, 9, 25, "any"], move=[8, 12, 9, 25, 4], least=[8, 12, 9, 25], without=[[4, -2, 0, 1]], compare=[[[5, 1], [1, 3], [2, 2], [4, 3]], [True, False, False, True]], splits=[[4, -2, 0, 1]], units=[9, 4, 6, [3, 4, 1]], kept=[48, 38, 17], fewest=[[5, 4, 2], 9], most=[[[4, 7], [5, 2]]],
        features=[[[0, 1, 2, 1, 4], [2, 3, 2, 2, 1]]], roster=[3, 5, 4, [2, 1]], rotate=[[1, 2, 1, 3], [7, 7, 8, 8], [[1, 7], [4, 4]]], arrange=[EX[0]["groups"]], sample=[[[20, 3], [15, 0]], 40], higher=[[[3, -4], [0, 5], [2, 1]]], kappa=[[[3, 1], [2, 4]]], filled=[[[3, 1], [2, 4]], 2], grades=[[[1, 1], [2, 3], [2, 2]]],
        scores=[[[3, 2], [1, 1], [7, 4]], "mid"], fixed=[[[0, 2, 3], [1, 1, 2], [2, 6, 1]], 600], extremes=[[[0, 3], [1, 2]], [[1, 2], [4, 3]], 600], witness=[[[0, 1, 2], [0, 4, 1], [1, 4, 2]], [[0, 3], [1, 2]], [[1, 2], [4, 3]], 600], matches=[600, 100, 62, 20, [756, 620, 681, 803]], band=[600, 100, [756, 620, 681, 803]], points=[600, 100, [[700, 500, 583, 744], [756, 620, 681, 803]]], gaps=[[[30, 9], [40, 12]], [1, 2]],
        bounds=[9, [5, 4, 6], 2], realize=[9, [5, 4, 6], 2, 5], losses=[30, 9, [5, 4, 6], [3, 2, 5], 2], switch=[2, t, {"01": 4, "11": 1}, 2], project=[2, t, [1, 0]], inspect=[2, t], proper=[2, t, {"00": 6, "01": 2, "10": 1, "11": 8}], decision=[2, t, {"01": 4, "11": 1}, 2, 9, 3])
    assert set(first) == set(FOR)
    for name, a in first.items():
        assert CONTRACT[HOME[name]].ok([name, a]), name
        for case, p in probes([name, a], CONTRACT[HOME[name]]): yield HOME[name], f"{name}: {case}", "probe", p
    # sizes of teams
    for n, m, s in ((1, 0, 0), (1, 1000, 0), (2, 500, 500), (2, 500, 707), (40, 0, 0), (40, 1000, 0), (400, 1, 35), (400, 2, 50), (400, 3, 50), (30000, 0, 0), (30000, 0, 5), (30000, 500, 500), (30000, 1000, 0), (2000, 0, 0), (2000, 1, 22), (2000, 1, 32), (2000, 999, 32), (2001, 500, 500)): yield K("cells", "small shares and ends", n, m, s, 0); yield K("cells", "small shares and ends", n, m, s, int(n > 1))
    r3 = lambda x: int(x * 1000 + .5)
    def printed(x, dd):
        n = sum(x); s = sum(j * c for j, c in enumerate(x, 1)); v = sum(j * j * c for j, c in enumerate(x, 1)); return [n, [r3(c / n) for c in x], [r3((c * (n - c) / (n * (n - dd)))**.5) for c in x], r3(s / n), r3(((v * n - s * s) / (n * (n - dd)))**.5)]
    for i in range(40):
        k = I(2, 7); x = [max(1, int(I(1, 900) * .4**j)) for j in range(k)]; dd = i % 2; yield K("ordered", "random", [c * (rng.random() < .8) for c in x[:-1]] + [1]); a = printed(x, dd)
        if a[0] > 1: yield K("cells", "random", a[0], a[1][0], a[2][0], dd); yield K("tables", "printed from known sizes", *a)
    for a in ([0, 0, 3], [10**6] * 7, [1], [0, 1], [0] * 7): yield K("ordered", str(a), a)
    big = lambda n, k: printed([n - (k - 1) * (n // 3 // k)] + [n // 3 // k] * (k - 1), 0)
    for a in ([2, [500, 500], [500, 500], 1500, 500], [2, [500, 500], [500, 500], 1500, 501], [10, [1000, 0], [0, 0], 1000, 0], [10, [900, 0], [300, 0], 1100, 300], [40, [500, 300, 200], [506, 464, 405], 1700, 790], [40, [500, 300], [506, 464, 405], 1700, 791], big(30000, 4), big(12000, 5), big(30000, 5), big(9000, 6)): yield K("tables", "ends and size", *a)
    # correlations between and within fields
    for i in range(60):
        k = I(1, 8); cut = sorted(rng.sample(range(1, 1000), k - 1)); p = [b - a for a, b in zip([0, *cut], [*cut, 1000])]; h = 1000 if i % 6 == 0 else 450; a, c = ([I(-h, h) for _ in p] for _ in "ac"); r = I(-1000, 1000); yield K("residual", "random", p, a, c, r); yield K("interval", "random", p, a, c, r)
    for a in ([[1000], [0], [0], 0], [[1000], [1000], [1000], 1000], [[500, 500], [1000, 1000], [0, 0], 0], [[500, 500], [1000, 999], [0, 0], 0], [[500, 500], [999, -999], [0, 0], 0], [[500, 500], [0, 0], [0, 0], 500], [[500, 501], [0, 0], [0, 0], 500], [[500, 502], [0, 0], [0, 0], 500], [[499, 499], [0, 0], [0, 0], 500], [[333] * 3, [0] * 3, [0] * 3, -1000], [[500, 500], [600, -600], [600, 600], 0], [[500, 500], [600, 600], [600, 600], 360], [[125] * 8, [350] * 8, [-350] * 8, -858], [[1000], [0], [0], -1]): yield K("residual", "ends", *a); yield K("interval", "ends", *a)
    for i in range(40):
        n, a = I(5, 400), 0; a = I(0, n); hi, lo = ([I(0, 3) for _ in range(1 + i % 5)] for _ in "hl"); c = n + I(0, n); yield K("rows", "random", n, a, c, hi, lo, I(0, max(1, c - n)))
    for a in ([0, 0, 0, [0], [0], 0], [10, 10, 10, [0], [0], 0], [10, 0, 14, [0, 0], [0, 1], 0], [10, 5, 20, [0], [0], 5], [10, 5, 20, [0], [0], 6], [10, 11, 20, [0], [0], 5], [10, 5, 9, [0], [0], 0], [10, 5, 22, [1], [1], 6], [10, 5, 24, [1], [1, 0], 6], [10**6, 5 * 10**5, 10**6, [0], [0], 0]): yield K("rows", str(a), *a)
    tab = lambda k, j, top: [[[I(0, top) for _ in range(j)] for _ in "ab"] for _ in range(k)]
    for i in range(50): t = tab(I(1, 6), I(1, 7), [3, 60, 9000][i % 3]); yield K("within", "random", t); yield K("margins", "random", t)
    for t in ([[[1, 1], [1, 1]]], [[[1, 0], [0, 1]]], [[[0, 1], [1, 0]]], [[[2, 0], [1, 0]]], [[[2, 3], [0, 0]]], [[[1, 0], [0, 0]]], [[[1], [1]]], [[[2, 0], [0, 0]], [[0, 0], [0, 2]]], [[[1, 0], [0, 0]], [[0, 1], [0, 0]]], [[[3, 1], [1, 3]], [[1, 3], [3, 1]]], [[[3, 1], [1, 3]], [[0, 0], [0, 0]]], [[[500000, 0], [0, 500000]]], [[[500000, 0], [0, 500001]]], [[[0] * 6 + [1], [1] + [0] * 6]], [[[1, 2], [3]]], [[[1, 2], [3, 4]], [[1], [2]]], [[[166667] * 2, [166666, 1]], [[1, 1], [1, 499998]]]): yield K("within", "shapes and ends", t); yield K("margins", "shapes and ends", t)
    # counts of requests
    for a in ([0, 1, 0, 1], [1, 1, 1, 1], [1, 1, 0, 1], [0, 1, 1, 1], [10**6, 10**6, 0, 10**6], [0, 10**6, 10**6, 10**6], [999999, 10**6, 10**6, 10**6], [2, 1, 0, 1], [1, 3, 2, 6]): yield K("contrast", str(a), *a); yield K("shares", str(a), *a, max(a[1], a[3])); yield K("shares", str(a), *a, 2 * 10**6); yield K("least", str(a), *a)
    def table4(top): ns, ni = I(1, top), I(1, top); return [I(0, ns), ns, I(0, ni), ni]
    for i in range(30): a = table4([20, 400, 10**6][i % 3]); yield K("contrast", "random", *a); yield K("shares", "random", *a, max(a[1], a[3]) + I(-1, 50)); yield K("least", "random", *a); yield K("move", "random", *a, I(0, a[3] - a[2] + 1)); b = table4([20, 400][i % 2]); b[0] = b[1] - b[0] // 4; yield K("least", "the first group ahead", *b); yield from (K("turning", "random", *x, rule) for x in (a, b) for rule in ("any", "one", "kept"))
    for i in range(90): yield K("floor", "random", *table4([4, 12, 40][i % 3]), I(0, [6, 8, 30][i % 3]), ("any", "one", "kept")[i // 3 % 3])
    for a, rule in product(([5, 5, 0, 5, 3], [5, 5, 5, 5, 3], [5, 5, 5, 5, 5], [5, 5, 1, 1, 1], [5, 5, 0, 1, 1], [5, 5, 0, 1, 2], [5, 5, 1, 1, 2], [5, 5, 2, 4, 4], [5, 5, 2, 4, 6], [3, 9, 0, 40, 30], [3, 9, 40, 40, 30], [3, 9, 0, 40, 0], [0, 9, 0, 40, 0], [10**6, 10**6, 0, 10**6, 30]), ("any", "one", "kept")): yield K("floor", "few records", *a, rule); yield K("turning", "few records", *a[:4], rule)
    for a in ([5, 9, 5, 5, 0], [5, 9, 5, 5, 1], [5, 9, 0, 5, 4], [5, 9, 0, 5, 5], [5, 9, 0, 1, 0], [0, 9, 0, 5, 2]): yield K("move", str(a), *a); yield K("least", str(a), *a[:4])
    # pairs
    for i in range(30): n = 2 * I(1, 25 if i % 3 else 5); p = [[I(1, 5), I(1, 5)] for _ in range(n)]; f = [True] * (n // 2) + [False] * (n // 2); rng.shuffle(f); g = [a - b for a, b in p]; yield K("compare", "random", p, f); yield K("without", "random", g); yield K("splits", "random", g)
    for g in ([0, 0], [4, -4], [4, 4], [1, 0], [4] * 50, [-4] * 50, [4] * 25 + [-4] * 25, [0] * 49 + [1], [1, 2, 3], [4] * 100, [0] * 100, [4] * 99 + [-4], [1, -1, 1, -1], [2] + [-1] * 2): yield K("without", "ends", g); yield K("splits", "ends", g)
    P = [[3, 1], [2, 5], [4, 4], [1, 5]]
    for p, f in ((P, [True, True, True, False]), (P, [True, False]), (P, [False] * 4), (P[:3], [True, False, True]), (P[:2], [False, True]), (P, [1, 0, 0, 1]), ([P[0] + [1], *P[1:]], [True, True, False, False])): yield K("compare", "flags and shapes", p, f)
    # reports
    for a in ([0, 0, 1, [1]], [1, 1, 1, [1]], [2, 1, 1, [1]], [0, 0, 0, [1]], [0, 0, 1, [0, 0]], [0, 2, 1, [1]], [3, 1, 2, [1, 15]], [3, 1, 2, [3, 13]], [3, 1, 2, [1, 7]], [3, 1, 2, [0, 7]], [3, 1, 2, [1, 1999]], [3, 1, 2, [1, 2000]], [3, 1, 2, [10**6] * 9]): yield K("units", "halves and ends", *a)
    for a in ([1, 0, 0], [1, 0, 1], [1, 5, 0], [2, 1, 3], [32, 0, 31], [32, 0, 1], [160, 0, 1], [800, 0, 1], [800, 0, 3], [10**6, 10**6, 1], [10**6, 0, 999999], [3, 3, 1]): yield K("kept", str(a), *a)
    for i in range(20): a = [I(0, 30) for _ in range(I(1, 9))]; s = sum(j * c for j, c in enumerate(a, 1)); yield K("fewest", "random", a, I(0, s)); yield K("fewest", "all", a, s); yield K("fewest", "one too many", a, s + 1); yield K("units", "random", I(0, s), I(0, 9), 9, a); yield K("kept", "random", 50 + i, I(0, 99), I(0, 50)); yield K("most", "random", [[I(0, 99), I(0, 99)] for _ in range(I(1, 20))])
    yield K("fewest", "large", [10**5] * 9, 10**6); yield K("fewest", "nothing", [0], 0); yield K("fewest", "nothing to cover", [0], 1)
    every = [[t, d, n, r] for t, d, n in product(range(3), range(4), range(1, 6)) for r in range(n + 1) if d < 3 or n == r == 2]
    for i in range(20): g = [[*x, I(1, [3, 1000][i % 2])] for x in rng.sample(every, I(1, 40))]; yield K("features", "random", g)
    for g in ([[0, 3, 2, 1, 1]], [[0, 3, 1, 1, 1]], [[0, 3, 2, 2, 1]], [[0, 0, 1, 1, 1], [0, 0, 1, 1, 2]], [[0, 0, 1, 2, 1]], [[0, 0, 5, 5, 1000]], [[1, 1, 2, 2, 88], [1, 1, 2, 0, 91]], [[1, 1, 2, 2, 88], [1, 1, 2, 0, 90]], [[1, 1, 1, 1, 176], [1, 1, 1, 0, 182]], [[0, 0, 4, 4, 44], [0, 0, 2, 0, 91]], [[0, 0, 5, 2, 88], [0, 1, 1, 1, 0], [0, 2, 1, 0, 1]], [[0, 0, 4, 2, 88], [0, 2, 1, 0, 6]]): yield K("features", "shapes", g); yield K("arrange", "shapes", g)
    for i in range(12):
        left, right, g = 176, 182, Counter()
        while left or right: r, z = min(left, I(0, 4)), min(right, I(0, 3)); n = r + z; (0 < n <= 5) and (g.update({(I(0, 2), I(0, 2), n, r): 1}), left := left - r, right := right - z)
        yield K("arrange", "random papers", [[*k, v] for k, v in g.items()])
    for i in range(20): b, c = I(0, 20), I(1, 30); e = [I(0, 3 if i % 4 else 20) for _ in range(I(0, c))]; yield K("roster", "random", b, b + I(0, 5), c, e)
    for a in ([0, 0, 0, []], [3, 3, 0, []], [3, 2, 1, []], [0, 0, 1, [1]], [0, 0, 1, [2]], [1, 1, 1, [2]], [1, 1, 1, [3]], [0, 0, 2, [0, 2]], [0, 0, 2, [1, 1, 0]], [1000, 1000, 1000, [20] * 100]): yield K("roster", "ends", *a)
    for i in range(40): n = I(1, [6, 12, 60][i % 3]); k = I(1, n); who, what = [I(0, k) for _ in range(n)], sorted(I(0, k) for _ in range(n)); yield K("rotate", "random", who, what, [[I(0, k), I(0, k)] for _ in range(I(0, 4))])
    for a in ([[1], [1], []], [[1], [1], [[1, 1]]], [[1], [1], [[1, 2], [1, 2]]], [[1, 1], [2, 2], []], [[1, 2], [3, 4], [[1, 3]]], [[1, 2], [3, 4], [[1, 3], [2, 3]]], [[1, 2, 3], [5, 5], []], [[1, 12], [21, 2], [[12, 1]]], [[11, 1], [1, 11], []], [list(range(400)), list(range(400)), [[i, i] for i in range(400)]]): yield K("rotate", "small", *a)
    # agreement
    for i in range(30):
        h = [1, 6, 400, 10**6][i % 4]; t = [[I(0, h), I(0, h)], [I(0, h), I(0, h)]]; yield K("kappa", "random", t); yield K("filled", "random", t, I(0, 20) if i % 3 else 0); yield K("grades", "random", [[I(1, 1 + i % 4), I(1, 1 + i % 4)] for _ in range(I(1, 25))]); s = [I(0, h) for _ in range(I(1, 12))]; yield K("sample", "random", [[x, I(0, x)] for x in s], I(0, 10**7)); yield K("higher", "random", [[I(-3, 3), I(-h, h)] for _ in s])
    for t in ([[0, 5], [5, 0]], [[0, 5], [0, 0]], [[5, 0], [0, 5]], [[5, 5], [0, 0]], [[5, 0], [5, 0]], [[0, 0], [0, 7]], [[10**6] * 2] * 2, [[10**6, 0], [0, 10**6]], [[0, 10**6], [10**6, 0]], [[1, 10**6], [0, 1]]): yield K("kappa", str(t), t); yield K("filled", str(t), t, 3)
    yield K("filled", "nobody", [[0, 0], [0, 0]], 1); yield K("filled", "nobody", [[0, 0], [0, 0]], 0); yield K("grades", "nobody", []); yield K("grades", "nine grades", [[i, i] for i in range(1, 10)]); yield K("grades", "never the same", [[1, 2], [2, 1]]); yield K("grades", "one grade each", [[1, 2], [1, 2]]); yield K("grades", "long", [[1, 1 + i % 9] for i in range(100)]); yield K("grades", "too long", [[1, 1]] * 101); yield K("sample", "more missing", [[3, 4]], 3); yield K("sample", "printed zero", [[3, 3], [0, 0]], 0)
    # ranks
    def draw(n, top): return [I(0, top) for _ in range(n)]
    for i in range(60):
        n = I(1, [6, 40, 400][i % 3]); top = [2, 9, 60, 10**9][i % 4]; a = draw(n, top); b = [min(10**9, v + (I(0, top) if rng.random() < .6 else 0)) for v in a]; ga, gb = group(a), group(b); rng.shuffle(ga); pairs = [[*k, v] for k, v in Counter(zip(a, b)).items()]
        yield from (K("scores", "random", ga, m) for m in ("mid", "min", "max", "dense")); e = ranked(list(zip(a, b)), 500); near_ = [min(1000, max(1, int(1000 * e[2] + .5) + s)) for s in (-1, 0, 1)] if e else [500]
        for p in near_: yield K("fixed", "random, near the value", pairs, p); yield K("witness", "random, near the value", pairs, ga, gb, p); yield K("extremes", "random, near the value", ga, gb, p)
        if n > 2: z = json.loads(json.dumps(gb)); z[0][1] += 1; yield K("witness", "another margin", pairs, ga, z, 500); yield K("extremes", "another size", ga, z, 500); yield K("extremes", "the other way round", gb, ga, 500)
    for c, p in (([[0, 0, 5], [1, 1, 5]], 1000), ([[0, 0, 5000], [1, 1, 5000]], 1000), ([[0, 0, 5001], [1, 1, 5000]], 1000), ([[0, 1, 5], [0, 1, 5]], 500), ([[0, 1, 1], [1, 1, 1], [0, 2, 1]], 500), ([[0, 3, 1], [1, 1, 1]], 1), ([[0, 1, 1], [0, 2, 1], [1, 1, 1], [1, 2, 1]], 1), ([[1, 1, 3], [1, 1, 4]], 9), ([[0, 0, 1], [0, 1, 1], [1, 1, 1]], 500), ([[0, 0, 1], [0, 1, 1], [1, 1, 1]], 501), ([[0, 0, 1], [0, 1, 1], [1, 1, 1]], 499), ([[i, i, 1] for i in range(300)], 1000)): yield K("fixed", "ends", c, p)
    # scores of six models
    def shown(n, m, t, b): a, v = t + b, n - m - b; x = m + a; y = 2 * n - x; return [max(1, r3(z)) for z in (t / a, t / m, 2 * t / x, (m * 2 * t / x + (n - m) * 2 * v / y) / n)]
    for i in range(40):
        n = [60, 600, 5000, 60000, 600000][i % 5]; m = I(n // 9, n // 3); t = I(m // 3, m - 1); b = I(1, m // 2); r = shown(n, m, t, b); yield K("matches", "the printed table", n, m, t, b, r)
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)): yield K("matches", "one off", n, m, t + d[0] * max(1, n // 2000), b + d[1] * max(1, n // 2000), r)
        for j in range(4): z = r[:]; z[j] = max(1, z[j] + rng.choice([-1, 1])); yield K("matches", "one printed digit off", n, m, t, b, z)
        yield K("band", "random", n, m, r); t2 = I(m // 4, max(m // 4, t - 1 - n // 400)); yield K("points", "random", n, m, [shown(n, m, t2, I(1, m // 2)), shown(n, m, max(1, t2 - 1), I(1, m // 2)), r][i % 2:])
    for a in ([4, 2, 1, 1, [500, 500, 500, 500]], [4, 2, 2, 0, [1000, 1000, 1000, 1000]], [4, 2, 2, 2, [500, 1000, 667, 333]], [4, 2, 0, 0, [1, 1, 1, 333]], [4, 0, 1, 1, [500] * 4], [4, 4, 1, 0, [1000, 250, 400, 400]], [4, 5, 1, 0, [500] * 4], [4, 2, 3, 0, [1000] * 4], [4, 2, 1, 3, [250] * 4], [2000, 400, 1, 1, [500, 3, 5, 446]], [2000, 400, 1, 1, [500, 2, 5, 447]], [2000, 1000, 1, 0, [1000, 1, 2, 334]], [2000, 1000, 1, 0, [1000, 2, 2, 334]]): yield K("matches", "ends", *a); (0 < a[1]) and (yield K("band", "ends", a[0], a[1], a[4]))
    yield K("points", "the same row twice", 600, 100, [[756, 620, 681, 803]] * 2); yield K("points", "the last row below", 600, 100, [[756, 620, 681, 803], [700, 500, 583, 744]]); yield K("points", "no table", 600, 100, [[756, 620, 681, 100], [756, 620, 681, 803]]); yield K("points", "no person", 600, 600, [[756, 620, 681, 803]] * 2)
    for i in range(25): yield K("gaps", "random", [[I(0, 99), I(0, 99)] for _ in range(I(2, 10))], [I(0, 9), I(1, 9)])
    for x in ([0, 1], [10000, 1], [1, 10000], [2, 4]): yield K("gaps", str(x), [[10**6, 0], [0, 10**6], [5, 7]], x)
    # votes
    for i in range(60):
        n = [1, 5, 30, 1000, 10**6][i % 5]; k = I(1, 8); c = [I(0, n) for _ in range(k)]; w_ = I(1, k); yield K("bounds", "random", n, c, w_)
        if n < 10**6: lo, hi = reach(n, c, w_); yield from (K("realize", "random, ends", n, c, w_, y) for y in sorted({lo, hi, (lo + hi) // 2, max(0, lo - 1), hi + 1})); d = [I(0, 2 * n) for _ in c]; yield K("losses", "random", 3 * n, n, c, d, w_)
    yield K("realize", "large", 10**6, [999999, 5, 500000, 0], 2, 300000); yield K("bounds", "all", 10**6, [10**6] * 8, 8); yield K("bounds", "none", 10**6, [0] * 8, 1); yield K("losses", "sizes", 9, 4, [1, 2], [1, 2, 3], 1); yield K("losses", "nobody else", 4, 4, [1, 2], [0, 0], 1); yield K("losses", "too many", 9, 4, [1, 5], [1, 2], 1); yield K("losses", "too many", 9, 4, [1, 4], [1, 6], 1)
    for i in range(40):
        j = 1 + i % 6; vote = lambda top, share: {w: I(0, top) for w in words(j) if rng.random() < share} or {"0" * j: 1}; a, b = vote([3, 900][i % 2], [1, .5][i // 2 % 2]), vote(9, .7); k = I(1, j); u = I(-2, 2); moved = {w: a.get(w, 0) + u * (-1)**(j - w.count("1")) for w in words(j)}; moved = {w: max(0, v) for w, v in moved.items()}
        yield K("switch", "random", j, a, b, k); yield K("inspect", "random", j, a); yield K("project", "random", j, a, rng.sample(range(j), I(0, j))); yield K("proper", "one step along the parity", j, a, moved); yield K("proper", "random", j, a, b); yield K("decision", "random", j, a, b, k, I(0, sum(a.values())), I(0, sum(b.values()))); yield K("decision", "ends", j, a, b, j, sum(a.values()), sum(b.values()))
    for a in ([1, {"0": 1}, []], [1, {}, []], [1, {}, [0]], [6, {"000000": 10**6, "111111": 10**6}, [0, 1, 2, 3, 4, 5]], [2, {"01": 1}, [0, 0]], [2, {"01": 1}, [2]], [2, {"01": 1, "011": 1}, [0]], [3, {"01": 1}, [0]], [7, {"0000000": 1}, [0]]): yield K("project", "ends", *a); yield K("inspect", "ends", *a[:2]); yield K("proper", "ends", a[0], a[1], a[1]); yield K("switch", "ends", a[0], a[1], {}, 1); yield K("decision", "ends", a[0], a[1], {}, a[0], 0, 0)
