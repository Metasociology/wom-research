"""Batch 18, membership, help and capital over time. Paths are exact fractions of the numbers as read. The last exchange and the
shared return are compared and added as the decimals that are written, so that 10.3 less 10 is .3."""
import random
from common import *

IDS = {"1/F17.membership", "1/F17.reciprocity", "1/F17.spillover", "1/F20.accumulate", "1/F20.network"}
FILES = ["arguments/classics.json"]
P9, N9, TEN = Real(0, 1e9), Real(-1e9, 1e9), Real(0, 10); MAYBE = Opt(BIT)


class Capital(Real):
    """Above nought."""
    def __init__(self): super().__init__(0, 1e9)
    def ok(self, v): return super().ok(v) and v > 0


CONTRACT = {"1/F17.membership": Row(P9, SHARE, List(P9)), "1/F17.reciprocity": Row(List(Row(NAME, NAME, Opt(Enum("receiver", "anyone")))), NAME),
            "1/F17.spillover": Row(List(Row(NAME, Opt(NAME), WHOLE)), P9, N9), "1/F20.accumulate": Row(List(Row(NAME, Capital(), TEN), 2, 2), SHARE, TEN, Enum("proportional", "equal"), Count(50)),
            "1/F20.network": Row(List(Row(NAME, MAYBE, MAYBE, Opt(N9), P9)), N9, P9)}
W = lambda x: Q(repr(x))


def membership(a):
    n, leave, new = a; x = [Q(n)]
    for k in new: x.append(x[-1] * (1 - Q(leave)) + Q(k))
    return dict(path=list(map(float, x)), peak=[y >= max(x) - Q(1e-9) for y in x].index(True))


def reciprocity(a):
    events, me = a; inside(all(p != q for p, q, _ in events)); out = {k: [0, 0, 0] for k in ("specific", "generalized", "unknown")}
    for i, (p, q, e) in enumerate(events):
        if p != me: continue
        later = [r for r, s, _ in events[i + 1:] if s == me]
        out[{"receiver": "specific", "anyone": "generalized", None: "unknown"}[e]][2 if not later else 1 - (q in later)] += 1
    return out


def spillover(a):
    r, own, shared = a; keyed(r); blind = shared != 0 and any(z is None and n > 0 for _, z, n in r); total = Counter()
    for _, z, n in r: total[z] += int(n)
    return [[p, None if shared != 0 and (blind or z is None) else float(W(own) * int(n) + W(shared) * (total[z] - int(n)))] for p, z, n in r]


def accumulate(a):
    people, keep, rate, kind, T_ = a; keyed(people); paths = []
    for _, k, n in people:
        x = [Q(k)]
        for _ in range(int(T_)): x.append(Q(keep) * x[-1] + Q(rate) * Q(n) * (x[-1] if kind == "proportional" else 1))
        paths.append(x)
    ends = [(paths[0][t], paths[1][t]) for t in (0, -1)]
    return dict(paths=[list(map(float, x)) for x in paths], gap=[float(x - y) for x, y in ends], ratio=[share(x, y) for x, y in ends])


def network(a):
    r, now, lasts = a; keyed(r); inside(all(t is None or t <= now for _, _, _, t, _ in r)); state = {}
    for p, g, h, t, _ in r:
        seen = [g, h, None if t is None else W(t) + W(lasts) >= W(now)]
        state[p] = "no" if any(x is not None and not x for x in seen) else "unknown" if None in seen else "ready"
    pick = lambda s: sorted(p for p in state if state[p] == s)
    return dict(ready=pick("ready"), unknown=pick("unknown"), amounts=sorted(float(x[4]) for x in r if state[x[0]] == "ready"))


from collections import Counter
ORACLE = guard(CONTRACT, {**{"1/F17." + f.__name__: f for f in (membership, reciprocity, spillover)}, **{"1/F20." + f.__name__: f for f in (accumulate, network)}})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/F" + k, name, "new", json.loads(json.dumps(a)))
    look = lambda c, why: (*c, dict(s="ok", v=ORACLE[c[0]](c[3])), why)      # shown, not counted
    M = lambda name, *a: K("17.membership", name, *a)
    yield M("nobody ever", 0, 0.5, [])
    yield M("no period", 5, 0.5, [])
    yield M("everybody leaves", 5, 1, [3, 0, 7])
    yield M("nobody leaves", 5, 0, [3, 0, 7, 0])
    yield M("a steady state in tenths", 100, 0.3, [30] * 8)
    yield M("the peak a little later by less than the tolerance", 1, 0, [1e-10, 1e-10])
    yield M("the peak later by more than the tolerance", 1, 0, [1e-10, 1e-8])
    yield M("two equal peaks", 10, 0.5, [0, 7.5, 0])
    yield M("a long way", 50, 0.07, [5, 0, 9, 3, 1, 0, 0, 12, 4, 4] * 5)
    yield M("a rate just below one", 1e9, 0.9999999999, [0, 0])
    yield M("a rate just above nought", 1e9, 1e-12, [0, 0])
    yield look(M("steady beyond the tolerance", 1e9, 0.3, [3e8] * 5), "the tolerance of 1e-9 is finer than the last digit of a billion")
    R = lambda name, me, *e: K("17.reciprocity", name, e, me)
    yield R("no events", "A")
    yield R("somebody who takes no part", "Z", ("A", "B", None))
    yield R("every outcome", "A", ("A", "B", "receiver"), ("A", "C", "anyone"), ("A", "D", None), ("C", "A", None), ("A", "D", "receiver"), ("B", "A", "anyone"), ("A", "B", "anyone"))
    yield R("help that came before does not count", "A", ("B", "A", None), ("A", "B", "receiver"))
    yield R("a return to somebody else", "A", ("A", "B", "receiver"), ("B", "C", None))
    yield R("the same help twice", "A", ("A", "B", "receiver"), ("A", "B", "receiver"), ("B", "A", None))
    yield R("a list for the person", ["A"], ("A", "B", None))
    yield R("names of properties", "constructor", ("constructor", "__proto__", "anyone"), ("__proto__", "constructor", None))
    S = lambda name, own, shared, *r: K("17.spillover", name, r, own, shared)
    yield S("nobody", 1, 1)
    yield S("an unknown area without ties", 1, 0.5, ("a", None, 0), ("b", "X", 2), ("c", "X", 3))
    yield S("two unknown areas without ties", 1, 0.5, ("a", None, 0), ("b", None, 0))
    yield S("an unknown area and nothing shared", 0.1, 0.0, ("a", None, 3), ("b", "X", 2))
    yield S("an area called null", 1, 0.5, ("a", "null", 4), ("b", None, 0), ("c", "null", 1))
    yield S("private and public returns cancel", 0.1, -0.3, ("a", "X", 3), ("b", "X", 1))
    yield S("tenths", 0.1, 0.2, ("a", "X", 3), ("b", "X", 7), ("c", "Y", 1))
    yield S("large returns that nearly cancel", 1e9, -999999999.9, ("a", "X", 10**6), ("b", "X", 10**6))
    yield S("areas of properties", 1, 1, ("a", "constructor", 1), ("b", "__proto__", 2), ("c", "constructor", 3))
    yield S("areas apart by an accent", 1, 1, ("a", "\u00e9", 1), ("b", "e\u0301", 2))
    A = lambda name, *a: K("20.accumulate", name, *a); two = lambda k, n, l, m: [["rich", k, n], ["poor", l, m]]
    yield A("no period", two(10, 1, 1, 1), 0.5, 1, "proportional", 0)
    yield A("fifty periods", two(10, 1, 1, 2), 0.5, 0.4, "proportional", 50)
    yield A("fifty periods, equal returns", two(10, 1, 1, 2), 0.93, 0.7, "equal", 50)
    yield A("all kept, equal returns", two(10, 1, 1, 0), 1, 0.5, "equal", 7)
    yield A("nearly all kept, equal returns", two(10, 1, 1, 2), 0.9999999999, 0.5, "equal", 20)
    yield A("nothing kept, nothing done", two(10, 0, 1, 0), 0, 1, "proportional", 3)
    yield A("nothing kept, equal returns", two(10, 0, 1, 2), 0, 1.5, "equal", 3)
    yield A("the second ends with nothing", two(10, 1, 1, 0), 0, 1, "equal", 1)
    yield A("the first ends with nothing", two(10, 0, 1, 1), 0, 1, "equal", 1)
    yield A("a growth that is large", two(1e9, 10, 1, 10), 1, 10, "proportional", 50)
    yield A("the poorer first", two(1, 1, 10, 1), 0.5, 1, "equal", 4)
    yield look(A("smaller than a number can be", two(10, 0, 1, 0), 1e-9, 1, "proportional", 50), "the paths end below the smallest double, so the ratio cannot be formed from them")
    N = lambda name, now, lasts, *r: K("20.network", name, r, now, lasts)
    yield N("nobody", 0, 0)
    yield N("exactly as long as it lasts, in tenths", 10.3, 0.3, ("a", 1, 1, 10, 5), ("b", 1, 1, 9.9, 6))
    yield N("exactly as long as it lasts, below nought", -0.1, 0.2, ("a", 1, 1, -0.3, 5), ("b", 1, 1, -0.30000000000000004, 6))
    yield N("exchange right now", 5, 0, ("a", 1, 1, 5, 5), ("b", 1, 1, 4.999, 5))
    yield N("exchange in the future by the last digit", 0.3, 1, ("a", 1, 1, 0.1 + 0.2, 5))
    yield N("old, and recognition unknown", 10, 3, ("a", None, None, 2, 5), ("b", None, 0, 9, 5), ("c", None, None, None, 5))
    yield N("the same amounts", 10, 3, ("b", 1, 1, 9, 5), ("a", 1, 1, 9, 5.0), ("c", 1, 1, 9, 10), ("d", 1, 1, 9, 9))
    yield N("order by code point", 10, 3, *[(p, 1, 1, 9, 1) for p in (WIDE[1], WIDE[0], "b", "B", "10", "9")], *[("?" + p, 1, None, 9, 1) for p in (WIDE[1], WIDE[0], "b", "B")])
    rng = random.Random(18); bit = lambda: rng.choice([None, 0, 1, 1, 1])
    for i in range(40):
        yield M(f"random {i}", rng.randint(0, 200), round(rng.random(), rng.randint(1, 3)), [rng.choice([rng.randint(0, 40), round(rng.uniform(0, 40), 1)]) for _ in range(rng.randint(1, 10))])
        yield R(f"random {i}", "A", *((*rng.sample("ABCD", 2), rng.choice([None, "receiver", "anyone"])) for _ in range(rng.randint(1, 12))))
        yield S(f"random {i}", round(rng.uniform(0, 3), 1), round(rng.uniform(-2, 2), rng.randint(0, 2)), *((p, rng.choice(["X", "Y", *WIDE, None][:4 + (i % 4 == 0)]), rng.randint(0, 9)) for p in "abcdef"[:rng.randint(1, 6)]))
        yield A(f"random {i}", two(rng.randint(1, 90), round(rng.uniform(0, 3), 1), rng.randint(1, 90), round(rng.uniform(0, 3), 1)), round(rng.random(), 2), round(rng.random(), 2), rng.choice(["equal", "proportional"]), rng.randint(0, 9))
        now = round(rng.uniform(0, 20), 1); yield N(f"random {i}", now, round(rng.uniform(0, 5), 1), *((p, bit(), bit(), rng.choice([None, round(now - rng.randint(0, 60) / 10, 1), round(now - rng.randint(0, 60) / 10, 1)]), rng.choice([rng.randint(0, 50), round(rng.uniform(0, 50), 1)])) for p in ["a", "b", "c", "d", *WIDE][:rng.randint(1, 6)]))
