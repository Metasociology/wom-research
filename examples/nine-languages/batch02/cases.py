"""Batch 02, six rules on film careers. Targets are exact fractions of the given binary numbers."""
import random
from math import exp
from common import *

IDS = {"1/C01.curve", "1/C01.stages", "1/C02.chances", "1/C02.mediated", "1/C02.record", "1/C02.within"}
FILES = ["arguments/fields.json"]
CRAFT = Enum("actor", "writer", "director")
CONTRACT = {
    "1/C01.curve": Row(N, N, List(Row(NAME, WHOLE, SHARE), 1)),
    "1/C01.stages": Row(Enum("2007-2011", "2012-2017")),
    "1/C02.record": Row(NAME, List(Row(NAME, CRAFT)), List(Row(NAME, CRAFT, N)), N),
    "1/C02.mediated": Row(List(Row(NAME, BIT, BIT, BIT))),
    "1/C02.within": Row(List(Row(NAME, BIT, BIT))),
    "1/C02.chances": Row(Real(1e-9, 1 - 1e-9), Real(-20, 20), Real(-20, 20)),
}

def curve(a):
    b, c, rows = Q(a[0]), Q(a[1]), a[2]
    inside(distinct([(p, y) for p, y, _ in rows]))
    turn = -b / (2 * c) if c else None
    x = [Q(r[2]) for r in rows]
    past = [r[0] for r in rows if turn is not None and r[2] > turn]
    return dict(turn=num(turn), inside=turn is not None and min(x) < turn < max(x), beyond=[len(set(past)), len(past)],
                slopes=[num(b + 2 * c * x_) for x_ in (min(x), max(x))])

def stages(a):
    linear, squared = {"2007-2011": (["2.58", "1.96"], ["-1.64", "1.11"]), "2012-2017": (["2.15", "1.22"], ["-2.54", "1.38"])}[a[0]]
    return dict(linear=list(map(float, linear)), squared=list(map(float, squared)), turn=float(-Q(linear[0]) / Q(squared[0]) / 2))

def record(a):
    ego, team, known, year = a
    team = [tuple(r) for r in team]
    inside(distinct(team) and (ego, "actor") in team)
    hits = {(p, c) for p, c, y in known if y < year} & {r for r in team if r[0] != ego}
    n = Counter(c for _, c in hits)
    return dict(actors=n["actor"], writers=n["writer"], director=n["director"] > 0)

from collections import Counter
ORACLE = guard(CONTRACT, {"1/C01.curve": curve, "1/C01.stages": stages, "1/C02.record": record,
    "1/C02.mediated": lambda a: standardized([(s, 1 - e, y) for _, e, s, y in keyed(a[0])]),
    "1/C02.within": lambda a: standardized([(p, 1 - t, y) for p, t, y in a[0]]),
    "1/C02.chances": lambda a: chances(*a)})

def chances(base, own, team):
    from decimal import Decimal as D, localcontext
    with localcontext() as c:
        c.prec = 60
        odds = D(base) / (1 - D(base))
        p = [odds * D(x).exp() for x in (own, team)] + [odds * (D(own) + D(team)).exp()]
        x, y, z = (q / (1 + q) for q in p)
        return dict(own=float(x), team=float(y), both=float(z), excess=float(z - x - y + D(base)))
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)

def cases():
    yield from standard(IDS, FILES, CONTRACT, 2)
    K = lambda k, name, *a: ("1/" + k, name, "new", list(a))
    yield K("C01.curve", "one observation", 1, -1, [["A", 0, 0.5]])
    yield K("C01.curve", "turn at the only observation", 1, -1, [["A", 0, 0.5], ["B", 0, 0.5]])
    yield K("C01.curve", "turn at the largest", 1, -1, [["A", 0, 0.5], ["B", 0, 0.25]])
    yield K("C01.curve", "turn at the smallest", 1, -1, [["A", 0, 0.5], ["B", 0, 0.75]])
    yield K("C01.curve", "valley", -1, 1, [["A", 0, 0.25], ["B", 0, 0.75], ["B", 1, 0.875]])
    yield K("C01.curve", "flat", 0, 0, [["A", 0, 0.25], ["B", 0, 0.75]])
    yield K("C01.curve", "turn at zero", 0, -2, [["A", 0, 0], ["B", 0, 0.75]])
    yield K("C01.curve", "turn below zero", -1, -2, [["A", 0, 0], ["B", 0, 0.75]])
    yield K("C01.curve", "year in two notations", 1, -1, [["A", 2012, 0], ["A", 2012.0, 0.75]])
    yield "1/C01.curve", "year with exponent", "new", '[1,-1,[["A",2012,0],["A",2.012e3,0.75]]]'
    yield K("C01.curve", "names with separators", 1, -1, [["A/1", 2, 0.75], ["A", 12, 0.75], ["A/", 12, 0.75]])
    yield K("C01.curve", "steep", 1e9, -1e9, [["A", 0, 0], ["A", 1, 1]])
    yield K("C01.curve", "tiny square", 1, -1e-9, [["A", 0, 0], ["A", 1, 1]])
    for b, c, x in ((0.21, -0.15, 0.7), (0.6, -0.3, 1), (0.07, -0.05, 0.7), (0.33, -0.55, 0.3), (0.29, -0.5, 0.29), (0.57, -0.5, 0.57), (0.35, -0.25, 0.7), (0.9, -1.5, 0.3), (0.42, -0.7, 0.3)):
        yield ("1/C01.curve", f"turn meets an observation in decimals {b} {c} {x}", "new", [b, c, [["A", 0, x], ["B", 0, 0], ["C", 0, 1]]],
               dict(s="ok", v=dict(turn=float(-Q(str(b)) / Q(str(c)) / 2), inside=x < 1, beyond=[1, 1] if x < 1 else [0, 0], slopes=[b, float(Q(str(b)) + 2 * Q(str(c)))])), "tie in decimals")
    yield K("C01.stages", "period without separator", "20072011")
    yield K("C01.stages", "inherited name", "toString")
    yield K("C01.stages", "inherited name 2", "__proto__")
    yield K("C01.stages", "list with a period", ["2007-2011"])
    T = [["E", "actor"], ["B", "writer"], ["C", "director"], ["D", "actor"]]
    yield K("C02.record", "year itself does not count", "E", T, [["B", "writer", 2000], ["D", "actor", 1999.5]], 2000)
    yield K("C02.record", "repeated nomination counts once", "E", T, [["B", "writer", 1], ["B", "writer", 1], ["B", "writer", 2]], 2000)
    yield K("C02.record", "other craft", "E", T, [["B", "actor", 1], ["C", "writer", 2]], 2000)
    yield K("C02.record", "ego as director", "E", T + [["E", "director"]], [["E", "director", 1], ["E", "actor", 1]], 2000)
    yield K("C02.record", "two crafts of one person", "E", T + [["B", "actor"]], [["B", "actor", 1], ["B", "writer", 1]], 2000)
    yield K("C02.record", "names that join alike", "E", [["E", "actor"], ["a actor", "writer"]], [["a", "actor", 1]], 2)
    yield K("C02.record", "ego not an actor", "B", T, [], 2000)
    yield K("C02.record", "negative years", "E", T, [["C", "director", -5]], -4)
    yield K("C02.record", "unknown craft", "E", T, [["C", "constructor", -5]], -4)
    crew = [["B", "writer"], ["C", "actor"], ["D", "actor"], ["F", "director"]]; prizes = [["B", "writer", 1], ["C", "actor", 2], ["D", "actor", 3], ["E", "actor", 4], ["F", "director", 5]]
    for at in range(5):      # the actor in question anywhere in the crew
        for last in (2, 4, 6): yield K("C02.record", f"in place {at + 1} of the crew, before {last}", "E", crew[:at] + [["E", "actor"]] + crew[at:], prizes, last)
        yield K("C02.record", f"name in place {at + 1}, asked for D", "D", crew[:at] + [["E", "actor"]] + crew[at:], prizes, 9)
    yield K("C02.mediated", "nobody", [])
    yield K("C02.mediated", "one group only", [["A", 1, 1, 1], ["B", 1, 0, 0]])
    yield K("C02.mediated", "no shared stratum", [["A", 1, 1, 1], ["B", 0, 0, 0]])
    yield K("C02.within", "nobody", [])
    yield K("C02.within", "case of names", [["a", 1, 1], ["A", 0, 0]])
    yield K("C02.within", "digits as names", [["1", 1, 1], ["01", 0, 0], ["1.0", 0, 1]])
    yield K("C02.within", "accents", [["é", 1, 1], ["e\u0301", 0, 0]])
    yield K("C02.chances", "largest effects", 1 - 1e-9, 20, 20)
    yield K("C02.chances", "smallest effects", 1e-9, -20, -20)
    yield K("C02.chances", "opposite", 0.5, 20, -20)
    yield K("C02.chances", "no effects", 0.3, 0, 0)
    yield K("C02.chances", "base zero", 0, 0, 0)
    r = random.Random(202)
    for i in range(25):
        n = r.randint(1, 9)
        yield K("C01.curve", f"random {i}", round(r.uniform(-3, 3), 2), round(r.uniform(-3, 3), 2), [[r.choice("ABCD"), 2000 + j, round(r.random(), 4)] for j in range(n)])
        yield K("C02.mediated", f"random {i}", [[f"P{j}", r.randint(0, 1), r.randint(0, 1), r.randint(0, 1)] for j in range(r.randint(2, 14))])
        yield K("C02.within", f"random {i}", [[r.choice("ABCD"), r.randint(0, 1), r.randint(0, 1)] for j in range(r.randint(2, 16))])
        yield K("C02.chances", f"random {i}", r.random(), r.uniform(-5, 5), r.uniform(-5, 5))
        crew = [["E", "actor"]] + [[p, c] for p in "ABCDE" for c in ("actor", "writer", "director") if r.random() < .4 and (p, c) != ("E", "actor")]
        yield K("C02.record", f"random {i}", "E", crew, [[r.choice("ABCDEF"), r.choice(["actor", "writer", "director"]), r.randint(1990, 2005)] for _ in range(r.randint(0, 9))], 2000)
