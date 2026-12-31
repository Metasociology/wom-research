"""Batch 10, networks, loneliness and memory of older people. Slopes and correlations are worked out with exact fractions of
the written decimals, so that .1 + .7 equals .3 + .5. Only the slopes take
the floats as they are, since a large float is not its decimal and a slope over a tiny step would show that. Square roots have 60 digits."""
import random
from decimal import Decimal as D, localcontext
from common import *

IDS = {"1/C15.added", "1/C15.network", "1/C15.trajectory", "1/C16.apart", "1/C16.fixed", "1/C16.items", "1/C16.periods"}
FILES = ["arguments/health.json"]
CONTRACT = {
    "1/C15.network": Row(List(Row(NAME, Enum("tie", "club"), NAME, Opt(Real(0, 366))))),
    "1/C15.added": Row(List(Row(NAME, WHOLE, WHOLE, WHOLE, WHOLE, N, N))),
    "1/C15.trajectory": Row(Real(0, 8), Real(0, 6)),
    "1/C16.items": Row(List(Row(N, N))),
    "1/C16.apart": Row(List(Row(NAME, NAME, N, N, N, N, N, N))),
    "1/C16.fixed": Row(List(Row(NAME, N, N))),
    "1/C16.periods": Row(Enum("45-64", "65-74", "75+")),
}
W = lambda x: Q(repr(x))


def network(a):
    inside(distinct([(r, w) for r, _, w, _ in a[0]])); need = dict(tie=24, club=12); low, high = [], []
    for r, k, _, n in a[0]:
        if n is None or n >= need[k]: high.append(r)
        if n is not None and n >= need[k]: low.append(r)
    return dict(size=[len(low), len(high)], diversity=[len({*low}), len({*high})])


def added(a):
    keyed(a[0]); g = {}
    for _, d0, d1, s0, s1, y0, y1 in a[0]:
        inside(d0 <= s0 and d1 <= s1)
        way = (d1 > d0) - (d1 < d0), (s1 > s0) - (s1 < s0)
        g.setdefault({(0, 0): "still", (0, 1): "more"}.get(way, "new" if way[0] == 1 else "other"), []).append(W(y1) - W(y0))
    m = lambda k: avg(g.get(k, []))
    return dict(newRole=num(less(m("new"), m("still"))), sameRoles=num(less(m("more"), m("still"))), other=len(g.get("other", [])))


def trajectory(a):
    d, t = map(W, a); b = Q(509, 1000) + Q(61, 1000) * t; c = Q(76, 1000)
    return dict(turn=float(b / (2 * c)), againstNone=float(b * d - c * d * d), yearly=float(Q(61, 1000) * d - Q(491, 1000)))


def slopes(groups):
    """Sums over all pairs inside a group. n times the sum of squares about the mean equals the sum over pairs."""
    xy = xx = Q(0)
    for g in groups:
        for i, (x, y) in enumerate(g):
            for u, v in g[:i]: xy += (x - u) * (y - v) / len(g); xx += (x - u) ** 2 / len(g)
    return xy, xx


def items(a):
    p = [(W(x), W(y)) for x, y in a[0]]
    def r(p):
        xy, xx = slopes([p]); yy = slopes([[(y, x) for x, y in p]])[1]
        if not xx or not yy: return None
        with localcontext() as c:
            c.prec = 60; q = xy * xy / (xx * yy); return float((D(q.numerator) / D(q.denominator)).sqrt() * (1 if xy > 0 else -1)) if xy else 0.0
    return dict(included=r([(x, x + y) for x, y in p]), excluded=r(p))


def apart(a):
    out = []
    for g in sorted({r[1] for r in keyed(a[0])}):
        z = [[W(v) for v in r[2:]] for r in a[0] if r[1] == g]
        out.append([g, *(float(avg([v[k + 1] - v[k] for v in z])) for k in (0, 2, 4)), float(avg([v[1] < v[0] and v[3] < v[2] for v in z]))])
    return out


def fixed(a):
    by = {}
    for p, x, y in a[0]: by.setdefault(p, []).append((Q(x), Q(y)))
    s = lambda g: (lambda t: num(t[0] / t[1]) if t[1] else None)(slopes(g))
    return dict(within=s(by.values()), pooled=s([[v for g in by.values() for v in g]]), repeated=sum(len(g) > 1 for g in by.values()))


def periods(a):
    # Table 4 as printed, in units of .0001
    t = {"45-64": "42 46 -88 68 4092 396 7054 1000", "65-74": "107 60 -37 61 6332 503 6074 882", "75+": "37 70 -2 67 8651 480 7774 692"}
    v = [int(x) for x in t[a[0]].split()]; f = lambda x: x / 10000
    return dict(socializing=[[f(v[0]), f(v[1])], [f(v[2]), f(v[3])]], loneliness=[[f(v[4]), f(v[5])], [f(v[6]), f(v[7])]], change=f(v[6] - v[4]))


ORACLE = guard(CONTRACT, {**{"1/C15." + f.__name__: f for f in (network, added, trajectory)}, **{"1/C16." + f.__name__: f for f in (items, apart, fixed, periods)}})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/" + k, name, "new", list(a))
    I = lambda name, a, b: K("C16.items", name, [list(p) for p in zip(a, b)])
    yield I("nobody", [], [])
    yield I("one person", [1], [2])
    yield I("the same total for everybody", [0, 1, 2], [2, 1, 0])
    yield I("the same total in tenths", [0.1, 0.3], [0.7, 0.5])
    yield I("the same total in tenths, three people", [0.1, 0.2, 0.3], [0.7, 0.6, 0.5])
    yield I("the same total in hundredths", [0.07, 0.14, 0.21], [0.23, 0.16, 0.09])
    yield I("equal tenths", [0.1, 0.1, 0.1], [1, 2, 3])
    yield I("equal other symptoms", [1, 2, 3], [0.7, 0.7, 0.7])
    yield I("large and nearly equal", [1000001, 1000002, 1000003, 1000005], [1000004, 1000001, 1000009, 1000007])
    yield I("near the upper limit", [1e9, 1e9 - 1, 1e9 - 3], [1e9 - 2, 1e9, 1e9 - 7])
    yield I("very small loneliness", [1e-170, 3e-170, 2e-170], [1, 2, 4])
    yield I("everything very small", [1e-170, 3e-170, 2e-170], [2e-170, 1e-170, 5e-170])
    yield I("loneliness is small beside the rest", [1e-9, 2e-9, 4e-9], [1e9, 1e9, 1e9])
    yield I("total nearly the same", [0, 1, 2], [2, 1, 0.001])
    yield I("exact opposites", [1, 2, 3], [-1, -2, -3])
    yield I("whole numbers in two notations", [1.0, 2, 3.0], [1, 2.0, 2])
    F = lambda name, *r: K("C16.fixed", name, [list(x) for x in r])
    yield F("one person, one wave", ["a", 1, 2])
    yield F("one person, equal loneliness", ["a", 1, 2], ["a", 1, 5])
    yield F("one person varies, one does not", ["a", 1, 2], ["a", 1, 5], ["b", 1, 1], ["b", 3, 2])
    yield F("rows out of order", ["b", 3, 6], ["a", 0, 0], ["b", 2, 5], ["a", 1, 1])
    yield F("three waves and one", ["a", 0, 1], ["a", 1, 1.5], ["a", 2, 1], ["b", 9, 0])
    yield F("large and one step apart", ["a", 1e9, 0], ["a", 1e9 - 2**-23, 1], ["b", 1, 1])
    yield F("large, tenths apart", ["a", 1e8 + 0.1, 0], ["a", 1e8 + 0.2, 1], ["a", 1e8 + 0.4, 1], ["b", 1, 1], ["b", 2, 1])
    yield F("very small", ["a", 1e-200, 2e-200], ["a", 3e-200, 5e-200], ["b", 0, 0])
    yield F("very small loneliness and small symptoms", ["a", 1e-170, 2e-165], ["a", 3e-170, 5e-165])
    yield F("equal symptoms", ["a", 1, 2], ["a", 2, 2], ["b", 0, 2])
    yield F("persons named by properties", ["constructor", 0, 1], ["__proto__", 1, 2], ["constructor", 2, 5], ["__proto__", 3, 1])
    A = lambda name, *r: K("C16.apart", name, [[f"p{i}", *x] for i, x in enumerate(r)])
    yield A("nobody")
    yield A("equal contact is not less", ["x", 2, 2, 3, 1, 0, 0], ["x", 3, 1, 2, 2, 0, 0])
    yield A("less by the last digit", ["x", 0.3, 0.1 + 0.2, 1, 0, 0, 0], ["x", 0.1 + 0.2, 0.3, 1, 0, 0, 0])
    yield A("order of the groups", ["\U0001f600", 1, 2, 3, 4, 5, 6], ["\uff61", 1, 2, 3, 4, 5, 6], ["z", 1, 2, 3, 4, 5, 6], ["Z", 1, 2, 3, 4, 5, 6], ["", 1, 2, 3, 4, 5, 6])
    yield A("order of the groups, all named", ["\U0001f600", 1, 2, 3, 4, 5, 6], ["\uff61", 1, 2, 3, 4, 5, 6], ["z", 1, 2, 3, 4, 5, 6], ["Z", 1, 2, 3, 4, 5, 6], ["10", 1, 2, 3, 4, 5, 6], ["9", 1, 2, 3, 4, 5, 6])
    yield A("large changes cancel", ["x", 0.1, 1e9, 0, 0, 0, 0], ["x", 1e9, 0, 0, 0, 0, 0], ["x", 0, 0.7, 0, 0, 0, 0])
    yield A("tenths", ["x", 0.1, 0.2, 0.3, 0.1, 0.7, 0.9], ["x", 0.4, 0.1, 0.3, 0.2, 0.1, 0.3])
    T = lambda name, *r: K("C15.network", name, [list(x) for x in r])
    yield T("nobody")
    yield T("one below the least frequency", ["friend", "tie", "a", 23.999999], ["choir", "club", "b", 11.999999])
    yield T("exactly the least frequency", ["friend", "tie", "a", 24.0], ["choir", "club", "b", 12])
    yield T("the same person in two roles", ["friend", "tie", "a", 50], ["neighbour", "tie", "a", 50])
    yield T("the same person twice in one role", ["friend", "tie", "a", 50], ["friend", "tie", "a", None])
    yield T("the same name as tie and club in one role", ["friend", "tie", "a", 50], ["friend", "club", "a", 50])
    yield T("the borders of role and name", ["ab", "tie", "c", 50], ["a", "tie", "bc", 50])
    yield T("nought and the whole year", ["friend", "tie", "a", 0], ["spouse", "tie", "b", 366])
    yield T("nothing known", ["friend", "tie", "a", None], ["friend", "tie", "b", None], ["club", "club", "c", None])
    yield T("two notations of a year", ["friend", "tie", "a", 3.66e2], ["friend", "tie", "b", 366.0000001])
    G = lambda name, *r: K("C15.added", name, [[f"p{i}", *x] for i, x in enumerate(r)])
    yield G("nobody")
    yield G("nobody stayed the same", [1, 2, 1, 2, 0, 1], [1, 1, 1, 2, 0, 1])
    yield G("a role more and a person less", [1, 2, 5, 3, 0, 4], [1, 1, 1, 1, 0, 1])
    yield G("a role less and a person more", [2, 1, 2, 5, 0, 4], [1, 1, 1, 1, 0, 1])
    yield G("a person less in the same roles", [2, 2, 5, 4, 0, 4], [1, 1, 1, 1, 0, 1])
    yield G("no network at all", [0, 0, 0, 0, 3, 5], [0, 1, 0, 1, 3, 9])
    yield G("more roles than people later", [1, 3, 1, 2, 0, 0])
    yield G("a million", [10**6, 10**6, 10**6, 10**6, 0, 1], [0, 10**6, 0, 10**6, 0, 2])
    yield G("large scores cancel", [1, 1, 1, 1, 0.1, 1e9], [1, 1, 1, 1, 1e9, 0], [1, 2, 1, 2, 0, 0])
    yield G("tenths", [1, 1, 1, 1, 0.1, 0.3], [1, 2, 1, 2, 0.1, 0.4], [1, 1, 1, 2, 0.2, 0.3])
    for r, y in ((0, 0), (8, 6), (8, 0), (0, 6), (8.0000001, 0), (4, 6.0000001), (1e-300, 3), (0.1, 0.1), (6.697368421052632, 0), (491 / 61, 1)): yield K("C15.trajectory", f"{r} roles after {y} years", r, y)
    for g in ("45-64", "65-74", "75+", "45-65", "75", " 75+", "constructor"): yield K("C16.periods", "group " + g, g)
    rng = random.Random(10)
    for i in range(24):
        n = rng.randint(2, 9); v = lambda s=10: rng.choice([rng.randint(0, s), round(rng.uniform(0, s), 1)])
        yield I(f"random {i}", [v(3) for _ in range(n)], [v(27) for _ in range(n)])
        yield F(f"random {i}", *([rng.choice(["a", "b", *WIDE]), v(), v()] for _ in range(n)))
        yield A(f"random {i}", *([rng.choice(["45-64", "65-74", "75+", *WIDE]), *(v() for _ in range(6))] for _ in range(n)))
        yield T(f"random {i}", *([rng.choice(["friend", "child", "choir"]), rng.choice(["tie", "club"]), f"w{j}", rng.choice([None, 11, 12, 23, 24, 50])] for j in range(n)))
        def person(): s = [rng.randint(0, 4), rng.randint(0, 4)]; d = [rng.randint(0, x) for x in s]; return [*d, *s, v(), v()]
        yield G(f"random {i}", *(person() if rng.random() < .6 else [1, 1, 2, 2, v(), v()] for _ in range(n)))
