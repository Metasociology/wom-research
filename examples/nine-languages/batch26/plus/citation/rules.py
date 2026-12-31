"""The nineteen claims as rules for any table of whole numbers. The original checks fix their numbers inside the program. ValueError is a rejection."""
from bisect import bisect_right
from collections import Counter
from fractions import Fraction as Q
from itertools import product
from math import ceil, comb, floor as down, sqrt


def need(ok):
    if not ok: raise ValueError("invalid")


def whole(x, high=10**6, low=0):
    need(type(x) in (int, float) and low <= x <= high and x == int(x)); return int(x)


def row(v, n):
    need(type(v) is list and len(v) == n); return v


def many(v, low, high, f=whole):
    need(type(v) is list and low <= len(v) <= high); return [f(x) for x in v]


def limits(high, low=0): return lambda x: whole(x, high, low)


def rounded(top, bottom, printed):
    """top / bottom prints as so many thousandths. Both half units are allowed."""
    return (2 * printed - 1) * bottom <= 2000 * top <= (2 * printed + 1) * bottom


def rounded_root(top, bottom, printed): return max(0, 2 * printed - 1)**2 * bottom <= 4_000_000 * top <= (2 * printed + 1)**2 * bottom


# ---- author order
def cells(n, mean, sd, minus):
    n, mean, sd, minus = whole(n, 30000, 1), whole(mean, 1000), whole(sd, 1000), whole(minus, 1); need(n > minus)
    first, last = max(0, -((1 - 2 * mean) * n // 2000)), min(n, (2 * mean + 1) * n // 2000)
    return [i for i in range(first, last + 1) if rounded_root(i * (n - i), n * (n - minus), sd)]


FACTORIAL = [2, 6, 24, 120, 720, 5040, 40320]
def ordered(sizes):
    sizes = many(sizes, 1, 7); need(any(sizes)); return str(Q(sum(k * (40320 // f) for k, f in zip(sizes, FACTORIAL)), 40320 * sum(sizes)))


def tables(n, means, sds, mean, sd):
    n, mean, sd = whole(n, 30000, 2), whole(mean, 7000), whole(sd, 3000); means, sds = many(means, 2, 7, limits(1000)), many(sds, 2, 7, limits(1000)); need(len(means) == len(sds))
    choices = [[cells(n, m, s, minus) for m, s in zip(means, sds)] for minus in (0, 1)]
    for c in choices:
        size = 1
        for x in c[1:]: size *= len(x)
        need(size <= 50000)
    counts, low, high = [0, 0], None, None
    for minus, (head, *tail) in enumerate(choices):
        for rest in product(*tail):
            x = (n - sum(rest),) + rest
            if x[0] not in head: continue
            s = sum(j * k for j, k in enumerate(x, 1)); squares = sum(j * j * k for j, k in enumerate(x, 1))
            if rounded(s, n, mean) and rounded_root(squares * n - s * s, n * (n - minus), sd):
                q = sum(k * (40320 // f) for k, f in zip(x, FACTORIAL)); counts[minus] += 1; low = q if low is None else min(low, q); high = q if high is None else max(high, q)
    return [counts, *(None if q is None else str(Q(q, 40320 * n)) for q in (low, high))]


def partition(p, a, c, r):
    p, a, c = many(p, 1, 8, limits(1000, 1)), many(a, 1, 8, limits(1000, -1000)), many(c, 1, 8, limits(1000, -1000))
    need(len(p) == len(a) == len(c) and 2 * abs(sum(p) - 1000) <= len(p)); return p, a, c, whole(r, 1000, -1000)


def residual(p, a, c, r):
    p, a, c, r = partition(p, a, c, r); between = lambda x, y: sum((1000 - k) * i * j for k, i, j in zip(p, x, y))
    va, vc = 10**9 - between(a, a), 10**9 - between(c, c); need(va > 0 < vc); return (r * 10**6 - between(a, c)) / sqrt(va * vc)


def interval(p, a, c, r):
    """Every printed number may be off by half a unit. Bounds in units of 1/8,000,000,000."""
    p, a, c, r = partition(p, a, c, r); unit = 8 * 10**9; both = (-1, 1)
    def between(x, y):
        z = [[(2000 - 2 * k - s) * (2 * i + t) * (2 * j + u) for s in both for t in both for u in both] for k, i, j in zip(p, x, y)]; return sum(map(min, z)), sum(map(max, z))
    cross, aa, cc = between(a, c), between(a, a), between(c, c); rest = [(2 * r - 1) * 4_000_000 - cross[1], (2 * r + 1) * 4_000_000 - cross[0]]; va, vc = [unit - aa[1], unit - aa[0]], [unit - cc[1], unit - cc[0]]; need(va[0] > 0 < vc[0])
    small, large = sqrt(float(va[0]) * float(vc[0])), sqrt(float(va[1]) * float(vc[1])); ends = [rest[0] / (small if rest[0] < 0 else large), rest[1] / (small if rest[1] > 0 else large)]
    return dict(cross=list(cross), rest=rest, va=va, vc=vc, ends=ends, outward=[down(ends[0] * 1000), ceil(ends[1] * 1000)])


def rows(n, a, c, high, low, d):
    n, a, c, d = map(whole, (n, a, c, d)); high, low = many(high, 1, 5), many(low, 1, 5); need(len(high) == len(low))
    def fill(people, more, tail):
        second = more - sum(j * k for j, k in enumerate(tail, 2)); out = [people - second - sum(tail), second, *tail]; need(min(out) >= 0); return out
    return [fill(a, d, high), fill(n - a, c - n - d, low)]


def fields(t):
    t = many(t, 1, 8, lambda f: [many(r, 1, 7) for r in row(f, 2)]); need(len({len(r) for f in t for r in f}) == 1 and all(sum(map(sum, f)) for f in t) and sum(sum(map(sum, f)) for f in t) <= 10**6)
    first = lambda x: sum(j * k for j, k in enumerate(x, 1)); out = []
    for a, b in t: z = [x + y for x, y in zip(a, b)]; out.append((sum(z), sum(a), first(z), sum(j * j * k for j, k in enumerate(z, 1)), first(a), z))
    return out


def corr(top, a, b): return None if a == 0 or b == 0 else top / sqrt(float(a) * float(b))


def within(t):
    per = [(u * (m - u), m * ss - v * v, m * sa - u * v, m) for m, u, v, ss, sa, _ in fields(t)]; a, b, c = (Q(0),) * 3
    for x, y, z, m in per: a += Q(x, m); b += Q(y, m); c += Q(z, m)
    return dict(within=[corr(z, x, y) for x, y, z, _ in per], pooled=corr(float(c), a, b), scatter=[float(a), float(b), float(c)])


def margins(t):
    f = fields(t); n, a, s, ss, sa = (sum(x[i] for x in f) for i in range(5)); va, vs = a * (n - a), n * ss - s * s
    return dict(n=n, sizes=[sum(k) for k in zip(*(x[5] for x in f))], first=a, total=s, both=corr(n * sa - a * s, va, vs), fields=[[m / n, corr(n * u - a * m, va, m * (n - m)), corr(n * v - s * m, vs, m * (n - m))] for m, u, v, *_ in f],
                pairs=[corr(-f[i][0] * f[j][0], f[i][0] * (n - f[i][0]), f[j][0] * (n - f[j][0])) for i in range(len(f)) for j in range(i)])


# ---- requests to cite
def four(s, ns, i, ni): s, ns, i, ni = whole(s), whole(ns, low=1), whole(i), whole(ni, low=1); need(s <= ns and i <= ni); return s, ns, i, ni
def contrast(s, ns, i, ni): s, ns, i, ni = four(s, ns, i, ni); return s * ni - i * ns


def shares(s, ns, i, ni, n):
    s, ns, i, ni = four(s, ns, i, ni); n = whole(n, 2 * 10**6, 1); need(n >= max(ns, ni)); gap = s * ni - i * ns; return [gap, f"{s}/{ns}", f"{i}/{ni}", f"{s - i}/{n}", 100 * gap / (ns * ni)]


def worst(s, ns, i, ni, k, rule):
    """The smallest contrast after exactly k changes of records of the second group. x records of a "yes" and q-x of a "no" move, z turn from yes to no and the others from no to yes."""
    if rule == "kept": x = max(1, k - ni + i); return None if x > min(k, i) or k >= ni else (s + x) * (ni - k) - (i - x) * (ns + k)
    least, best = max(int(rule == "one"), k - ni + i), None          # so many of the changed records must be a yes
    if least > min(k, i): return None
    for q in range(min(k, ni - 1) + 1):
        x = min(q, least); z = least - x; gap = s * (ni - q) - (i - x - z + k - q - z) * (ns + q)
        if best is None or gap < best: best = gap
    return best


def rule_(x): need(type(x) is str and x in ("any", "one", "kept")); return x
def floor(s, ns, i, ni, k, rule): return worst(*four(s, ns, i, ni), whole(k, 30), rule_(rule))
def turning(s, ns, i, ni, rule): v = four(s, ns, i, ni); rule_(rule); return next((k for k in range(31) if (w := worst(*v, k, rule)) is not None and w < 0), None)
def move(s, ns, i, ni, m): s, ns, i, ni = four(s, ns, i, ni); m = whole(m); need(m <= ni - i and m < ni); return [f"{s}/{ns + m}", f"{i}/{ni - m}", s * (ni - m) - i * (ns + m)]


def least(s, ns, i, ni):
    s, ns, i, ni = four(s, ns, i, ni); gap = s * ni - i * ns
    if s + i == 0: return None
    m = max(0, gap // (s + i) + 1); return m if m <= min(ni - i, ni - 1) else None


# ---- prestige
def gap(x): return whole(x, 4, -4)
def without(g): g = many(g, 2, 100, gap); s, n = sum(g), len(g); rest = [s - x for x in g]; return dict(mean=str(Q(s, n)), without=[str(Q(x, n - 1)) for x in rest], signs=[sum(x < 0 for x in rest), rest.count(0), sum(x > 0 for x in rest)])


def compare(pairs, flags):
    pairs = many(pairs, 2, 50, lambda p: [whole(x, 5, 1) for x in row(p, 2)]); need(type(flags) is list and len(flags) == len(pairs) and all(type(f) is bool for f in flags) and 2 * sum(flags) == len(flags))
    return str(Q(sum((a - b) * (1 if f else -1) for (a, b), f in zip(pairs, flags)), len(pairs) // 2))


def splits(g):
    g = many(g, 2, 50, gap); need(len(g) % 2 == 0); n = len(g) // 2; ways = [Counter() for _ in range(n + 1)]; ways[0][0] = 1
    for v in g:
        for k in range(n, 0, -1):
            for s, c in ways[k - 1].items(): ways[k][s + v] += c
    return dict(values=[[str(Q(2 * s - sum(g), n)), c] for s, c in sorted(ways[n].items())], all=sum(ways[n].values()))


# ---- editors and reviewers
def half_up(a, b): return (2 * a + b) // (2 * b)


def units(have, writers, total, sizes):
    have, writers, total, sizes = whole(have), whole(writers), whole(total), many(sizes, 1, 9); reports = sum(i * k for i, k in enumerate(sizes, 1)); need(any(sizes) and have <= reports and writers <= total and total)
    return [f"{have}/{reports}", f"{writers}/{total}", half_up(1000 * sizes[0], sum(sizes)) / 10]


def kept(a, b, c): a, b, c = whole(a, low=1), whole(b), whole(c); need(c <= a); return [f"{a + b - c}/{a + b}", f"{a - c}/{a}", half_up(10000 * (a + b - c), a + b) / 100, half_up(10000 * (a - c), a) / 100]


def fewest(sizes, need_):
    sizes, left, papers = many(sizes, 1, 9, limits(10**5)), whole(need_), 0; need(left <= sum(i * k for i, k in enumerate(sizes, 1)))
    for size in range(len(sizes), 0, -1): take = min(sizes[size - 1], -(-left // size)); papers += take; left = max(0, left - take * size)
    return papers


def most(r): return sum(min(x) for x in many(r, 1, 20, lambda x: [whole(y) for y in row(x, 2)]))


def groups(g):
    """Rows of article type, last decision, reports, reports with comments and the number of such papers."""
    def one(x): t, d, n, r, m = row(x, 5); t, d, n = whole(t, 2), whole(d, 3), whole(n, 5, 1); r = whole(r, n); need(d < 3 or n == r == 2); return t, d, n, r, whole(m, 1000, 1)
    g = many(g, 1, 60, one); need(len({x[:4] for x in g}) == len(g)); return g


def features(g):
    v, some = [0] * 26, 0
    for t, d, n, r, m in groups(g):
        some += m * (r > 0); v[n - 1] += m
        for at in (5 + 3 * t, 14 + 3 * d): v[at] += m; v[at + 1] += m * n; v[at + 2] += m * r
    return {"with": some, "vector": v}


def seats(both, start, extras, count):
    only = range(start, start + count); more = [v for k in range(max(extras, default=0)) for v, z in zip(only, extras) if z > k]; first = [*range(both), *only]; need(len(more) <= len(first)); out = []
    for j, x in enumerate(first): out += [x, *more[j:j + 1]]
    return out


def roster(both, start, count, extras): both, start, count = (whole(x, 1000) for x in (both, start, count)); extras = many(extras, 0, 200, limits(20)); need(start >= both and len(extras) <= count); return seats(both, start, extras, count)


def turn(who, what, used):
    n = len(who)
    for s in range(n):
        z = set(zip(who[s:] + who[:s], what))
        if len(z) == n and not z & used: return s
    return None


def rotate(who, what, used): f = limits(1000); who, what = many(who, 1, 400, f), many(what, 1, 400, f); need(len(who) == len(what)); return turn(who, what, set(many(used, 0, 1000, lambda x: tuple(map(f, row(x, 2))))))


def arrange(g):
    g = groups(g); paper, lists = 0, ([], [])
    for *_, n, r, m in g:
        for _ in range(m): lists[0].extend([paper] * r); lists[1].extend([paper] * (n - r)); paper += 1
    need([*map(len, lists)] == [176, 182]); a, b = seats(29, 29, [8] + [2] * 13 + [1] * 6, 107), seats(29, 136, [3] * 4 + [2] * 22, 97); s = turn(a, lists[0], set())
    if s is None: return None
    t = turn(b, lists[1], set(zip(a[s:] + a[:s], lists[0]))); return None if t is None else {"with": sum(x[4] for x in g if x[3]), "shifts": [s, t]}


# ---- agreement of reviews
def sample(r, printed):
    r, printed = many(r, 1, 50, lambda x: [whole(y) for y in row(x, 2)]), whole(printed, 10**8); need(all(m <= n for n, m in r)); n = sum(x[0] for x in r); return [n, printed, printed - n, sum(x[1] for x in r)]


def higher(r): r = many(r, 1, 50, lambda x: [whole(y, 10**6, -10**6) for y in row(x, 2)]); return [f"{sum(x[i] > 0 for x in r)}/{len(r)}" for i in (0, 1)]


def agree(a, b, c, d): n = a + b + c + d; chance = (a + b) * (a + c) + (c + d) * (b + d); return None if chance == n * n else str(Q(n * (a + d) - chance, n * n - chance))
def two(t): return [whole(x) for r in row(t, 2) for x in row(r, 2)]
def kappa(t): return agree(*two(t))
def filled(t, m): a, b, c, d = two(t); m = whole(m, 20); return [agree(a, b, c, d), *(agree(a, b, c + j, d + m - j) for j in range(m + 1))]


def grades(p):
    p = many(p, 0, 100, lambda x: [whole(y, 9, 1) for y in row(x, 2)]); n = len(p); x, y = Counter(a for a, _ in p), Counter(b for _, b in p); chance = sum(k * y[g] for g, k in x.items())
    return None if chance == n * n else (n * sum(a == b for a, b in p) - chance) / (n * n - chance)


# ---- ranks of citations
def tally(c):
    c = many(c, 1, 2000, lambda x: (whole(row(x, 2)[0], 10**9), whole(x[1], 10000, 1))); need(len({x for x, _ in c}) == len(c) and sum(k for _, k in c) <= 10000); return sorted(c)


def scores(c, mode):
    c = tally(c); need(type(mode) is str and mode in ("mid", "min", "max", "dense")); n, at, v = sum(k for _, k in c), 0, []
    for i, (x, k) in enumerate(c, 1): v.append((x, k, {"mid": 2 * at + k + 1, "min": at + 1, "max": at + k, "dense": i}[mode])); at += k
    total = sum(k * s for _, k, s in v); return [[x, n * s - total] for x, _, s in v]


def middle(c):
    """Twice the distance of each average rank from the middle rank, and the sum of squares."""
    n, at, out = sum(k for _, k in c), 0, {}
    for x, k in c: out[x] = 2 * at + k - n; at += k
    return out, sum(k * out[x]**2 for x, k in c)


def status(d, v, p):
    """-1 below, 0 inside and 1 above the numbers that print as p thousandths."""
    square = 4_000_000 * d * d; return -1 if d <= 0 or square < (2 * p - 1)**2 * v else int(square >= (2 * p + 1)**2 * v)


def linked(cells, x, y, p):
    (u, a), (v, b) = middle(x), middle(y)
    if a == 0 or b == 0: return None
    d = sum(m * u[i] * v[j] for i, j, m in cells); return [d, status(d, a * b, p), d / sqrt(float(a) * float(b))]


def joined(c):
    c = many(c, 1, 2000, lambda x: (whole(row(x, 3)[0], 10**9), whole(x[1], 10**9), whole(x[2], 10000, 1))); need(all(i <= j for i, j, _ in c) and sum(m for *_, m in c) <= 10000); x, y = Counter(), Counter()
    for i, j, m in c: x[i] += m; y[j] += m
    return c, sorted(x.items()), sorted(y.items())


def part(p): return whole(p, 1000, 1)
def fixed(c, p): p = part(p); return linked(*joined(c), p)


def extremes(x, y, p):
    x, y, p = tally(x), tally(y), part(p); need(sum(k for _, k in x) == sum(k for _, k in y)); out = {}
    for name in ("low", "high"):
        # Final counts from low to high take the smallest past counts, or the largest that are not above them.
        keys, left, pairs = [v for v, _ in x], dict(x), []
        for j, n in y:
            while n:
                k = 0 if name == "high" else bisect_right(keys, j) - 1; need(keys and k >= 0 and keys[k] <= j); i = keys[k]; m = min(n, left[i]); pairs.append((i, j, m)); left[i] -= m; n -= m
                if not left[i]: keys.pop(k)
        out[name] = linked(pairs, x, y, p)
    return None if out["low"] is None else dict(out, open=out["low"][1] <= 0 <= out["high"][1])


def witness(c, x, y, p): c, a, b = joined(c); x, y, p = tally(x), tally(y), part(p); need(a == x and b == y); return linked(c, x, y, p)


# ---- sentences and votes
def score(r): return [whole(x, 1000, 1) for x in row(r, 4)]
def fits(n, m, t, b, r):
    if not (0 < t <= m < n and 0 <= b <= n - m): return False
    v, x = n - m - b, m + t + b; y = 2 * n - x
    return rounded(t, t + b, r[0]) and rounded(t, m, r[1]) and rounded(2 * t, x, r[2]) and rounded(2 * (m * t * y + (n - m) * v * x), n * x * y, r[3])


def matches(n, m, t, b, r): n = whole(n, 600000, 2); return fits(n, *(whole(z, 10**6, -10**6) for z in (m, t, b)), score(r))


def found(n, m, r):
    out = []
    for t in range(max(1, ((2 * r[1] - 1) * m + 1999) // 2000), min(m, (2 * r[1] + 1) * m // 2000) + 1):
        b = [b for b in range(max(0, -(-2000 * t // (2 * r[0] + 1)) - t), min(n - m, 2000 * t // (2 * r[0] - 1) - t) + 1) if fits(n, m, t, b, r)]
        if b: out.append([t, b[0], b[-1], len(b)])
    return out


def people(n, m): n, m = whole(n, 600000, 2), whole(m, 600000, 1); need(m < n); return n, m
def band(n, m, r): return found(*people(n, m), score(r))


def points(n, m, r):
    n, m = people(n, m); z = [found(n, m, x) for x in many(r, 2, 6, score)]
    if not all(z): return None
    *others, last = z; need(last[0][0] > max(g[-1][0] for g in others)); quotient = lambda q: q[0] / q[1]
    low = min((max((min(((lo - r, t - u) for u, _, r, _ in g), key=quotient) for g in others), key=quotient) for t, lo, *_ in last), key=quotient)
    high = max((max((max(((hi - l, t - u) for u, l, *_ in g), key=quotient) for g in others), key=quotient) for t, _, hi, _ in last), key=quotient)
    return [str(Q(*low)), str(Q(*high)), [sum(b[3] for b in g) for g in z]]


def gaps(c, x):
    c = many(c, 2, 10, lambda z: [whole(y) for y in row(z, 2)]); u, v = whole(row(x, 2)[0], 10000), whole(x[1], 10000, 1); cost = [v * b - u * t for t, b in c]; return [str(Q(z - cost[-1], v)) for z in cost[:-1]]


def ballot(n, c, k): n, c, k = whole(n, low=1), many(c, 1, 8), whole(k, 8, 1); need(max(c) <= n and k <= len(c)); return n, c, k
def reach(n, c, k):
    c = sorted(c, reverse=True); return [max(0, *(-((( k - 1) * n - sum(c[:s])) // (s - k + 1)) for s in range(k, len(c) + 1))), min(n, *(sum(c[j:]) // (k - j) for j in range(k)))]
def bounds(n, c, k): return reach(*ballot(n, c, k))


def realize(n, c, k, y):
    n, c, k = ballot(n, c, k); y = whole(y); low, high = reach(n, c, k); need(low <= y <= high); out = Counter(); win = [min(x, y) for x in c]
    for size, votes in ((y, win), (n - y, [a - b for a, b in zip(c, win)])):
        # Every model takes the seats after those of the model before it, in a circle.
        at, arcs, cuts = 0, [], {0, size}
        for v in votes: arcs.append((at, v)); at = (at + v) % size if size else 0; cuts.add(at)
        cuts = sorted(cuts)
        for a, b in zip(cuts, cuts[1:]): out["".join(str(int((a - s) % size < v)) for s, v in arcs)] += b - a
    return dict(out)


def halves(x): return str(Q(x, 2))
def losses(n, m, tp, fp, k):
    n, m = whole(n, low=1), whole(m, low=1); need(m < n); m, tp, k = ballot(m, tp, k); rest, fp, k = ballot(n - m, fp, k); need(len(tp) == len(fp)); (a, b), (c, d) = reach(m, tp, k), reach(rest, fp, k)
    return [[b, c, halves(m - b + 2 * c)], [a, d, halves(m - a + 2 * d)]]


def votes(j, *ts):
    j = whole(j, 6, 1); need(all(type(t) is dict and all(len(k) == j and set(k) <= {"0", "1"} for k in t) for t in ts)); return j, *({k: whole(v) for k, v in t.items()} for t in ts)
def by_votes(j, t): h = [0] * (j + 1); [h.__setitem__(k.count("1"), h[k.count("1")] + v) for k, v in t.items()]; return h
def masks(j): return ["".join(x) for x in product("01", repeat=j)]
def switch(j, pos, neg, k): j, pos, neg = votes(j, pos, neg); k = whole(k, j, 1); return halves(2 * by_votes(j, neg)[k - 1] - by_votes(j, pos)[k - 1])


def project(j, t, at):
    j, t = votes(j, t); at = many(at, 0, 6, limits(j - 1)); need(len(set(at)) == len(at)); out = dict.fromkeys(masks(len(at)), 0)
    for k, v in t.items(): out["".join(k[i] for i in at)] += v
    return out


def inspect(j, t):
    j, t = votes(j, t); h = by_votes(j, t); s = [sum(v * comb(r, i) for r, v in enumerate(h)) for i in range(j + 1)]; low = [min(t.get(k, 0) for k in masks(j) if (j - k.count("1")) % 2 == odd) for odd in (0, 1)]
    return dict(hist=h, S=s, u_range=[s[j] - low[0], s[j] + low[1]])


def proper(j, a, b):
    """Two tables agree on all smaller sets when they differ by the same number with the sign of the parity."""
    j, a, b = votes(j, a, b); d = {k: b.get(k, 0) - a.get(k, 0) for k in masks(j)}; u = d["1" * j]; return [all(v == u * (-1)**(j - k.count("1")) for k, v in d.items()), u]


def decision(j, pos, neg, k, t, f):
    j, pos, neg = votes(j, pos, neg); k = whole(k, j, 1); t, f = whole(t), whole(f); need(t <= sum(pos.values()) and f <= sum(neg.values())); return halves(t - sum(by_votes(j, pos)[k:]) + 2 * (sum(by_votes(j, neg)[k:]) - f))
