"""Batch 03, companies linked by shared workers and status from billing.
The oracle finds the leading value by bisection on the signs of exact pivots, not by powers or by Newton steps."""
import random
from decimal import Decimal as D, localcontext
from common import *

IDS = {"1/C01.project", "1/C02.status"}
FILES = ["arguments/fields.json"]
CONTRACT = {"1/C01.project": Row(List(Row(NAME, NAME, WHOLE)), WHOLE), "1/C02.status": Row(List(List(NAME)), Real(0, 1e9))}

def leading(m):
    n = len(m)
    with localcontext() as c:
        c.prec = 260
        def pivots(t):
            a = [[t * (i == j) - m[i][j] for j in range(n)] + [D(1)] for i in range(n)]
            for k in range(n):
                if a[k][k] <= 0: return None
                for r in range(k + 1, n):
                    f = a[r][k] / a[k][k]
                    if f: a[r] = [x - f * y for x, y in zip(a[r], a[k])]
            x = [D(0)] * n
            for k in reversed(range(n)): x[k] = (a[k][n] - sum(a[k][j] * x[j] for j in range(k + 1, n))) / a[k][k]
            return x
        lo, hi = D(0), D(max(map(sum, m)))
        if pivots(hi) is None: return [1.0] * n          # all rows have the same sum, so the vector is flat
        while hi - lo > hi * D("1e-120"):
            mid = (lo + hi) / 2
            if pivots(mid) is None: lo = mid
            else: hi = mid
        x = pivots(hi)
        return [float(v / max(x)) for v in x]

def project(a):
    rows, year = a
    inside(distinct([tuple(r) for r in rows]))
    now = {(c, w) for c, w, y in rows if 0 <= year - y < 3}
    crew = sorted({c for c, _ in now})
    inside(1 <= len(crew) <= 12)
    n = {(p, q): sum((q, w) in now for c, w in now if c == p) for p in crew for q in crew if p != q}
    shared = [[p, q, n[p, q]] for p in crew for q in crew if p < q and n[p, q]]
    linked = [p for p in crew if any(p in s[:2] for s in shared)]
    if len(clusters(linked, {k for k, v in n.items() if v})) > 1: return dict(shared=shared, centrality=None)
    x = dict(zip(linked, leading([[n.get((p, q), 0) for q in linked] for p in linked]))) if linked else {}
    return dict(shared=shared, centrality=[[p, x.get(p, 0.0)] for p in crew])

def status(a):
    casts, w = a[0], Q(a[1])
    inside(all(distinct(c) for c in casts))
    order = sorted({p for c in casts for p in c}); n = len(order)
    inside(1 <= n <= 12)
    above = {(c[i], c[j]) for c in casts for i in range(len(c)) for j in range(i + 1, len(c))}
    m = [[Q(p == q) - w * ((p, q) in above) for q in order] + [Q(1)] for p in order]
    for k in range(n):                      # chains of deference die out exactly when every pivot is positive
        inside(m[k][k] > 0)
        for r in range(n):
            if r != k and m[r][k]:
                f = m[r][k] / m[k][k]; m[r] = [x - f * y for x, y in zip(m[r], m[k])]
    return [[p, float(m[i][n] / m[i][i]), sum(q == p for q, _ in above)] for i, p in enumerate(order)]

ORACLE = guard(CONTRACT, {"1/C01.project": project, "1/C02.status": status})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)

def chain(weights, order=None, year=1):
    names = order or [f"c{i:02}" for i in range(len(weights) + 1)]
    return [r for i, k in enumerate(weights) for j in range(k) for r in ([names[i], f"w{i}-{j}", year], [names[i + 1], f"w{i}-{j}", year])]

def cases():
    yield from standard(IDS, FILES, CONTRACT, 2)
    K = lambda k, name, *a: ("1/" + k, name, "new", list(a))
    for i, w in enumerate(([2, 1, 2], [30] + [1] * 9 + [30], [60] + [1] * 9 + [60], [40] + [1] * 8 + [2, 40], [40, 1, 1, 1, 1, 2, 1, 1, 1, 1, 40], [25] + [1] * 9 + [26],
                           [3] * 11, [1] * 11, [9, 1, 9, 1, 9, 1, 9], [20, 1, 1, 20, 1, 1, 20, 1, 1, 20])):
        yield K("C01.project", f"chain {i}", chain(w), 1)
        yield K("C01.project", f"chain {i}, names reversed", chain(w, [f"c{99 - j}" for j in range(len(w) + 1)]), 1)
    P = lambda name, rows, year=6: K("C01.project", name, rows, year)
    yield P("twelve companies", [[f"c{i}", "x", 6] for i in range(12)])
    yield P("thirteen companies", [[f"c{i}", "x", 6] for i in range(13)])
    yield P("thirteen companies, one too early", [[f"c{i}", "x", 6 if i else 3] for i in range(13)])
    yield P("one company", [["A", "x", 6]])
    yield P("nobody in these years", [["A", "x", 3], ["B", "x", 7]])
    yield P("no credits", [])
    yield P("year zero", [["A", "x", 0], ["B", "x", 0]], 0)
    yield P("latest year", [["A", "x", 10**6], ["B", "x", 10**6 - 2]], 10**6)
    yield P("year in two notations", [["A", "x", 6], ["A", "x", 6.0]])
    yield P("same worker in two years on both sides", [["A", "x", 6], ["A", "x", 5], ["B", "x", 6], ["B", "x", 4]])
    yield P("star", [[c, w, 6] for w in "pqrs" for c in ("hub", w.upper())])
    yield P("order of capitals", [["b", "x", 6], ["A", "x", 6], ["a", "y", 6], ["A", "y", 6]])
    yield P("wide characters", [[WIDE[1], "x", 6], [WIDE[0], "x", 6], ["A", "x", 6], ["A", "y", 6], [WIDE[0], "y", 6]])
    yield P("company and worker share a name", [["A", "B", 6], ["B", "B", 6]])
    yield P("two worlds and a loner", [["A", "x", 6], ["B", "x", 6], ["C", "y", 6], ["D", "y", 6], ["E", "z", 6]])
    yield P("cycle of four", [[c, w, 6] for w, cs in zip("wxyz", ("AB", "BC", "CD", "DA")) for c in cs])
    S = lambda name, casts, w: K("C02.status", name, casts, w)
    yield S("no casts", [], 0.5)
    yield S("empty cast", [[]], 0.5)
    yield S("alone", [["A"]], 0.5)
    yield S("alone and an empty cast", [["A"], []], 0.5)
    yield S("someone twice in one cast", [["A", "A"]], 0.5)
    yield S("repeated pair", [["A", "B"], ["A", "B"]], 0.5)
    yield S("exactly singular", [["A", "B"], ["B", "A"]], 1)
    yield S("cycle of three, singular", [["A", "B"], ["B", "C"], ["C", "A"]], 1)
    yield S("cycle of three, below", [["A", "B"], ["B", "C"], ["C", "A"]], 0.875)
    yield S("cycle beside a large weight", [["A", "B"], ["B", "A"]], 1e9)
    yield S("solution beyond convergence is not positive", [["A", "B", "C"], ["C", "A"]], 0.75)
    yield S("twelve in one cast", [list("LKJIHGFEDCBA")], 0.25)
    yield S("thirteen", [list("MLKJIHGFEDCBA")], 0.25)
    for w in (3, 1e3, 1e4, 1e6, 1e9):
        yield S(f"no cycle, weight {w:g}", [["P", "D", "K"]], w)
        yield S(f"no cycle, long chain, weight {w:g}", [["P", "D", "K", "A", "Z", "B"]], w)
    yield S("no cycle, twelve, weight 100", [list("LBJIHKFEDCGA")], 100)
    yield S("wide characters", [[WIDE[1], WIDE[0]], [WIDE[0], "z"]], 0.5)
    for e in ("1e-6", "1e-9", "1e-11", "7e-13", "4e-13", "1e-13"):
        w = 1 - float(e); yield (*S("mutual, 1 minus " + e, [["A", "B"], ["B", "A"]], w), dict(s="ok", v=status([[["A", "B"], ["B", "A"]], w])), "close to the limit of convergence")
    r = random.Random(303)
    for i in range(30):
        ps = "ABCDEFGH"[:r.randint(2, 8)]
        yield S(f"random {i}", [r.sample(ps, r.randint(1, len(ps))) for _ in range(r.randint(1, 3))], round(r.uniform(0, .9), 3))
        yield P(f"random {i}", [[*x] for x in sorted({(r.choice("ABCDEFG"), r.choice("pqrstuvw"), r.randint(1, 7)) for _ in range(r.randint(4, 22))}, key=lambda x: (x[1], -x[2], x[0]))])      # sorted, because the order of a set changes from run to run
