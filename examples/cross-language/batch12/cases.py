"""Batch 12, strong and weak ties. The expected numbers of pairs are polynomials in the chance with whole coefficients,
counted over every set of working ties and evaluated with fractions."""
import random
from itertools import combinations
from common import *

IDS = {"1/F02.structure", "1/F02.transmission"}
FILES = ["arguments/classics.json"]
TIE = Row(NAME, NAME, Count(2, 1))
CONTRACT = {"1/F02.structure": Row(List(NAME), List(TIE)), "1/F02.transmission": Row(List(NAME), List(TIE, 0, 12), SHARE, Opt(WHOLE))}


def structure(a):
    who, ties = a; inside(distinct(who)); all_ = edges(who, ties); strong = edges(who, [t for t in ties if t[2] == 2])
    side = lambda p, e: {b for a, b in e if a == p}
    lone = lambda e: sum((b, c) not in e for p in who for b, c in combinations(sorted(side(p, strong)), 2))
    odd = [sorted(t[:2]) for t in ties if t[2] == 2 and not side(t[0], all_) & side(t[1], all_) and len(side(t[0], strong) | side(t[1], strong)) > 2]
    groups = clusters(who, strong)
    return dict(forbidden=lone(all_), strongForbidden=lone(strong), exceptions=sorted(odd), groups=sorted(map(len, clusters(who, all_))),
                strongGroups=sorted(map(len, groups)), cliques=all((p, q) in strong for g in groups for p, q in combinations(g, 2)))


def transmission(a):
    who, ties, p, steps = a; inside(distinct(who) and 0 < p < 1); edges(who, ties); m = len(ties); p = Q(p)
    at = sorted({x for t in ties for x in t[:2]}); no = {x: i for i, x in enumerate(at)}; pair = [(no[a], no[b]) for a, b, _ in ties]
    def reached(s):
        # Pairs by growing sets of people, one step at a time for everybody at once.
        seen = [1 << i for i in range(len(at))]; k = 0
        while steps is None or k < steps:
            new = seen[:]
            for i, (a, b) in enumerate(pair):
                if s >> i & 1: new[a] |= seen[b]; new[b] |= seen[a]
            if new == seen: break
            seen = new; k += 1
        return sum(x.bit_count() - 1 for x in seen) // 2
    r = [reached(s) for s in range(1 << m)]
    def value(count, n): return sum(c * p**k * (1 - p)**(n - k) for k, c in enumerate(count))
    total = [0] * (m + 1)
    for s, x in enumerate(r): total[s.bit_count()] += x
    def loss(i):
        c = [0] * m                                  # the tie works or not, the others as in s
        for s in range(1 << m):
            if not s >> i & 1: c[s.bit_count()] += r[s | 1 << i] - r[s]
        return p * value(c, m - 1)
    return dict(pairs=float(value(total, m)), **{n: num(avg([loss(i) for i, t in enumerate(ties) if t[2] == k])) for k, n in ((1, "weakLoss"), (2, "strongLoss"))})


ORACLE = guard(CONTRACT, {"1/F02." + f.__name__: f for f in (structure, transmission)})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    abc = "ABCDEFGHIJKLM"; line = lambda n, s=1: [[abc[i], abc[i + 1], s] for i in range(n - 1)]
    S = lambda name, who, ties: ("1/F02.structure", name, "new", [list(who), [list(t) for t in ties]])
    yield S("nobody", "", [])
    yield S("one person", "A", [])
    yield S("nobody knows anybody", "ABC", [])
    yield S("everybody strong", "ABCD", [(a, b, 2) for a, b in combinations("ABCD", 2)])
    yield S("one strong tie missing", "ABCD", [(a, b, 2) for a, b in combinations("ABCD", 2)][1:])
    yield S("the shared contact is weak on both sides", "ABCD", [("A", "B", 2), ("A", "C", 1), ("B", "C", 1), ("A", "D", 2)])
    yield S("the shared contact is weak on one side", "ABC", [("A", "B", 2), ("A", "C", 1), ("B", "C", 2)])
    yield S("a ring of four strong ties", "ABCD", [("A", "B", 2), ("B", "C", 2), ("C", "D", 2), ("D", "A", 2)])
    yield S("the same tie twice with two strengths", "AB", [("A", "B", 1), ("B", "A", 2)])
    yield S("a person tied to nobody known", "AB", [("A", "C", 1)])
    yield S("strength as 2.0", "ABC", [("A", "B", 2.0), ("A", "C", 2)])
    yield S("strengths nought and one half", "AB", [("A", "B", 1.5)])
    yield S("sizes in order as numbers", [f"p{i}" for i in range(14)], [(f"p{i}", f"p{i + 1}", 2) for i in range(10)] + [("p12", "p13", 1)])
    yield S("order by code point", ["\U0001f600", "\uff61", "a"], [("\U0001f600", "\uff61", 2), ("a", "\U0001f600", 2)])
    yield S("names with a tab and a line break", ["a", "a\t", "a\n", "y", "z"], [("a", "z", 2), ("a\t", "y", 2), ("a\n", "y", 2), ("z", "y", 2)])
    yield S("names of properties", ["constructor", "__proto__", "toString"], [("constructor", "__proto__", 2), ("toString", "constructor", 2)])
    T = lambda name, who, ties, p, k=None: ("1/F02.transmission", name, "new", [list(who), [list(t) for t in ties], p, k])
    yield T("nobody", "", [], 0.5)
    yield T("no step", "ABC", line(3), 0.5, 0)
    yield T("two steps", "ABCD", line(4), 0.3, 2)
    yield T("two steps in floats", "ABCD", line(4), 0.3, 2.0)
    yield T("a million steps", "ABCD", line(4, 2), 0.3, 10**6)
    yield T("chance nought", "AB", line(2), 0)
    yield T("a hair below certain", "ABC", line(3), 1 - 2**-53)
    yield T("nearly certain", "ABCD", [*line(4), ("A", "D", 2)], 0.999999999)
    yield T("hardly ever", "ABCD", [*line(4), ("A", "D", 2)], 1e-9)
    yield T("a chance of 1e-300", "ABC", line(3), 1e-300)
    yield T("two separate pairs", "ABCD", [("A", "B", 1), ("C", "D", 2)], 0.7)
    yield T("a ring of six, three steps", "ABCDEF", [*line(6), ("F", "A", 2)], 0.6, 3)
    yield T("a longer way does not help in two steps", "ABCD", [*line(4), ("A", "D", 2)], 0.6, 2)
    yield T("a line of thirteen", abc, line(13), 0.8)
    yield T("a star of thirteen, one step", abc, [("A", x, 1 + i % 2) for i, x in enumerate(abc[1:])], 0.4, 1)
    yield T("twelve ties among six", "ABCDEF", [(a, b, 1 + (i % 3 == 0)) for i, (a, b) in enumerate(list(combinations("ABCDEF", 2))[:12])], 0.35, 2)
    yield T("thirteen ties", "ABCDEF", [(a, b, 1) for a, b in list(combinations("ABCDEF", 2))[:13]], 0.35)
    rng = random.Random(12)
    for i in range(40):
        n = rng.randint(2, 8); who = [*abc[:n - 1], rng.choice([abc[n - 1], *WIDE])]; q = rng.choice([.2, .4, .7])
        t = [(*rng.sample(p, 2), rng.randint(1, 2)) for p in combinations(who, 2) if rng.random() < q]; rng.shuffle(t); yield S(f"random {i}", who, t)
        yield T(f"random {i}", who, t[:7], round(rng.uniform(.01, .99), rng.randint(1, 5)) or .5, rng.choice([None, 1, 2, 3]))
