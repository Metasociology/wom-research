"""Batch 22, the calculations behind 39 comparisons of studies, opened up so that they take inputs.

A request is [operation, parameters]. The targets come from fractions, 60-digit decimals and plain enumeration."""
import math, random
from collections import Counter
from decimal import Decimal, getcontext
from itertools import combinations, permutations, product
from common import *

getcontext().prec = 60
GROUP = {"foundations": "F06 F02 F08 F20 F17 F10 F11", "applications": "F15 C01 C02 C04 C05 C06 C07", "health": "C09 C23 C10 C12 C16 C15 C11", "relations": "F12 R05 R07 R08 R13 R22 R03",
         "bridges": "R23 R24 R25 R26", "comparisons": "F04 R28 R29 R30", "corrections": "R31_X03 R15 R32"}
IDS = {"1/extra." + g for g in GROUP}
HOME = {k: "1/extra." + g for g, ks in GROUP.items() for k in ks.split()}

W = lambda x: Q(repr(x))                         # the number as it is written
D = lambda x: Decimal(repr(x))
F = lambda x: float(x)
frac = lambda x: Decimal(Q(x).numerator) / Decimal(Q(x).denominator)
C = lambda hi=10**6, lo=0: Count(hi, lo)
RATE, TIE, EACH, SMALL = Row(WHOLE, C(10**6, 1)), List(Row(NAME, NAME)), List(N, 1, 50), Real(-20, 20)
OPS, FOR = {}, {}


def op(name, *ts):
    def add(f): FOR[name], OPS[name] = Row(*ts), f; return f
    return add


class Calls(T):
    """The operation decides which parameters are allowed."""
    def __init__(self, home): self.names = [k for k in FOR if HOME[k.split(".")[0]] == home]; self.first = Enum(*self.names)
    def pick(self, a): return Row(self.first, FOR[a[0]] if type(a) is list and a and type(a[0]) is str and a[0] in self.names else Row())
    def ok(self, v): return self.pick(v).ok(v)
    def swaps(self, v): return self.pick(v).swaps(v)
    def walk(self, v): return self.pick(v).walk(v)


def risk(x): return 1 / (1 + (-x).exp())
def rounded(k, n, unit): return (2 * unit * k + n) // (2 * n)      # half goes up


# ---- foundations
@op("F06.profile", Real(-10, 10), Real(-3, 3), Real(0, 5), Real(.001, .999), Real(0, 4), C(6, 1))
def _(cut, slope, at, target, spread, n):
    cut, slope, at, target, spread = map(D, (cut, slope, at, target, spread))
    mean = lambda c, t: (risk(c + slope * t - spread) + risk(c + slope * t + spread)) / 2
    lo, hi = Decimal(-60), Decimal(60)             # intercept and centre together
    for _ in range(130):
        mid = (lo + hi) / 2
        if mean(mid, at) < target: lo = mid
        else: hi = mid
    return dict(center=F(lo - cut), rates=[F(100 * mean(lo, t)) for t in range(n)], middle=F(100 * risk(lo)))


@op("F06.steps", List(WHOLE, 1))
def _(x): return [F(Q(b - a, 10)) for a, b in zip(map(int, x), map(int, x[1:]))]


@op("F02.recover", C(1000, 1), List(C(1000), 1, 6))
def _(n, tenths):
    fits, edge = ([[k for k in range(int(n) + 1) if test(abs(Q(1000 * k, int(n)) - int(t)))] for t in tenths] for test in (lambda d: d < Q(1, 2), lambda d: d == Q(1, 2)))
    return dict(fits=fits, boundary=edge, total=sum(f[0] for f in fits) if all(len(f) == 1 for f in fits) else None)


@op("F02.splits", Row(*[C(40)] * 3), C(120))
def _(freq, long):
    a, b, c = map(int, freq); inside(c and a + b)
    rows = [list(r) for r in product(range(a + 1), range(b + 1), range(c + 1)) if sum(r) == long]
    return dict(count=len(rows), total=a + b + c, splits=rows, gaps=[F(g) for g in sorted({Q(r[2], c) - Q(r[0] + r[1], a + b) for r in rows})])


@op("F08.bounds", List(Row(C(10**6, 2), Real(0, 100)), 1, 6), Real(0, 1000), Real(0, 10), Real(0, 1))
def _(targets, coef, half, step):
    inside(W(coef) > W(half) and all(W(y) > W(step) for _, y in targets))
    b = [[(frac((W(coef) - s * W(half)) / (W(y) + s * W(step)))).ln() / D(int(n)).ln() for s in (1, -1)] for n, y in targets]
    return dict(bounds=[list(map(F, r)) for r in b], low=F(max(r[0] for r in b)), high=F(min(r[1] for r in b)))


@op("F08.curve", Real(.01, 1000), Real(.2, 3), List(C(10**6, 1), 1, 6))
def _(coef, b, ns): return dict(at=[F(D(coef) * (-D(b) * D(int(n)).ln()).exp()) for n in ns], cutoff=F((D(coef).ln() / D(b)).exp()))


@op("F08.deviations", Real(.01, 1000), List(Real(.2, 3), 1, 4), List(Row(C(10**6, 1), Real(0, 1000)), 1, 6))
def _(coef, bs, seen): return [[F(abs(D(coef) * (-D(b) * D(int(n)).ln()).exp() - D(v))) for b in bs] for n, v in seen]


@op("F20.reports", Row(*[Opt(Flag())] * 4), Flag())
def _(known, nested):
    rows = [r for r in product((False, True), repeat=4) if all(k is None or k == v for k, v in zip(known, r)) and not (nested and (r[1] and not r[0] or r[3] and not r[2]))]
    f = lambda ka, ra, kb, rb: ({(True, True)} == {(ka, ra), (kb, rb)}, any(x == y == True for x, y in ((ka, kb), (ra, rb))), True in (ka, ra) and True in (kb, rb))
    out = [f(*r) for r in rows]
    return dict(rows=list(map(list, rows)), outcomes=list(map(list, out)), counts=[sum(o[i] for o in out) for i in range(3)], differ=[list(r) for r in rows if f(*r)[1] != f(*r)[2]], distinct=[list(o) for o in sorted(set(out))])


@op("F20.openings", List(NAME))
def _(x): return len(set(x))


def known_pairs(edges, n):
    inside(all(i < n and j < n and i != j for i, j in edges) and distinct([frozenset(map(int, e)) for e in edges])); return [tuple(map(int, e)) for e in edges]
PAIRS, JOB = List(Row(C(20), C(20))), Opt(C(20))


@op("F17.contacts", PAIRS, List(JOB), List(JOB))
def _(edges, jobs, areas):
    inside(len(jobs) == len(areas) and None not in jobs and None not in areas); e = known_pairs(edges, len(jobs))
    return len([1 for i, j in e if areas[i] == areas[j]]) - len([1 for i, j in e if areas[i] == areas[j] and jobs[i] == jobs[j]])


@op("F17.assignments", C(5, 1), PAIRS, List(JOB, 0, 12), List(C(20), 0, 12))
def _(k, edges, jobs, areas):
    inside(len(jobs) == len(areas) and jobs.count(None) <= 4); e = known_pairs(edges, len(jobs)); out = []
    for fill in product(range(int(k)), repeat=jobs.count(None)):
        rest = iter(fill); j = [next(rest) if v is None else v for v in jobs]; out.append(sum(areas[a] == areas[b] and j[a] != j[b] for a, b in e))
    return dict(counts=out, distinct=sorted(set(out)))


@op("F10.rates", List(RATE, 1, 20), List(RATE, 1, 20))
def _(rows, base):
    inside(len(rows) == len(base) and all(a <= n for a, n in rows + base)); n = lambda r: sum(int(x[1]) for x in r)
    own = lambda r: Q(sum(int(x[0]) for x in r), n(r)); std = sum(Q(int(a), int(m)) * int(w) for (a, m), (_, w) in zip(rows, base)) / n(base)
    return dict(overall=F(own(rows)), standardized=F(std), change=F(std - own(base)), each=[F(Q(int(a), int(m))) for a, m in rows])


@op("F11.joint", List(Row(*[Opt(Enum("yes", "yes*", "no"))] * 2)))
def _(rows):
    n = Counter(map(tuple, rows)); return dict(both=sum(v for k, v in n.items() if None not in k), strict=n["yes", "yes"], inclusive=sum(n[a, b] for a in ("yes", "yes*") for b in ("yes", "yes*")))


@op("F11.block", C(30), Row(*[C(8)] * 3), Row(*[C(8)] * 3), C(8))
def _(n, position, tie, k):
    p, t = ([s for s, c in zip((2, 1, 0), m) for _ in range(int(c))] for m in (position, tie)); k = int(k)
    inside(k <= len(p) and k <= len(t) and len(p) + len(t) - k <= n)
    found, layer = set(), {(tuple(map(int, position)), tuple(map(int, tie)), 0, 0)}     # pair the rows one at a time
    for _ in range(k):
        layer = {(tuple(v - (a == i) for a, v in enumerate(l)), tuple(v - (b == j) for b, v in enumerate(r)), s + (i == j == 0), q + (i < 2 and j < 2)) for l, r, s, q in layer for i in range(3) for j in range(3) if l[i] and r[j]}
    return [list(x) for x in sorted({(s, q) for *_, s, q in layer})]


@op("F11.totals", List(List(Row(C(20), C(20)), 1, 12), 0, 6))
def _(blocks):
    t = {(0, 0)}
    for b in blocks: t = {(a + int(c), x + int(d)) for a, x in t for c, d in b}
    return dict(totals=[list(x) for x in sorted(t)], strict=sorted({a for a, _ in t}), inclusive=sorted({b for _, b in t}))


# ---- applications
@op("F15.open", List(NAME), TIE)
def _(names, direct):
    s = set(names); return len({frozenset(p) for p in product(s, s) if p[0] != p[1]} - {frozenset(p) for p in direct})


@op("F15.followups", List(Row(NAME, WHOLE), 0, 5), List(Row(WHOLE, NAME), 0, 5), List(Row(WHOLE, NAME, NAME)))
def _(requests, referrals, direct):
    inside(distinct([r[0] for r in requests]) and distinct([r[1] for r in referrals]) and len(referrals) <= len(requests))
    return sorted(sum(any(t > sent and who == p and what == topic for t, p, what in direct) for (topic, _), (sent, who) in zip(m, referrals))
                  for m in permutations(requests, len(referrals)) if all(asked < sent for (_, asked), (sent, _) in zip(m, referrals)))


@op("C01.ratio", Real(0, 1e6), Real(0, 1e6), Real(0, 1e6))
def _(b, se, h):
    b, se, h = W(b), W(se), W(h); inside(min(b, se) > h); return dict(ratio=F(b / se), range=[F((b - h) / (se + h)), F((b + h) / (se - h))])


@op("C02.scores", List(Row(NAME, NAME), 1, 20), SHARE, Flag(), List(NAME, 1, 8))
def _(credits, alpha, repeat, asked):
    e = list(map(tuple, credits)) if repeat else list(dict.fromkeys(map(tuple, credits))); who = {p for x in e for p in x}
    inside(set(asked) <= who and all(a != b for a, b in e)); far = reach(sorted(who), set(e)); inside(not any((a, b) in far and (b, a) in far for a, b in e))
    walks, total = {p: Q(p == p) for p in who}, {p: Q(1) for p in who}
    for _ in range(len(who)):                       # walks of one step more, each weighted by a further alpha
        walks = {p: W(alpha) * sum(walks[b] for a, b in e if a == p) for p in who}; total = {p: total[p] + walks[p] for p in who}
    return [F(total[p]) for p in asked]


@op("C02.odds", List(SMALL, 0, 10), SHARE)
def _(changes, base):
    inside(0 < base < 1); s = sum(map(W, changes)); r = frac(s).exp(); o = D(base) / (1 - D(base)) * r
    return dict(log_odds_change=F(s), odds_ratio=F(r), new_pct=F(100 * o / (1 + o)))


@op("C04.retention", WHOLE, C(10**6, 1), SMALL)
def _(kept, n, coef): inside(kept <= n); return dict(calculated_pct=F(Q(100 * int(kept), int(n))), hazard_ratio=F(D(coef).exp()))


@op("C04.histories", C(40), List(C(40), 1, 7))
def _(people, waves):
    people = int(people); states, final = {(people, 0)}, set()     # nobody seen yet, seen once
    for i, total in enumerate(map(int, waves)):
        coming = set()
        for never, once in states:
            many = people - never - once
            for new, second in product(range(min(never, total) + 1), range(min(once, total) + 1)):
                if not 0 <= total - new - second <= many: continue
                coming.add((never - new, once + new - second))
                if i == len(waves) - 1 and never == new: final.add((many + second, new))
        states = coming
    return [list(x) for x in sorted(final)]


@op("C05.top", List(NAME, 1, 12), TIE, List(NAME), C(12), Flag())
def _(roster, ties, other, k, dense):
    inside(distinct(roster) and distinct(other) and set(roster) == set(other)); new = dict(zip(roster, other)); e = edges(roster, ties, True)
    def top(e):
        n = Counter(b for _, b in e); rank = lambda v: 1 + (len({x for x in n.values() if x > n[v]}) if dense else sum(x > n[v] for x in n.values())); return {v for v in n if rank(v) <= k}
    a, b = top(e), top({(new[x], new[y]) for x, y in e})
    return dict(incoming=sorted(Counter(b for _, b in e).values(), reverse=True), first=sorted(a), second=sorted(b), both=sorted(a & b))


@op("C05.between", List(NAME, 0, 7), TIE)
def _(roster, ties):
    inside(distinct(roster)); e = edges(roster, ties, True); out = {v: Q(0) for v in roster}
    for s, t in permutations(roster, 2):
        for size in range(len(roster) - 1):          # every ordered choice of people in between
            paths = [m for m in permutations([p for p in roster if p not in (s, t)], size) if all(x in e for x in zip((s, *m), (*m, t)))]
            if paths:
                for m in paths:
                    for v in m: out[v] += Q(1, len(paths))
                break
    return [F(out[v]) for v in roster]


@op("C06.inflow", List(WHOLE), WHOLE, C(10**6, 1))
def _(reported, hidden, cut):
    inside(all(x >= cut for x in reported)); n, s, h, c = len(reported), int(sum(reported)), int(hidden), int(cut)
    return dict(origins_at_threshold=n, origins_with_arrivals=[n, n + h * (c > 1)], students=[s, s + h * (c - 1)])


@op("C06.minimum", C(20000, 1), List(C(1000, 1), 1, 5))
def _(total, scales):
    up = lambda x: -(-x.numerator // x.denominator); return [next(n for n in range(int(total) + 1) if Q(up(Q(100 * n, int(total)) * int(s)), int(s)) >= 1) for s in scales]


@op("C06.scores", List(Row(NAME, NAME, WHOLE)), WHOLE, Real(-1, 1), List(NAME, 0, 8), Flag())
def _(flows, cut, beta, asked, incoming):
    inside(all(a != b for a, b, _ in flows) and distinct([(a, b) for a, b, _ in flows])); e = [(a, b) if incoming else (b, a) for a, b, n in flows if n >= cut]
    return [F(sum(b == v for _, b in e) + W(beta) * sum(b == v and y == a for _, y in e for a, b in e)) for v in asked]


@op("C06.qualify", List(WHOLE), WHOLE)
def _(row, cut): return len([x for x in row if x >= cut])


@op("C07.net", Count(), Count())
def _(a, b): return int(a) - int(b)


# ---- health
@op("C09.gaps", List(Row(N, N), 1, 20), Real(0, 100))
def _(pairs, half): d = [W(a) - W(b) for a, b in pairs]; return dict(differences=list(map(F, d)), minimum_first=F(d[0] - 2 * W(half)))


@op("C09.partial", Real(-1e6, 1e6), Real(1e-3, 1e6), C(10**6, 3))
def _(b, se, n): t = D(b) / D(se); return F(t / (t * t + int(n) - 2).sqrt())


@op("C23.sizes", Row(C(10**6, 1), C(10**6, 1)), WHOLE)
def _(first, later): a, b = map(int, first); return dict(printed_gap=abs(a - b), size_ratios=[F(Q(int(later), x)) for x in (a, b)], possible_overlap=[0, int(min(a, b, later))])


@op("C23.rate", WHOLE, WHOLE)
def _(acts, chances): inside(acts <= chances); return share(int(acts), int(chances))


@op("C10.contrast", N, Real(.001, 100), N, Real(.001, 100), Real(.01, 100), List(Real(-1, 1), 0, 10))
def _(a, sa, b, sb, z, rs):
    d, sa, sb, z = W(a) - W(b), W(sa), W(sb), W(z); v = [sa**2 + sb**2 - 2 * W(r) * sa * sb for r in rs]
    return dict(difference=F(d), absolute_z=[F(frac(abs(d)) / frac(x).sqrt()) if x else None for x in v], critical_rho=F((sa**2 + sb**2 - (d / z)**2) / (2 * sa * sb)))


@op("C12.reverse", List(Real(-1e6, 100), 1, 20))
def _(cut): inside(all(x < 100 for x in cut)); return dict(remaining=[F(100 - W(x)) for x in cut], reversed=[F(100 * W(x) / (100 - W(x))) for x in cut])


@op("C16.bounds", List(N, 1, 10), N, Real(0, 1e6), Real(0, 1e6))
def _(terms, reference, sa, sb):
    c, sa, sb = sum(map(W, terms)), W(sa), W(sb)
    return dict(change=F(c), reference_contrast=F(W(reference) + c), se=[F(abs(sa - sb)), F(sa + sb)], cap=F(abs(c) / abs(sa - sb)) if sa != sb else None)


@op("C16.overlap", WHOLE, C(3 * 10**6), WHOLE)
def _(n, three, last):
    a = three - 2 * n; inside(0 <= a <= n and last <= n); a, b, n = int(a), int(last), int(n); return [[x, a - x, b - x] for x in (min(a, b), max(0, a + b - n))]


@op("C15.roles", List(Row(Enum("child", "association"), Enum("monthly", "fortnightly"))))
def _(contacts): return int(["child", "fortnightly"] in contacts) + int(any(r == "association" for r, _ in contacts))


@op("C15.curves", C(100), C(10), C(30, 1), C(30), List(C(50), 0, 8))
def _(a, step, hi, at, times):
    inside(at < hi); out = []
    for t in times: y = [int(a) * d - d * d + int(step) * int(t) * d for d in range(int(hi) + 1)]; out.append([[d for d, v in enumerate(y) if v == max(y)], y[int(at) + 1] - y[int(at)]])
    return out


@op("C11.means", List(List(C(100), 1, 30), 1, 20), C(30))
def _(rows, least): inside(all(len(r) >= least for r in rows)); return [F(avg([Q(int(sum(r)), len(r)) for r in rows])), F(Q(int(sum(map(sum, rows))), sum(map(len, rows))))]


@op("C11.values", List(SMALL, 0, 10), SMALL)
def _(cuts, shift): return [F((D(shift) - D(c)).exp()) for c in cuts]


@op("C11.interval", Real(0, 1000), Real(0, 100), SMALL, Real(0, 10))
def _(p, hp, b, hb): inside(W(p) > W(hp)); p, hp, b, hb = map(D, (p, hp, b, hb)); return [F((p - hp).ln() - b - hb), F((p + hp).ln() - b + hb)]


# ---- relations
@op("F12.gaps", List(Row(C(1000), Flag(), Opt(Enum("low", "high")))), Flag())
def _(jobs, mixed):
    base = avg([p for p, f, h in jobs if f and h is None]); helped = [(p, h) for p, f, h in jobs if h and (mixed or not f)]; pick = lambda k: avg([p for p, h in helped if h == k])
    return dict(route=num(less(avg([p for p, _ in helped]), base)), helper=num(less(pick("high"), pick("low"))))


@op("R05.tables", C(400, 2), *[C(100)] * 4, C(400))
def _(n, everyone, strongs, among, others, asked):
    n = int(n); fits = [[[k for k in range(m + 1) if rounded(k, m, 100) == p] for m in range(1, n)] for p in (among, others)]
    rows = [[s, a, b] for s in range(1, n) for a in fits[0][s - 1] for b in fits[1][n - s - 1] if rounded(a + b, n, 100) == everyone and a + b and rounded(a, a + b, 100) == strongs]
    s = [r[0] for r in rows]; return dict(candidates=rows, count=len(rows), low=min(s, default=None), high=max(s, default=None), asked=s.count(asked))


@op("R05.sum", List(WHOLE))
def _(x): return int(sum(x))


@op("R07.status", *[WHOLE] * 4)
def _(talk, through, first, last): inside(talk < first <= last); return "conflict" if last <= through else "compatible" if first > through else "unknown"


@op("R07.flows", List(Row(*[NAME] * 4)), List(NAME), NAME, NAME)
def _(events, kinds, sender, receiver): return len([1 for a, r, s, t in events if [a, s, t] == ["transfer", sender, receiver] and r in kinds])


@op("R08.losses", C(4, 2), List(C(7)), List(C(7)))
def _(g, within, cross):
    g = int(g); side = lambda i: i // g; perms = [p for p in permutations(range(2 * g)) if g < 4 or all((side(p[0]) == side(0)) == (side(i) == side(j)) for i, j in enumerate(p))]
    w = [p for p in perms if all(i != j and side(i) == side(j) for i, j in enumerate(p))]; c = [p for p in perms if all(side(i) != side(j) for i, j in enumerate(p))]
    within, cross = tuple(map(int, within)), tuple(map(int, cross)); inside(within in w and cross in c); lost = lambda old, new: sum(x != y for x, y in zip(old, new))
    n = Counter((lost(within, x), lost(cross, y)) for x in w for y in c); return {f"{a},{b}": v for (a, b), v in sorted(n.items())}


@op("R08.counts", C(3000, 1), *[C(1000)] * 3)
def _(n, *rates): n = int(n); a, b, c = ([k for k in range(n + 1) if rounded(k, n, 1000) == r] for r in rates); return [[i, j, n - i - j] for i in a for j in b if n - i - j in c]


@op("R13.adjusted", SHARE, SHARE)
def _(seen, chance): inside(chance < 1); x = 100 * (W(seen) - W(chance)) / (1 - W(chance)); return dict(pct=F(x), rounded=F(Q((x * 10**6 + Q(1, 2)).__floor__(), 10**6)))


@op("R13.mass", *[SHARE] * 3, Real(-1, 1))
def _(p, chance, seen, better):
    p, c, a, k = map(W, (p, chance, seen, better)); inside(p != Q(1, 2)); q = (c - 1 + p) / (2 * p - 1)
    def cells(x): both = (x - 1 + p + q) / 2; r = [both, p - both, q - both, x - both]; inside(min(r) >= 0); return [100000 * v for v in r]
    x, y = cells(a), cells(c + k * (1 - c)); return dict(p2=F(q), tables=[list(map(F, x)), list(map(F, y))], shifted=F(sum(abs(i - j) for i, j in zip(x, y)) / 2))


@op("R13.marks", List(List(BIT)))
def _(rows): r = [int(sum(x)) for x in rows]; return dict(rows=r, total=sum(r))


@op("R13.change", SMALL)
def _(b): return F(100 * (D(b).exp() - 1))


SIGN = Row(*[Enum("+", "-", "ns", "?")] * 2)
@op("R22.compare", List(SIGN), List(SIGN))
def _(table, prose):
    inside(len(table) == len(prose)); out = []; flip = str.maketrans("+-", "-+")
    for swap, invert in product((0, 1), repeat=2):
        pairs = [(r[1 - i] if swap else r[i], p[i]) for r, p in zip(table, prose) for i in (0, 1) if p[i] != "?"]; pairs = [(x.translate(flip) if invert else x, y) for x, y in pairs]
        same, blank = sum(x == y for x, y in pairs), sum(x == "?" for x, _ in pairs); out.append([same, len(pairs) - same - blank, blank])
    return out


@op("R03.weights", List(SHARE, 1, 6), List(SHARE), C(3), List(SHARE, 1, 10))
def _(levels, known, missing, other):
    inside(len(known) + missing > 0); b = avg(map(W, other)); a = [avg(map(W, (*known, *x))) for x in product(levels, repeat=int(missing))]
    return dict(range=[F(min(a)), F(max(a))], counts=[sum(v < b for v in a), sum(v == b for v in a), sum(v > b for v in a)], other=F(b))


@op("R03.variance", List(C(1000), 2, 50))
def _(ages):
    m = avg(ages); ss = sum((x - m)**2 for x in ages); v = [ss / len(ages), ss / (len(ages) - 1)]
    return dict(variances=list(map(F, v)), sd=[F((frac(x).sqrt() * 1000 + Decimal(".5")).to_integral_value("ROUND_FLOOR") / 1000) for x in v])


# ---- bridges
WAY = Enum("higher", "lower")
@op("R23.compare", List(Opt(Row(WAY, WAY))), List(Enum("higher", "lower", "unclear")))
def _(reported, codes): inside(len(reported) == len(codes)); return [None if r is None else c != "unclear" and (r[0] == r[1]) == (c == "higher") for r, c in zip(reported, codes)]


@op("R23.tally", List(List(Row(NAME, NAME))), NAME)
def _(waves, who):
    for w in waves: edges({p for x in w for p in x}, w, True)
    e = [x for w in waves for x in w]; got, sent = [a for a, b in e if b == who], [b for a, b in e if a == who]; return [len(got), len(sent), len(set(got)), len(set(sent))]


@op("R24.friend", Opt(C(6, 1)))
def _(x): return None if x is None else x in (4, 5, 6)


@op("R24.contrast", N, N, Real(0, 1e6), Real(0, 1e6))
def _(ego, alter, a, b):
    d, a, b = W(ego) - W(alter), W(a), W(b); lo, hi = abs(a - b), a + b; return dict(egoMinusAlter=F(d), se=[F(lo), F(hi)], absRatio=[F(abs(d) / x) if x else None for x in (hi, lo)])


@op("R25.turnover", C(10**6, 1), *[WHOLE] * 3)
def _(total, seen, same, swapped):
    inside(swapped <= same <= seen <= total); total, seen, same, swapped = map(int, (total, seen, same, swapped)); changed = seen - same + swapped; pct = lambda a, b: F(Q(100 * a, b)) if b else None
    return dict(sameNames=same - swapped, differentSize=seen - same, changed=changed, sameSizePct=pct(swapped, same), completePct=pct(changed, seen), missing=total - seen, allPctIfMissingBinary=[pct(changed, total), pct(changed + total - seen, total)])


@op("R25.lists", C(12), C(12))
def _(k, pool): inside(k <= pool); k, pool = int(k), int(pool); n = Counter(sum(x < k for x in s) for s in combinations(range(pool), k)); return [n[i] for i in range(k + 1)]


@op("R26.capped", List(WHOLE, 2, 20), Real(0, 100))
def _(counts, weighted):
    c = list(map(int, counts)); n = sum(c); p = Q(100 * c[-1], n) if n else None; return dict(people=n, nominations=sum(i * x for i, x in enumerate(c)), unweightedPct=num(p), weightedMinusUnweightedPp=None if p is None else F(W(weighted) - p))


@op("R26.changes", List(NAME, 0, 7), List(NAME), List(NAME), Opt(Flag()), Opt(Flag()))
def _(universe, before, after, more1, more2):
    inside(all(map(distinct, (universe, before, after))) and set(before + after) <= set(universe))
    def possible(shown, more): hidden = sorted(set(universe) - set(shown)); return [set(shown) | set(x) for k in range(len(hidden) + 1) for x in combinations(hidden, k) if more is None or more == (k > 0)]
    return sorted({len(x ^ y) for x in possible(before, more1) for y in possible(after, more2)})


# ---- comparisons
@op("F04.unions", C(1000), C(1000))
def _(a, b): return sorted({len(set(range(int(a))) | set(range(s, s + int(b)))) for s in range(int(a) + 1)})


@op("R28.paths", C(4, 1))
def _(n): return [[[int(e in order[:k]) for e in range(int(n))] for k in range(int(n) + 1)] for order in permutations(range(int(n)))]


@op("R29.concentration", List(Real(0, 1e9), 2, 30))
def _(x):
    v = list(map(W, x))
    if not any(v): return None
    s = [avg([a / (a + b) if a + b else None for j, b in enumerate(v) if j != i and a + b]) for i, a in enumerate(v)]; return F(avg([(q - Q(1, 2))**2 for q in s]))


@op("R30.losses", List(N, 0, 50))
def _(e): return [F(sum(abs(W(x)) for x in e)), F(sum(W(x)**2 for x in e))]


# ---- corrections
@op("R31_X03.increment", SHARE, SHARE, Row(*[Flag()] * 4))
def _(reduced, full, same): inside(all(same) and reduced <= full); return F(W(full) - W(reduced))


@op("R15.times", List(List(SMALL, 1, 10), 0, 10))
def _(terms): return [F(frac(sum(map(W, t))).exp()) for t in terms]


@op("R15.months", SMALL, Real(-1, 1), Real(0, 80), List(Row(Real(-.05, .05), C(10**6, 1)), 1, 6))
def _(cut, slope, age, ways):
    t = [W(c) * W(age)**2 / int(s) for c, s in ways]; return dict(ageTerm=list(map(F, t)), months=[F(frac(W(cut) + W(slope) * W(age) + x).exp()) for x in t])


@op("R32.risk", Real(0, 100), SHARE)
def _(rr, base): inside(base > 0 and rr > 0 and W(rr) * W(base) <= 1); return [F(100 * W(rr) * W(base)), F(100 * (W(rr) - 1) * W(base))]


@op("R32.range", List(Row(N, N, N), 1, 20))
def _(rows): inside(all(lo <= hi for _, lo, hi in rows)); return [[F(W(lo) - W(f)), F(W(hi) - W(f))] for f, lo, hi in rows]


CONTRACT = {i: Calls(i) for i in IDS}
def whole(t, v):
    """3.0 stands for 3 where the contract asks for a whole number."""
    if isinstance(t, Opt): return None if v is None else whole(t.t, v)
    if isinstance(t, Count): return int(v)
    if isinstance(t, List): return [whole(t.t, x) for x in v]
    return [whole(x, y) for x, y in zip(t.ts, v)] if isinstance(t, Row) else v
def answer(a): return OPS[a[0]](*whole(FOR[a[0]], a[1]))
ORACLE = guard(CONTRACT, {i: answer for i in IDS})
def published(): return {}


# The inputs that the original programs hold. whole.py puts the answers to these together and compares them with the original output.
YES, HALF = ("yes", "yes*", "no"), (0, .5, .75, 1)
HELP = ([*"ABCDEFG"], [[p, q] for p in "EFG" for q in "ABC"] + [["D", "A"], ["B", "D"], ["C", "D"]])
CREDITS = [["A", "X"]] * 3 + [["B", "Y"], ["B", "Z"], ["X", "U"], ["X", "V"], ["X", "W"]]
FLOWS = [["U", "P", 5], ["V", "P", 6], ["P", "A", 5], ["Q", "B", 9], ["U", "A", 4]]
LATER = [["transfer", "expenses", "A", "B"], ["request", "stay", "A", "B"], ["promise", "stay", "B", "A"], ["withdraw", "stay", "B", "A"]]
JOBS = [[45, True, None], [55, True, None], [30, False, "low"], [60, False, "high"], [85, True, "high"]]
SEEN = [["higher", "higher"], ["higher", "higher"], None, ["higher", "higher"], ["higher", "higher"], ["lower", "lower"]]
WAVES = [["AE", "BE", "EC"], ["AE", "BE", "EC"], ["AE", "CE", "EB"]]
EDGES, BLOCKS = [[0, 2], [2, 1], [2, 3], [3, 0]], [(13, (5, 1, 0), (1, 1, 4), 4), (7, (2, 0, 0), (0, 1, 0), 1), (7, (2, 0, 1), (1, 2, 0), 2), (4, (1, 0, 0), (1, 0, 0), 1)]
PAIRED = [("yes", "yes"), ("yes", "no"), ("yes", "no"), ("yes*", "no"), ("yes", "yes*"), ("yes", "yes*"), ("yes", "yes"), ("yes", "yes")]
APPROVED = ([[8, 10], [4, 10]], [[15, 16], [1, 4]], [[10, 10], [6, 10]])
BLOCKED = [[[0, 0], [0, 1], [0, 2], [1, 1], [1, 2]], [[0, 1]], [[0, 1], [0, 2], [1, 1], [1, 2]], [[1, 1]]]
BASE = [
    *[("F06.profile", -2.305, .407, .57, .144, s, 3) for s in (0, .2, .25)], ("F06.steps", [118, 167, 231]), ("F02.recover", 54, [167, 556, 278]), ("F02.recover", 64, [391, 453, 125, 31]), ("F02.splits", [9, 30, 15], 10),
    ("F08.bounds", [[24, .75], [276, .12]], 8.4, .005, .005), ("F08.curve", 8.4, .76, [24, 276]), ("F08.curve", 8.4, .78, [24, 276]), ("F08.curve", 8.401, .76, [24, 276]), ("F08.deviations", 8.4, [.76, .78], [[50, .4289], [100, .2554], [150, .188], [200, .1506]]),
    ("F20.reports", [None] * 4, False), ("F20.reports", [None] * 4, True), ("F20.reports", [True, False, None, True], False), ("F20.openings", ["X", "X"]), ("F20.openings", ["X", "Y"]),
    *[("F17.assignments", k, EDGES, [0, 1, None, None], a) for k, a in ((2, [0] * 4), (3, [0] * 4), (2, [0, 0, 1, 2]))], *[("F10.rates", r, APPROVED[0]) for r in APPROVED],
    ("F11.joint", PAIRED), ("F11.joint", PAIRED[:6] + [("yes", "no")] + PAIRED[7:]), *[("F11.block", *b) for b in BLOCKS], ("F11.totals", BLOCKED),
    *[("F15.followups", [["X", 1], ["Y", 2]], [[t, "B"], [4, "C"]], [[5, "B", "X"], [6, "C", "Y"]]) for t in (3, 2)], ("F15.open", [*"ABCD"], []), ("F15.open", [*"ABCD"], [["A", "B"]]), ("C01.ratio", 2.58, 1.96, .005),
    *[("C02.scores", CREDITS, a, r, ["A", "B"]) for a, r in ((.25, False), (.25, True), (.5, False))], ("C02.scores", CREDITS, 1 / 3, False, ["A", "B"]), ("C02.odds", [.163, 1.224, .359], .01),
    ("C04.retention", 32, 105, -.103), ("C04.histories", 37, [0, 1, 4, 6, 13, 29]), ("C05.top", *HELP, [*"DEFABCG"], 3, True), ("C05.top", *HELP, [*"DEFABCG"], 3, False), ("C05.between", *HELP),
    ("C06.inflow", [12], 2, 5), ("C06.minimum", 10000, [1, 10, 100]), *[("C06.scores", FLOWS, 5, b, ["A", "B"], True) for b in (-.25, 0, .25)], ("C06.scores", FLOWS, 5, .25, ["A", "B"], False), ("C06.qualify", [12], 5), ("C06.qualify", [4, 4, 4], 5), ("C07.net", 11784, 12397),
    ("C09.gaps", [[1.41, 1.19], [1.14, 1.14]], .005), ("C09.partial", -83.17, 24.24, 39), ("C23.sizes", [8782, 8732], 3105), ("C23.rate", 0, 0), ("C23.rate", 0, 4), ("C10.contrast", -.151, .035, -.053, .039, 1.96, [0, .5]),
    ("C12.reverse", [67, 59, 73]), ("C12.reverse", [15, -35, 50]), ("C16.bounds", [.4819, -.444], .3596, .056, .0859), ("C16.bounds", [.4819, -.444, .0001], .3596, .05605, .08585), ("C16.overlap", 3642, 9746, 2816),
    ("C15.roles", [["child", "fortnightly"]] * 3), ("C15.roles", [["child", "monthly"]] * 3), ("C15.roles", [["association", "monthly"]]), ("C15.curves", 7, 2, 8, 3, [0, 1]), ("C11.means", [[1] * 3, [4] * 5], 3), ("C11.values", [3.83, 3.47], 1.894), ("C11.interval", .207, .0005, 1.894, .0005),
    ("F12.gaps", JOBS, False), ("F12.gaps", JOBS, True), ("R05.sum", [31, 74, 40, 143, 40]), *[("R05.tables", n, 62, 63, 72, 50, 177) for n in (328, 334, 344)], *[("R07.status", 3, 6, a, b) for a, b in ((4, 6), (6, 7), (7, 8))], ("R07.flows", LATER, ["stay", "expenses"], "A", "B"),
    *[("R07.flows", LATER + x, ["stay"], *w) for x in ([], [["transfer", "stay", "B", "A"]], [["transfer", "stay", "A", "B"]]) for w in ("AB", "BA")], ("R08.counts", 2140, 697, 257, 46), ("R08.losses", 3, [1, 2, 0, 4, 5, 3], [3, 4, 5, 0, 1, 2]),
    ("R13.adjusted", .66, .526), ("R13.adjusted", .67, .526), ("R13.adjusted", .665, .5255), ("R13.mass", .37, .526, .66, .32), ("R13.marks", [[1, 1, 1], [0, 0, 1], [1, 1, 0], [0, 0, 0]]), ("R13.change", -.305),
    ("R22.compare", [["+", "ns"], ["+", "ns"], ["-", "+"], ["-", "ns"]], [["ns", "+"], ["ns", "+"], ["+", "-"], ["+", "?"]]), ("R03.weights", HALF, [1], 2, [.5, .5, .75]), ("R03.variance", [20, 30]), ("R03.variance", [20, 20, 30, 30, 32]),
    ("R23.compare", SEEN, ["higher", "higher", "unclear", "lower", "lower", "higher"]), ("R23.compare", SEEN, ["unclear", "unclear", "higher", "higher", "higher", "lower"]), ("R23.tally", [[[*p] for p in w] for w in WAVES], "E"), ("R23.tally", [[[*p[::-1]] for p in w] for w in WAVES], "E"),
    *[("R24.friend", x) for x in (1, 2, 3, 4, 5, 6, None)], ("R24.contrast", .1, .01, .01, .03), ("R24.contrast", .07, .14, .04, .01), ("R25.turnover", 2261, 2213, 780, 627), ("R25.lists", 2, 4), ("R26.capped", [73, 334, 498, 570, 501, 1029], 36.8),
    *[("R26.changes", [*"ABCDEF"], [*"ABCDE"], [*"BCDEF"], a, b) for a, b in ((None, None), (True, True), (False, False), (False, True))], ("F04.unions", 399, 399), ("F04.unions", 0, 2), ("R28.paths", 2),
    *[("R29.concentration", x) for x in ([10, 20, 40], [20, 40, 80], [0, 0, 10], [0, 0, 0, 10], [0, 0, 0], [0, 0, 10, 20], [1, 1], [0, 1])], ("R30.losses", [1, -1, 1]), ("R30.losses", [0, 0, 2.5]),
    *[("R31_X03.increment", x, .58, [True] * 4) for x in (.4, .55, .58)], ("R15.times", [[-.14], [.49], [-.06], [.49, -.06], [.49, .06]]), ("R15.months", 4.76, -.06, 40, [[.05, 1000], [.001, 1]]), ("R32.risk", 2.44, .05), ("R32.risk", 2.44, .1), ("R32.range", [[3.87, 2., 3.], [1.97, 1.5, 2.]])]

# Inputs that the original programs try and refuse, and inputs of the earlier runs in other languages.
OLD = [("C07.net", None, 1), ("C07.net", 0, 0), ("C07.net", 1, 0), ("C06.inflow", [4], 0, 5), ("C06.inflow", [5], -1, 5), ("C06.inflow", [], 1, 0), ("C06.inflow", [], 0, 5), ("C06.inflow", [5, 12], 2, 5), ("C06.inflow", [], 1, 1), ("C12.reverse", [0]), ("C12.reverse", [-100]), ("C12.reverse", [100]),
       ("C16.bounds", [1], 0, 1, 1), ("C16.bounds", [1], 0, 0, -1), ("R24.friend", 0), ("R24.friend", 7), ("R24.friend", 3.5), ("R24.friend", "4"), ("R24.friend", True), ("R29.concentration", [0]), ("R29.concentration", [-1, 2]), ("R29.concentration", [False, 1]),
       ("R31_X03.increment", .58, .4, [True] * 4), ("R31_X03.increment", -.01, .58, [True] * 4), ("R31_X03.increment", .4, 1.01, [True] * 4), ("R31_X03.increment", None, .58, [True] * 4), *[("R31_X03.increment", .4, .58, [i != j for j in range(4)]) for i in range(4)],
       ("R32.risk", 2.44, 0), ("R32.risk", 2.44, .5), ("C16.overlap", 3642, 9746, 2816)]


def cases():
    K = lambda k, name, *a: (HOME[k.split(".")[0]], f"{k} {name}", "new", json.loads(json.dumps([k, list(a)])))
    for k, *a in BASE: yield (*K(k, "as printed", *a)[:2], "references", K(k, "", *a)[3])
    for k, *a in OLD: yield (*K(k, "tried by the original", *a)[:2], "references", K(k, "", *a)[3])
    first = {}
    for k, *a in BASE: first.setdefault(k, a)
    assert set(first) | {"F17.contacts"} == set(OPS), set(OPS) ^ set(first)
    first["F17.contacts"] = [EDGES, [0, 1, 2, 3], [0, 0, 0, 1]]
    for k, a in [*first.items(), ("F15.open", [["A", "B", "C"], [["A", "B"], ["C", "B"]]])]:
        i, a = HOME[k.split(".")[0]], json.loads(json.dumps(a))
        for name, p in probes(a, FOR[k]): yield i, f"{k} {name}", "probe", [k, p]
        for path, t, v in nodes(FOR[k], a):
            if type(v) is str: yield i, f"{k} probe word in a list at " + ".".join(map(str, path)), "probe", [k, put(a, path, [v])]
    for i in sorted(IDS):
        for a in (["constructor", []], ["__proto__", [1]], ["", []], [None, []], [["C07.net"], [1, 2]], [7, []]): yield i, "not an operation " + dump(a), "new", a
        k = next(o for o in OPS if HOME[o.split(".")[0]] != i); yield i, "an operation of another item", "new", [k, json.loads(json.dumps(first[k]))]
    yield from more(K)


def more(K):
    B = lambda **k: k
    # printed decimals whose binary difference falls on the wrong side
    for a, b, h in ((.3, .4, .3), (.4, .3, .3), (.3, .3, .1), (.1, .1, .1), (1e-3, 1e-3, 0), (2, .7, .1), (5, .3, .2)): yield K("C01.ratio", "a step near the value", a, b, h)
    for p in ((.144, 0), (.856, .2), (.5, 1), (.5, 0), (.999, 4), (.001, 4), (.999, 0), (.7, 3.5)): yield K("F06.profile", f"target {p}", -2.305, .407, .57, p[0], p[1], 3)
    yield K("F06.profile", "a falling slope", 1.5, -.9, 3.25, .4, .75, 6); yield K("F06.profile", "no slope", 0, 0, 0, .25, 1, 2)
    yield K("F06.steps", "one share", [118]); yield K("F06.steps", "falling and level", [231, 118, 118, 0, 1000])
    for n, t in ((200, [5, 125, 995]), (400, [1, 2, 3]), (1, [0, 500, 1000]), (1000, [0, 7, 1000]), (3, [333, 667, 500]), (80, [12, 13, 988]), (7, [142, 143, 144])): yield K("F02.recover", f"out of {n}", n, t)
    for f, l in (([9, 30, 15], 0), ([9, 30, 15], 54), ([9, 30, 15], 55), ([0, 3, 2], 4), ([3, 0, 2], 4), ([0, 0, 2], 1), ([3, 2, 0], 1), ([1, 1, 7], 5), ([2, 2, 2], 3), ([1, 1, 1], 1)): yield K("F02.splits", f"{f} and {l}", f, l)
    yield K("F08.bounds", "one point and no rounding", [[24, .75]], 8.4, 0, 0); yield K("F08.bounds", "a step as large as the reading", [[24, .1]], 8.4, .005, .1); yield K("F08.bounds", "a step as large as the coefficient", [[24, .1]], .3, .3, 0)
    yield K("F08.bounds", "no common exponent", [[2, 5], [100, .01], [10**6, 3]], 8.4, .1, .001); yield K("F08.bounds", "curves that rise", [[2, 50], [3, 99.5]], 1, .5, .5)
    for c, b in ((1, 1), (.01, 3), (1000, .2), (8.4, .2), (.5, .5)): yield K("F08.curve", f"{c} and {b}", c, b, [1, 2, 10**6]); yield K("F08.deviations", f"{c} and {b}", c, [b, .2, 3], [[1, c], [2, 0], [10**6, 1000]])
    for r in product((False, True), repeat=4): yield K("F20.reports", "one person's answers", list(r), sum(r) % 2 == 0)
    for r in ([None, True, False, None], [False, True, None, None], [None, None, None, True], [True, None, True, None]): yield K("F20.reports", "some answers missing", r, False); yield K("F20.reports", "some answers missing, nested", r, True)
    yield K("F20.openings", "none", []); yield K("F20.openings", "case and accents", ["x", "X", "\u00e9", "e\u0301", "X", "1", "01"])
    yield K("F17.contacts", "nobody", [], [], []); yield K("F17.contacts", "nobody but a tie", [[0, 1]], [], []); yield K("F17.contacts", "both ways", [[0, 1], [1, 0]], [0, 1], [0, 0]); yield K("F17.contacts", "a self tie", [[0, 0]], [0, 1], [0, 0])
    yield K("F17.contacts", "unknown area", [[0, 1]], [0, 1], [0, None]); yield K("F17.contacts", "a stranger", [[0, 2]], [0, 1], [0, 0]); yield K("F17.contacts", "lengths apart", [[0, 1]], [0, 1, 1], [0, 0]); yield K("F17.contacts", "floats", [[0.0, 1.0]], [1.0, 2], [3, 3.0]); yield K("F17.contacts", "float and whole alike", [[0, 1]], [1.0, 1], [3, 3.0])
    yield K("F17.assignments", "nothing unknown", 3, [[0, 1]], [0, 1], [0, 0]); yield K("F17.assignments", "nobody", 3, [], [], []); yield K("F17.assignments", "four unknown", 3, [[0, 1], [1, 2], [2, 3], [3, 0], [0, 2]], [None] * 4, [1, 1, 1, 1]); yield K("F17.assignments", "five unknown", 2, [], [None] * 5, [1] * 5)
    yield K("F17.assignments", "a job outside the categories", 2, [[0, 1], [1, 2]], [9, None, 1], [0, 0, 0])
    yield K("F10.rates", "more approved than applied", [[5, 4]], [[1, 2]]); yield K("F10.rates", "one group", [[1, 3]], [[2, 7]]); yield K("F10.rates", "lengths apart", [[1, 3], [1, 2]], [[2, 7]]); yield K("F10.rates", "large", [[999999, 10**6], [1, 10**6], [0, 1]], [[1, 10**6], [10**6, 10**6], [1, 1]]); yield K("F10.rates", "base more approved than applied", [[1, 3]], [[8, 7]])
    yield K("F11.joint", "nothing", []); yield K("F11.joint", "every pair", [[a, b] for a in (*YES, None) for b in (*YES, None)])
    for b in ((0, (0, 0, 0), (0, 0, 0), 0), (5, (2, 1, 0), (0, 0, 2), 0), (4, (2, 1, 0), (0, 0, 2), 0), (3, (1, 1, 1), (1, 1, 1), 3), (10, (0, 0, 1), (0, 1, 0), 1), (10, (0, 1, 0), (0, 0, 1), 1), (3, (1, 1, 1), (1, 1, 1), 4), (30, (8, 8, 8), (8, 8, 8), 8), (24, (8, 8, 8), (0, 8, 0), 8), (23, (8, 8, 8), (0, 8, 0), 8), (9, (3, 0, 3), (3, 0, 3), 5), (6, (0, 2, 3), (2, 0, 2), 3), (10, (1, 1, 5), (1, 1, 5), 6), (8, (0, 0, 4), (4, 0, 0), 4), (9, (2, 1, 5), (1, 2, 4), 7)): yield K("F11.block", str(b), *b)
    yield K("F11.totals", "no blocks", []); yield K("F11.totals", "repeats", [[[1, 1], [1, 1], [0, 2]], [[2, 0], [0, 2]]]); yield K("F11.totals", "an empty block", [[[1, 1]], []]); yield K("F11.totals", "out of order", [[[9, 1], [1, 9], [1, 10]], [[0, 0], [10, 0]]])
    yield K("F15.open", "nobody", [], []); yield K("F15.open", "repeats, both ways, self and strangers", ["A", "B", "A", "C"], [["B", "A"], ["A", "B"], ["C", "C"], ["Z", "A"], ["Z", "Y"]]); yield K("F15.open", "accents", ["\u00e9", "e\u0301", "E"], [["\u00e9", "E"]])
    R = lambda name, *a: K("F15.followups", name, *a)
    yield R("nothing", [], [], []); yield R("requests that nobody was referred for", [["X", 1], ["Y", 2], ["Z", 3]], [[4, "B"]], [[5, "B", "Y"]]); yield R("more referrals than requests", [["X", 1]], [[3, "B"], [4, "C"]], []); yield R("at the same moment", [["X", 1], ["Y", 2]], [[2, "B"], [2, "C"]], [])
    yield R("direct contact at the moment of referral", [["X", 1], ["Y", 2]], [[3, "B"], [4, "C"]], [[3, "B", "X"], [4, "C", "Y"], [5, "C", "X"]]); yield R("a topic twice", [["X", 1], ["X", 2]], [[3, "B"]], []); yield R("a person twice", [["X", 1], ["Y", 2]], [[3, "B"], [4, "B"]], [])
    yield R("the same contact twice", [["X", 1], ["Y", 1]], [[2, "B"], [3, "C"]], [[4, "B", "X"], [5, "B", "X"], [9, "C", "X"], [9, "C", "Y"]]); yield R("five", [[c, i] for i, c in enumerate("VWXYZ")], [[i + 3, c] for i, c in enumerate("abcde")], [[9, "a", "V"], [9, "b", "W"], [9, "e", "Z"], [5, "c", "X"]])
    S = lambda name, *a: K("C02.scores", name, *a)
    yield S("a circle", [["A", "B"], ["B", "C"], ["C", "A"]], .5, False, ["A"]); yield S("two people both ways", [["A", "B"], ["B", "A"]], .5, True, ["A"]); yield S("a person with himself", [["A", "A"]], .5, True, ["A"]); yield S("a stranger", CREDITS, .5, True, ["A", "Q"]); yield S("no weight", CREDITS, 0, True, ["A", "X", "W"])
    yield S("diamonds", [["A", "B"], ["A", "C"], ["B", "D"], ["C", "D"], ["D", "E"], ["D", "F"], ["E", "G"], ["F", "G"], ["A", "G"]], .3, True, [*"ABCDEFG"]); yield S("a long line", [[str(i), str(i + 1)] for i in range(12)], 1, False, ["0", "5", "12", "0"]); yield S("a circle that nobody asks about", [["A", "B"], ["C", "D"], ["D", "C"]], .5, False, ["A"])
    yield K("C02.odds", "no change", [], .5); yield K("C02.odds", "written sum of nought", [.3, -.2, -.1], .5); yield K("C02.odds", "far", [20, 20, 5], .001); yield K("C02.odds", "far down", [-20, -15], .999); yield K("C02.odds", "certain", [1], 1)
    yield K("C04.retention", "nobody", 0, 1, 0); yield K("C04.retention", "everybody", 7, 7, -20); yield K("C04.retention", "more than all", 8, 7, 0)
    for n, w in ((3, [3]), (3, [2]), (3, [2, 2]), (3, [1, 1]), (5, [2, 3, 1]), (0, [0]), (0, [0, 0, 0]), (4, [4, 4, 4]), (4, [5]), (6, [2, 0, 3, 2]), (12, [3, 5, 2, 7]), (40, [10, 0, 30, 5]), (9, [9, 0]), (2, [1, 1, 0])): yield K("C04.histories", f"{n} people, {w}", n, w)
    T_ = lambda name, *a: K("C05.top", name, *a); z = [*"ABC"]
    for k in (0, 1, 2, 7):
        for d in (True, False): yield T_(f"first {k}, {d}", *HELP, [*"GFEDCBA"], k, d)
    yield T_("nobody named", z, [], z, 3, True); yield T_("a name missing after the change", z, [], ["A", "B", "D"], 3, True); yield T_("a name twice", ["A", "A"], [], ["A", "A"], 3, True); yield T_("the same tie twice", z, [["A", "B"], ["A", "B"]], z, 3, True); yield T_("a self tie", z, [["A", "A"]], z, 3, True)
    yield T_("order by code point", WIDE + ["z"], [[WIDE[0], WIDE[1]], [WIDE[1], WIDE[0]]], WIDE + ["z"], 3, True)
    G = lambda name, *a: K("C05.between", name, *a)
    yield G("nobody", [], []); yield G("a line", [*"ABCDE"], [["A", "B"], ["B", "C"], ["C", "D"], ["D", "E"]]); yield G("a ring", [*"ABCDE"], [["A", "B"], ["B", "C"], ["C", "D"], ["D", "E"], ["E", "A"]]); yield G("two ways of the same length", [*"ABCDE"], [["A", "B"], ["A", "C"], ["B", "D"], ["C", "D"], ["D", "E"]]); yield G("a stranger", [*"AB"], [["A", "Z"]])
    yield G("both ways", [*"ABCD"], [["A", "B"], ["B", "A"], ["B", "C"], ["C", "B"], ["C", "D"], ["D", "C"]])
    yield K("C06.inflow", "a threshold of one", [1, 2], 3, 1); yield K("C06.inflow", "just below", [4, 5], 0, 5); yield K("C06.inflow", "large", [10**6] * 3, 10**6, 10**6); yield K("C06.minimum", "small totals", 1, [1, 2, 1000]); yield K("C06.minimum", "every scale", 700, [1, 2, 3, 7, 1000]); yield K("C06.minimum", "exactly one percent", 20000, [1000, 1, 200])
    yield K("C06.scores", "back and forth", [["A", "B", 5], ["B", "A", 5], ["B", "C", 7]], 5, .3, ["A", "B", "C", "Z"], True); yield K("C06.scores", "back and forth, outgoing", [["A", "B", 5], ["B", "A", 5], ["B", "C", 7]], 5, .3, ["A", "B", "C", "Z"], False); yield K("C06.scores", "a pair twice", [["A", "B", 5], ["A", "B", 9]], 5, .3, ["B"], True)
    yield K("C06.scores", "to itself", [["A", "A", 5]], 5, .3, ["A"], True); yield K("C06.scores", "nothing", [], 0, -1, ["A"], True); yield K("C06.qualify", "none", [], 5); yield K("C06.qualify", "nought", [0, 1], 0)
    yield K("C07.net", "largest", 2**53 - 1, 0); yield K("C07.net", "largest down", 0, 2**53 - 1); yield K("C07.net", "too large", 2**53, 0); yield K("C07.net", "floats", 3.0, 5)
    yield K("C09.gaps", "written differences", [[.3, .1], [1.1, 1], [1e9, .1], [-1e9, 1e9]], .1); yield K("C09.gaps", "none", [], .1)
    for b, s, n in ((0, 1, 3), (1e6, .001, 3), (1e-3, 1e6, 10**6), (2, 1, 2), (-2, 4, 5)): yield K("C09.partial", f"{b} {s} {n}", b, s, n)
    yield K("C23.sizes", "the second larger", [10, 30], 20); yield K("C23.sizes", "later larger", [7, 3], 100); yield K("C23.sizes", "nobody later", [7, 7], 0); yield K("C23.rate", "all", 4, 4); yield K("C23.rate", "more than all", 5, 4); yield K("C23.rate", "acts without a chance", 1, 0); yield K("C23.rate", "a third", 1, 3)
    X = lambda name, *a: K("C10.contrast", name, *a)
    yield X("equal errors that move together", .5, .1, .2, .1, 1.96, [1, -1, .999999]); yield X("unequal errors that move together", .5, .3, .2, .1, 1.96, [1, -1]); yield X("no difference", .1, .3, .1, .1, 2, [0, 1]); yield X("written difference", .3, .3, .1, .1, 2, [.1]); yield X("no correlation asked", 1, 1, 2, 1, 1, [])
    yield K("C12.reverse", "near everything", [99.9, 99.9999, 99.999999, 1e-9, -1e6]); yield K("C12.reverse", "one is everything", [5, 100]); yield K("C12.reverse", "none", [])
    yield K("C16.bounds", "errors that differ by a hair", [.3, -.2, -.1], .1, .3, .1); yield K("C16.bounds", "no change", [0], 0, 1, 2); yield K("C16.bounds", "errors of nought", [2], 1, 0, 0); yield K("C16.bounds", "written errors alike", [2], 1, .1, .1); yield K("C16.bounds", "tenths", [.7, -.1], .2, .7, .6)
    for a in ((10, 25, 7), (10, 20, 7), (10, 30, 10), (10, 31, 7), (10, 19, 7), (10, 25, 11), (0, 0, 0), (10, 23, 4)): yield K("C16.overlap", str(a), *a)
    yield K("C15.roles", "nobody", []); yield K("C15.roles", "both", [["child", "monthly"], ["child", "fortnightly"], ["association", "fortnightly"]]); yield K("C15.curves", "at the ends", 0, 1, 5, 0, [0, 1, 20]); yield K("C15.curves", "nowhere to go", 7, 2, 3, 3, [0]); yield K("C15.curves", "no times", 7, 2, 8, 7, []); yield K("C15.curves", "one step", 1, 0, 1, 0, [0, 5])
    yield K("C11.means", "too few answers", [[1, 2], [1, 2, 3]], 3); yield K("C11.means", "one person", [[1, 2, 2]], 0); yield K("C11.means", "an empty list", [[], [1]], 0); yield K("C11.means", "thirds", [[0, 0, 1], [100, 7, 7, 7, 1], [1]], 1); yield K("C11.values", "none", [], 0); yield K("C11.values", "far", [20, -20], -20); yield K("C11.values", "written difference", [.3, .1], .3)
    yield K("C11.interval", "a step as large as the value", .1, .1, 1, 0); yield K("C11.interval", "no steps", 1, 0, 0, 0); yield K("C11.interval", "close to its step", .3, .2, 0, .1)
    yield K("F12.gaps", "nobody", [], True); yield K("F12.gaps", "no helper of low standing", [[45, True, None], [60, False, "high"]], False); yield K("F12.gaps", "only mixed", [[45, True, "low"], [60, True, "high"]], False); yield K("F12.gaps", "only mixed, kept", [[45, True, "low"], [60, True, "high"]], True); yield K("F12.gaps", "neither route", [[45, False, None], [60, True, None], [61, False, "low"]], True)
    for a in ((2, 50, 100, 100, 0, 1), (2, 0, 0, 0, 0, 1), (10, 50, 50, 50, 50, 5), (40, 13, 20, 38, 8, 7), (200, 1, 50, 1, 0, 100), (8, 13, 100, 25, 0, 4), (8, 12, 100, 25, 0, 4), (30, 100, 50, 100, 100, 15), (3, 67, 50, 100, 50, 1), (97, 62, 63, 72, 50, 50)): yield K("R05.tables", str(a), *a)
    yield K("R05.sum", "nothing", []); yield K("R05.sum", "large", [10**6] * 40)
    for a in ((3, 6, 3, 6), (3, 6, 5, 4), (3, 6, 6, 6), (3, 3, 4, 5), (3, 1, 4, 5), (0, 9, 9, 10), (0, 0, 1, 1), (0, 5, 0, 0)): yield K("R07.status", str(a), *a)
    yield K("R07.flows", "nothing", [], [], "A", "B"); yield K("R07.flows", "the same event twice", [["transfer", "stay", "A", "B"]] * 2 + [["transfer", "Stay", "A", "B"], ["Transfer", "stay", "A", "B"], ["transfer", "stay", "a", "B"], ["transfer", "stay", "B", "A"]], ["stay", "stay"], "A", "B"); yield K("R07.flows", "to oneself", [["transfer", "x", "A", "A"]], ["x"], "A", "A")
    for a in ((2, [1, 0, 3, 2], [2, 3, 0, 1]), (2, [1, 0, 3, 2], [3, 2, 1, 0]), (2, [0, 1, 3, 2], [2, 3, 0, 1]), (2, [1, 0, 3, 2], [1, 0, 3, 2]), (3, [2, 0, 1, 4, 5, 3], [5, 3, 4, 2, 1, 0]), (3, [1, 0, 2, 4, 5, 3], [3, 4, 5, 0, 1, 2]), (3, [1, 1, 0, 4, 5, 3], [3, 4, 5, 0, 1, 2]), (3, [1, 2, 0, 4, 5, 3], [3, 3, 5, 0, 1, 2]), (4, [1, 0, 3, 2, 5, 6, 7, 4], [4, 5, 6, 7, 3, 2, 1, 0]), (3, [1, 2, 0], [3, 4, 5])): yield K("R08.losses", str(a), *a)
    for a in ((3, 333, 333, 333), (3, 333, 334, 333), (1, 0, 1000, 0), (2000, 1, 999, 1), (2000, 0, 1, 1000), (3000, 333, 333, 334), (2500, 100, 200, 700), (7, 143, 286, 571), (2000, 500, 499, 2)): yield K("R08.counts", str(a), *a)
    for a in ((1, 0), (0, 0), (1, .999), (0, .9), (.5, .5), (.3, .1), (.7, .7), (1, 1), (.123456, .7), (0, .999999)): yield K("R13.adjusted", str(a), *a)
    # The sixth place exactly in the middle, and the floats on both sides of it. The middle goes up, also below nought.
    middle = random.Random(13)
    for _ in range(60):
        c = middle.choice((0, .5, .2, .75, .9, .96, .999, .526)); n = middle.randint(-10**middle.randint(1, 7), 10**middle.randint(1, 7))
        o = float(W(c) + (Q(n) + Q(1, 2)) / 10**8 * (1 - W(c)))
        if not 0 < o < 1: continue
        for x in (o, math.nextafter(o, 0), math.nextafter(o, 1)): yield K("R13.adjusted", "the middle of the sixth place", x, c)
    for _ in range(40):          # chance next to one, where the difference magnifies every digit
        c = 1 - middle.uniform(1, 10) * 10.0 ** -middle.randint(3, 15); o = min(1.0, max(0.0, c + (1 - c) * middle.uniform(-1, 1)))
        yield K("R13.adjusted", "chance next to one", o, c)
    for o in (.8998085474999999, .9009550374999999): yield K("R13.adjusted", "a decimal that double.Parse in C# reads one step off", o, .9)
    for a in ((.37, .526, .66, 1), (.37, .526, .66, 0), (.37, .526, .66, -.5), (.5, .5, .5, 0), (.6, .52, 1, 1), (.6, .52, .52, 0), (.6, .6, .8, .1), (.6, .4, .4, 0), (.6, .4, .3, 0), (.3, .7, .7, .1), (.3, .7, .6, 0), (0, .5, .5, 0), (1, .25, .25, 0), (1, .25, .26, 0), (.7, .3, .3, 0), (.7, .29, .3, 0), (.2, .32, .9, 0), (.2, .32, 1, 0), (.4, .52, .2, 0), (.4, .52, .19, 0), (.9, .82, .8, -.1)): yield K("R13.mass", str(a), *a)
    yield K("R13.marks", "nothing", []); yield K("R13.marks", "rows of several lengths", [[], [1], [0, 1, 1]])
    for b in (0, 1e-9, -1e-9, 20, -20, .1): yield K("R13.change", str(b), b)
    A = ("+", "-", "ns", "?")
    yield K("R22.compare", "nothing", [], []); yield K("R22.compare", "every pair", [[a, b] for a in A for b in A for _ in A], [[c, d] for c in A for d in A for _ in A]); yield K("R22.compare", "lengths apart", [["+", "-"]], []); yield K("R22.compare", "unknown in both", [["?", "?"], ["?", "+"]], [["?", "+"], ["?", "?"]])
    yield K("R03.weights", "nothing missing", HALF, [.1, .2, .3], 0, [.2]); yield K("R03.weights", "nothing known", [.1, .2], [], 3, [.1, .2]); yield K("R03.weights", "nothing at all", HALF, [], 0, [.5]); yield K("R03.weights", "tenths", [.1, .2, .7], [.1], 1, [.15, .1, .2]); yield K("R03.weights", "a level twice", [.5, .5], [1], 2, [.5, 1, 0]); yield K("R03.weights", "tenths and thirds", [.1, .3], [.1, .1], 1, [.1])
    yield K("R03.variance", "all alike", [7, 7, 7]); yield K("R03.variance", "one", [7]); yield K("R03.variance", "far", [0, 1000]); yield K("R03.variance", "round deviation", [1, 2, 3, 4, 5, 6, 7])
    U = ("higher", "lower")
    yield K("R23.compare", "every pair", [r for r in ([a, b] for a in U for b in U) for _ in range(3)] + [None] * 3, [*U, "unclear"] * 5); yield K("R23.compare", "lengths apart", [None], []); yield K("R23.compare", "nothing", [], [])
    yield K("R23.tally", "nothing", [], "E"); yield K("R23.tally", "never named", [[["A", "B"]], []], "E"); yield K("R23.tally", "twice in a survey", [[["A", "E"], ["A", "E"]]], "E"); yield K("R23.tally", "oneself", [[["E", "E"]]], "E"); yield K("R23.tally", "accents", [[["\u00e9", "E"], ["e\u0301", "E"], ["E", "\u00e9"]], [["e\u0301", "E"]]], "E")
    yield K("R24.contrast", "errors alike", .1, .3, .2, .2); yield K("R24.contrast", "no errors", .1, .3, 0, 0); yield K("R24.contrast", "no difference", .3, .3, .1, .3); yield K("R24.contrast", "far", -1e9, 1e9, 1e6, .1)
    for a in ((10, 10, 10, 10), (10, 0, 0, 0), (10, 5, 0, 0), (10, 5, 6, 1), (10, 5, 3, 4), (10, 11, 3, 2), (1, 1, 1, 0), (3, 3, 1, 1)): yield K("R25.turnover", str(a), *a)
    for a in ((0, 0), (0, 5), (1, 1), (3, 5), (5, 6), (6, 12), (12, 12), (3, 2)): yield K("R25.lists", str(a), *a)
    yield K("R26.capped", "nobody", [0, 0], 10); yield K("R26.capped", "all at the cap", [0, 5], 100); yield K("R26.capped", "one group", [3], 1); yield K("R26.capped", "written difference", [9, 0, 1], .1)
    M = lambda name, *a: K("R26.changes", name, *a)
    yield M("nothing hidden", ["A", "B"], ["A", "B"], ["A", "B"], None, False); yield M("nothing hidden but more said", ["A", "B"], ["A", "B"], ["A"], True, None); yield M("several hidden", [*"ABCDEF"], ["A", "B"], ["B", "C"], True, None); yield M("nobody at all", [], [], [], None, None); yield M("a stranger", ["A"], ["B"], [], None, None); yield M("a name twice", ["A", "B"], ["A", "A"], [], None, None)
    yield M("seven", [*"ABCDEFG"], [], ["A", "B", "C"], True, True); yield M("lists alone", [*"ABCDEFG"], ["A", "G"], ["G", "B", "C"], False, False)
    for a in ((0, 0), (3, 1), (1, 3), (1000, 1), (2, 2)): yield K("F04.unions", str(a), *a)
    for n in (1, 3, 4): yield K("R28.paths", str(n), n)
    for x in ([.1, .2, .3], [1e9, 1e-9], [1e9, 0, 0, 1e9], [.3, .1, .2, 0, 0, 7], [5] * 6, [0.0, 0], [1e-300, 0, 3e-300]): yield K("R29.concentration", str(x), x)
    for e in ([], [.1, .2, -.3], [1e9, -1e9, .1], [.1] * 10, [-0.0], [1e-9]): yield K("R30.losses", str(e), e)
    yield K("R31_X03.increment", "written difference", .1, .3, [True] * 4); yield K("R31_X03.increment", "ends", 0, 1, [True] * 4); yield K("R31_X03.increment", "a hair", .3, .30000000000000004, [True] * 4)
    yield K("R15.times", "nothing", []); yield K("R15.times", "written nought", [[.3, -.2, -.1], [20, 20], [-20, -20, -20], [0]]); yield K("R15.months", "born today", 4.76, -.06, 0, [[.05, 1]]); yield K("R15.months", "eighty", 20, 1, 80, [[.05, 1], [-.05, 1], [.01, 7]]); yield K("R15.months", "a fraction of a year", 0, 0, 12.5, [[.03, 3]])
    for rr, b in ((1, 1), (2, .5), (10, .1), (2.5, .4), (.5, 1), (0, .5), (3, .3333333333333333), (3, .3333333333333334), (100, .01), (1.1, .1), (2.44, .4098360655737705), (2.44, .4098360655737704)): yield K("R32.risk", f"{rr} times {b}", rr, b)
    yield K("R32.range", "written differences", [[.1, .3, .3], [1.1, 1, 1e9], [-1e9, -1, 0]]); yield K("R32.range", "ends the wrong way", [[1, 3, 2]]); yield K("R32.range", "none", [])
    rng = random.Random(22); r = rng.random; I = rng.randint; dec = lambda lo, hi, d=3: round(rng.uniform(lo, hi), d)
    for i in range(12):
        n = f"random {i}"
        yield K("F06.profile", n, dec(-5, 5), dec(-2, 2), dec(0, 5), dec(.01, .99), dec(0, 4), I(1, 6)); yield K("F02.recover", n, I(1, 300), [I(0, 1000) for _ in range(3)]); yield K("F02.splits", n, [I(0, 5), I(1, 5), I(1, 5)], I(0, 15)); yield K("F08.bounds", n, [[I(2, 500), dec(.1, 3)] for _ in range(3)], dec(1, 20), dec(0, .9), dec(0, .09))
        v = I(2, 6); e = [p for p in combinations(range(v), 2) if r() < .5]; yield K("F17.contacts", n, e, [I(0, 2) for _ in range(v)], [I(0, 1) for _ in range(v)]); yield K("F17.assignments", n, I(1, 4), e, [None if j < 3 else I(0, 2) for j in range(v)], [I(0, 1) for _ in range(v)])
        two = [[[a, a + I(0, 9)] for a in (I(1, 9), I(0, 1) + 1, I(1, 90))] for _ in range(2)]; yield K("F10.rates", n, *two); p, t = ([I(0, 5) for _ in range(3)] for _ in range(2)); k = I(0, min(sum(p), sum(t), 8)); yield K("F11.block", n, sum(p) + sum(t) - k, p, t, k); yield K("F11.joint", n, [[rng.choice((*YES, None)) for _ in range(2)] for _ in range(I(1, 12))])
        yield K("F11.totals", n, [[[I(0, 3), I(0, 5)] for _ in range(I(1, 4))] for _ in range(I(1, 4))]); w = "ABCDE"[:I(2, 5)]; q = [list(x) for x in permutations(w, 2)]; e = [x for x in q if r() < .4]
        yield K("F15.open", n, [*w], e); yield K("C05.between", n, [*w], e); yield K("C05.top", n, [*w], e, rng.sample([*w], len(w)), I(0, 4), r() < .5); yield K("C06.scores", n, [x + [I(0, 9)] for x in e], 5, dec(-1, 1), [*w], r() < .5); yield K("R23.tally", n, [[x for x in q if r() < .4] for _ in range(3)], "A")
        yield K("C02.scores", n, ([x for x in q if x[0] < x[1] and r() < .8] or [["A", "B"]]) * 2, dec(0, 1), r() < .5, ["A", "B"][:1]); yield K("F15.followups", n, [[c, I(0, 4)] for c in "XYZ"], [[I(2, 7), c] for c in "BCD"[:I(1, 3)]], [[I(3, 9), rng.choice("BCD"), rng.choice("XYZ")] for _ in range(4)])
        m = I(2, 12); yield K("C04.histories", n, m, [I(0, m) for _ in range(I(1, 4))]); yield K("C10.contrast", n, dec(-1, 1), dec(.01, 1), dec(-1, 1), dec(.01, 1), 1.96, [dec(-1, 1), dec(-1, 1)]); yield K("C16.bounds", n, [dec(-1, 1), dec(-1, 1)], dec(-1, 1), dec(0, 1), dec(0, 1)); yield K("R24.contrast", n, dec(-1, 1), dec(-1, 1), dec(0, 1), dec(0, 1))
        yield K("F12.gaps", n, [[I(0, 90), r() < .5, rng.choice([None, "low", "high"])] for _ in range(I(2, 9))], r() < .5); yield K("R05.tables", n, m * 9, *(I(30, 70) for _ in range(4)), m * 4); yield K("R22.compare", n, [[rng.choice(A) for _ in range(2)] for _ in range(6)], [[rng.choice(A) for _ in range(2)] for _ in range(6)])
        yield K("R03.weights", n, [dec(0, 1, 1) for _ in range(3)], [dec(0, 1, 1) for _ in range(I(0, 2))], I(1, 3), [dec(0, 1, 1) for _ in range(I(1, 4))]); yield K("R03.variance", n, [I(0, 99) for _ in range(I(2, 9))]); yield K("R29.concentration", n, [rng.choice([0, dec(0, 99, 1)]) for _ in range(I(2, 6))]); a, b, c = sorted(I(0, 50) for _ in range(3)); yield K("R25.turnover", n, c + 1, b, a, I(0, a))
        yield K("R26.changes", n, [*"ABCDE"], [c for c in "ABCDE" if r() < .5], [c for c in "ABCDE" if r() < .5], rng.choice([None, True, False]), rng.choice([None, True, False])); yield K("R13.mass", n, dec(0, 1, 2), dec(.3, .7, 2), dec(.4, 1, 2), dec(-.2, .9, 2)); yield K("C06.minimum", n, I(1, 3000), [I(1, 200), I(1, 20)]); yield K("C12.reverse", n, [dec(-200, 100) for _ in range(4)])
