"""Batch 09, smoking in a network. Shares are counted in whole numbers over every placement.
The centrality comes from solving (tI - A)x = 1 with 260 digits at the largest root t."""
import random
from decimal import Decimal as D, localcontext
from itertools import combinations, product
from common import *

IDS = {"1/C12.clustering", "1/C12.collective", "1/C12.direction", "1/C12.explanations", "1/C12.position"}
FILES = ["arguments/health.json"]
TIES = List(Row(NAME, NAME))
CONTRACT = {
    "1/C12.clustering": Row(List(Row(NAME, BIT), 1, 12), TIES, Count(10**6, 1)),
    "1/C12.direction": Row(List(Row(NAME, BIT, BIT, BIT)), TIES),
    "1/C12.collective": Row(List(Row(NAME, BIT, BIT), 1), TIES, TIES),
    "1/C12.position": Row(List(Row(NAME, BIT), 2, 12), TIES),
    "1/C12.explanations": Row(Enum("selection", "shared", "influence"), Real(0, 0.5)),
}


def clustering(a):
    who = [p for p, _ in keyed(a[0])]; far = reach(who, edges(who, a[1])); at = {p for p, d in far.items() if d == a[2]}
    def share(s): x = [q in s for p, q in at if p in s]; return Q(sum(x), len(x)) if x else None
    now = share({p for p, x in a[0] if x})
    if now is None: return dict(observed=None, expected=None, excess=None, asClustered=None)
    all_ = [x for c in combinations(who, sum(x == 1 for _, x in a[0])) if (x := share(c)) is not None]; m = avg(all_)
    return dict(observed=float(now), expected=float(m), excess=float(now / m - 1) if m else None, asClustered=float(Q(sum(x >= now for x in all_), len(all_))))


def direction(a):
    at = {r[0]: r[1:] for r in keyed(a[0])}; e = edges(list(at), a[1], True)
    roles = dict(named=[p for p in e if p[::-1] not in e], namedBy=[p[::-1] for p in e if p[::-1] not in e], mutual=[p for p in e if p[::-1] in e])
    def lag(pairs, k):
        use = [(at[i][2] == 0, at[j][k + 1] == 0) for i, j in pairs if at[i][1] and at[j][k]]      # each smoked at the start of the interval
        t = [use.count(x) for x in ((True, True), (True, False), (False, True), (False, False))]
        return dict(table=t, difference=num(less(avg([Q(x) for x, y in use if y]), avg([Q(x) for x, y in use if not y]))))
    return {r: dict(same=lag(p, 1), prior=lag(p, 0)) for r, p in roles.items()}


def collective(a):
    who = [r[0] for r in keyed(a[0])]; on = [[r[0] for r in a[0] if r[k]] for k in (1, 2)]
    groups = [clusters(s, edges(who, t)) for s, t in zip(on, a[1:])]
    left = [Q(sum(p not in on[1] for p in g), len(g)) for g in groups[0]]
    return dict(prevalence=[float(Q(len(s), len(who))) for s in on], sizes=[sorted(map(len, g)) for g in groups], meanSize=[num(avg(map(len, g))) for g in groups],
                whole=left.count(1), partial=sum(0 < x < 1 for x in left))


def leading(m):
    n = len(m)
    with localcontext() as c:
        c.prec = 260
        def solve(t):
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
        if solve(hi) is None: return [D(1)] * n
        while hi - lo > hi * D("1e-100"):
            mid = (lo + hi) / 2
            if solve(mid) is None: lo = mid
            else: hi = mid
        x = solve(hi); return [v / max(x) for v in x]


def position(a):
    who = [p for p, _ in keyed(a[0])]; e = edges(who, a[1]); inside(len(clusters(who, e)) == 1)
    x = leading([[int((p, q) in e) for q in who] for p in who])
    with localcontext() as c:
        c.prec = 60
        s, o = ([v for v, (_, b) in zip(x, a[0]) if b == k] for k in (1, 0)); s, o = (sum(v) / len(v) if v else None for v in (s, o))
        return dict(smokers=num(s), others=num(o), difference=num(less(s, o)))


def explanations(a):
    kind, e = a[0], Q(a[1])
    def alike(ties_drawn=False, settings_apart=False):
        """Chance that two tied people are in the same state. Fair coins, and a slip with chance e."""
        good = all_ = Q(0)
        for x, y, z in product((0, 1), repeat=3):       # two states or settings, and whether the exception holds
            w = e if z else 1 - e
            if kind == "selection" and not ties_drawn: w = w if (x != y) == bool(z) else 0      # who is tied depends on the states
            first, second = {"selection": (x, y), "shared": (x, (y if settings_apart else x) ^ z), "influence": (x, x ^ z)}[kind]
            all_ += w; good += w * (first == second)
        return float(good / all_)
    return dict(observed=alike(), assignedTies=alike(ties_drawn=True), separateSettings=alike(settings_apart=True),
                contactEffect=float(1 - 2 * e) if kind == "influence" else 0.0)


ORACLE = guard(CONTRACT, {"1/C12." + f.__name__: f for f in (clustering, direction, collective, position, explanations)})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/C12." + k, name, "new", list(a))
    abc = "ABCDEFGHIJKLM"
    ring = lambda n: [[abc[i], abc[(i + 1) % n]] for i in range(n)]; line = lambda n: [[abc[i], abc[i + 1]] for i in range(n - 1)]
    full = lambda s: [list(p) for p in combinations(s, 2)]
    mark = lambda bits: [[abc[i], int(b)] for i, b in enumerate(bits)]
    C = lambda name, bits, ties, d: K("clustering", name, mark(bits), ties, d)
    yield C("nobody", "", [], 1)
    yield C("one person", "1", [], 1)
    yield C("no smoker", "000", line(3), 1)
    yield C("one smoker, so no smoking contact anywhere", "100", line(3), 1)
    yield C("everybody smokes", "111", line(3), 1)
    yield C("smoker without contacts", "001", [["A", "B"]], 1)
    yield C("some placements without contacts", "1100", [["A", "B"]], 1)
    yield C("distance two on a line", "10100", line(5), 2)
    yield C("distance on a ring", "1010010", ring(7), 3)
    yield C("distance eleven", "100000000001", line(12), 11)
    yield C("distance beyond everybody", "110000000000", line(12), 12)
    yield C("distance of a million", "11", line(2), 10**6)
    yield C("distance over a million", "11", line(2), 10**6 + 1)
    yield C("distance as 2.0", "10100", line(5), 2.0)
    yield C("distance one and a half", "10100", line(5), 1.5)
    yield C("twelve in a ring, six smoke together", "111111000000", ring(12), 1)
    yield C("twelve in a ring, every second smokes", "101010101010", ring(12), 2)
    yield C("thirteen", "1" * 13, [], 1)
    yield C("tie both ways", "11", [["A", "B"], ["B", "A"]], 1)
    yield C("unequal numbers of contacts", "1101000", [["A", b] for b in "BCDEF"] + [["B", "C"], ["F", "G"]], 1)
    yield K("clustering", "whole numbers in two notations", [["A", 1.0], ["B", 1], ["C", 0.0]], [["A", "B"], ["B", "C"]], 1)
    W = lambda name, text, *t: K("collective", name, [[abc[i], int(x[0]), int(x[1])] for i, x in enumerate(text.split())], *t)
    yield W("nobody smokes", "00 00", [], [])
    yield W("everybody quits", "10 10", [["A", "B"]], [["A", "B"]])
    yield W("everybody starts", "01 01", [["A", "B"]], [["A", "B"]])
    yield W("held together by somebody who quits", "11 10 11", line(3), line(3))
    yield W("held together by somebody who never smoked", "11 00 11", line(3), line(3))
    yield W("ties fall away", "11 11 11", line(3), [])
    yield W("ties appear", "11 11 11", [], line(3))
    yield W("one person", "10", [], [])
    yield W("sizes in order as numbers", " ".join(["11"] * 13), line(11), line(11))
    yield W("tie to oneself", "11 11", [["A", "A"]], [])
    yield W("stranger in the second wave only", "11 11", [], [["A", "Z"]])
    R = lambda name, text, ties: K("direction", name, [[abc[i], *map(int, x)] for i, x in enumerate(text.split())], ties)
    yield R("nobody", "", [])
    yield R("nobody named", "110 100", [])
    yield R("oneself", "110", [["A", "A"]])
    yield R("named twice", "110 100", [["A", "B"], ["A", "B"]])
    yield R("one direction and both", "110 100 111 101", [["A", "B"], ["B", "A"], ["C", "A"], ["C", "B"], ["D", "C"]])
    yield R("alter starts and stops", "110 010 011 001", [["A", b] for b in "BCD"])
    yield R("ego did not smoke at one", "100 110", [["A", "B"]])
    yield R("relapse of the alter", "110 101 111", [["A", "B"], ["C", "B"]])
    P = lambda name, bits, ties: K("position", name, mark(bits), ties)
    yield P("one person", "1", [])
    yield P("two people", "10", [["A", "B"]])
    yield P("two without a tie", "10", [])
    yield P("everybody smokes", "111", line(3))
    yield P("nobody smokes", "000", line(3))
    yield P("line of twelve", "110000000011", line(12))
    yield P("star of twelve", "100000000000", [["A", b] for b in abc[1:12]])
    yield P("ring of twelve", "101100000000", ring(12))
    yield P("everybody tied, twelve", "101100000000", full(abc[:12]))
    yield P("thirteen", "1" * 13, full(abc))
    # The two largest roots of these networks lie close together. A short iteration stops too early.
    net = lambda e: [[abc[a], abc[b]] for a, b in e]
    k4 = [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]; end = [(8, 9), (8, 10), (8, 11), (9, 10), (9, 11), (10, 11)]
    yield P("two groups of four, a stray tie near one", "111100000000", net(k4 + [(3, 4), (4, 5), (4, 6), (6, 7), (7, 8)] + end))
    yield P("two groups of four, a stray tie near the middle", "111100001000", net(k4 + [(3, 4), (4, 5), (5, 7), (6, 7), (7, 8)] + end))
    five = [(a, b) for a, b in combinations(range(5), 2)]
    yield P("two groups of five, one tie less", "111110000000", net([p for p in five if p != (0, 2)] + [(4, 5), (5, 6), (6, 7)] + [(7, 8), (7, 9), (7, 10), (7, 11), (8, 9), (8, 10), (8, 11), (9, 10), (10, 11)]))
    yield P("two equal groups at the ends", "111000000000", net(k4 + [(3, 4), (4, 5), (5, 6), (6, 7), (7, 8)] + end))
    for m in ("selection", "shared", "influence"):
        for e in (0, 0.5, 0.1, 1 / 3, 0.25, 1e-12, 0.5000001, -1e-9): yield K("explanations", f"{m} with {e:.7g}", m, e)
    yield K("explanations", "truth value", "shared", False)
    yield K("explanations", "property name", "constructor", 0.1)
    rng = random.Random(9)
    for i in range(16):
        n = rng.randint(2, 9); who = abc[:n]; pick = lambda p: [list(x) for x in combinations(who, 2) if rng.random() < p]
        b = lambda: rng.randint(0, 1)
        yield K("clustering", f"random {i}", [[p, b()] for p in who], pick(.35), rng.randint(1, 3))
        yield K("collective", f"random {i}", [[p, b(), b()] for p in who], pick(.3), pick(.3))
        yield K("direction", f"random {i}", [[p, b(), 1, b()] if rng.random() < .7 else [p, b(), b(), b()] for p in who], [[x, y] for x in who for y in who if x != y and rng.random() < .35])
        yield K("position", f"random {i}", [[p, b()] for p in who], [[who[rng.randrange(j)], who[j]] for j in range(1, n)] + [t for t in pick(.3)] if i % 4 == 0 else line(n) + [t for t in pick(.3) if abc.index(t[1]) - abc.index(t[0]) > 1])
