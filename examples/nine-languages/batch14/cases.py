"""Batch 14, brokerage. Sums of squares are exact fractions of the values as read; only the last root is a float."""
import random
from itertools import combinations
from math import sqrt
from common import *

IDS = {"1/F08.brokerage", "1/F08.category", "1/F08.contingency"}
FILES = ["arguments/classics.json"]
N9 = Real(-1e9, 1e9); PAIR = Row(NAME, NAME)
CONTRACT = {"1/F08.brokerage": Row(List(NAME), List(PAIR), NAME, List(PAIR)), "1/F08.category": Row(List(Row(NAME, NAME, N9, N9))),
            "1/F08.contingency": Row(List(Row(NAME, WHOLE, BIT, BIT, SHARE)), WHOLE)}


def brokerage(a):
    who, ties, ego, used = a; inside(distinct(who) and ego in who); e = edges(who, ties); near = {b for p, b in e if p == ego}
    holes = {frozenset(p) for p in combinations(near, 2) if p not in e}; acted = [frozenset(p) for p in used]
    inside(distinct(acted) and holes.issuperset(acted)); return dict(opportunities=len(holes), used=len(acted))


def category(a):
    keyed(a[0]); xx = yy = xy = Q(0)
    for h in {r[1] for r in a[0]}:
        g = [(Q(x), Q(y)) for _, k, x, y in a[0] if k == h]; n = len(g); sx = sum(x for x, _ in g); sy = sum(y for _, y in g)
        xx += sum(x * x for x, _ in g) - sx * sx / n; yy += sum(y * y for _, y in g) - sy * sy / n; xy += sum(x * y for x, y in g) - sx * sy / n
    r = sqrt(xy * xy / (xx * yy)) if xx and yy else None
    return dict(correlation=None if r is None else -r if xy < 0 else r, value=r, slope=float(xy / xx) if xx else None)


def contingency(a):
    return standardized([((f, l), n > a[1], v) for _, n, f, l, v in keyed(a[0])])


ORACLE = guard(CONTRACT, {"1/F08." + f.__name__: f for f in (brokerage, category, contingency)})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    yield from full("1/F08.brokerage", [["A", "E", "B", "C"], [["E", "A"], ["E", "B"], ["C", "E"], ["A", "B"]], "E", [["C", "A"], ["B", "C"]]], CONTRACT, "two pairs used")
    K = lambda k, name, *a: ("1/F08." + k, name, "new", list(a))
    B = lambda name, who, ties, ego, used: K("brokerage", name, list(who), [list(t) for t in ties], ego, [list(t) for t in used])
    star = [("E", x) for x in "ABC"]
    yield B("nobody", "", [], "E", [])
    yield B("alone", "E", [], "E", [])
    yield B("one contact", "EA", [("A", "E")], "E", [])
    yield B("a pair with the broker in it", "EABC", star, "E", [("E", "A")])
    yield B("a pair of strangers to the broker", "EABCD", star, "E", [("A", "D")])
    yield B("a contact with itself", "EABC", star, "E", [("A", "A")])
    yield B("a pair used twice", "EABC", star, "E", [("A", "B"), ("A", "B")])
    yield B("a pair used twice, turned round", "EABC", star, "E", [("A", "B"), ("B", "A")])
    yield B("every pair used", "EABC", star, "E", [("A", "B"), ("C", "B"), ("C", "A")])
    yield B("a pair with somebody unknown", "EABC", star, "E", [("A", "X")])
    yield B("two unknown", "EABC", star, "E", [("X", "Y")])
    yield B("a pair of lists", "EABC", star, "E", [(["A"], "B")])
    yield B("a pair with a number", "EABC", star, "E", [("A", 1)])
    yield B("a pair of three", "EABC", star, "E", [("A", "B", "C")])
    yield B("a stranger in the middle does not close the hole", "EABD", [("E", "A"), ("E", "B"), ("A", "D"), ("D", "B")], "E", [("B", "A")])
    yield B("names a comma could join", ["E", "A,B", "C", "A", "B,C"], [("E", "A,B"), ("E", "C"), ("E", "A"), ("E", "B,C")], "E", [("A,B", "C"), ("A", "B,C")])
    yield B("names of properties", ["constructor", "__proto__", "toString"], [("constructor", "__proto__"), ("constructor", "toString")], "constructor", [("toString", "__proto__")])
    yield B("names from both ends of the code points", ["E", *WIDE], [("E", WIDE[0]), ("E", WIDE[1])], "E", [(WIDE[1], WIDE[0])])
    C = lambda name, *r: K("category", name, [[f"m{i}", *x] for i, x in enumerate(r)])
    yield C("nobody")
    yield C("constraint alike, success not", ("a", 1, 1), ("a", 1, 2), ("b", 3, 1), ("b", 3, 9))
    yield C("each on a level of their own", ("a", 1, 1), ("b", 2, 5), ("c", 3, 3))
    yield C("positive", ("a", 1, 1), ("a", 2, 2), ("a", 3, 2.5))
    yield C("no relation at all", ("a", 1, 1), ("a", 2, 2), ("a", 3, 1))
    yield C("opposite directions cancel", ("a", 1, 1), ("a", 2, 2), ("b", 1, 2), ("b", 2, 1))
    yield C("large and close together", ("a", 1e9, 1), ("a", 1e9 - 1, 2), ("a", 1e9 - 2, 3.5))
    yield C("large on both sides", ("a", 1e9, -1e9), ("a", -1e9, 1e9), ("a", 1e9 - 1, -1e9))
    yield C("tenths alike", *[("a", 0.1, 0.7)] * 7, ("b", 1, 1), ("b", 2, 3))
    yield C("small numbers", ("a", 1e-200, 1e-200), ("a", 2e-200, 3e-200), ("a", 3e-200, 1e-200))
    yield C("small constraint, ordinary success", ("a", 1e-200, 1), ("a", 2e-200, 1), ("a", 3e-200, 1))
    yield C("a last digit apart", ("a", 0.3, 0.1), ("a", 0.1 + 0.2, 0.2), ("b", 0.3, 0.1), ("b", 0.3, 0.4))
    yield C("groups on very different scales", ("a", 1e9, 1), ("a", 0, 2), ("b", 1e-3, 5), ("b", 2e-3, 1))
    yield C("levels in other letters", ("\u00e9", 1, 1), ("e\u0301", 2, 2), ("E", 3, 3))
    M = lambda name, few, *r: K("contingency", name, [[f"c{i}", *x] for i, x in enumerate(r)], few)
    yield M("nobody", 0)
    yield M("exactly few", 10, (10, 1, 1, .5), (11, 1, 1, .25))
    yield M("few is nought", 0, (0, 0, 0, .5), (1, 0, 0, .25))
    yield M("all few", 5, (0, 0, 0, .5), (1, 0, 0, .25))
    yield M("all many", 0, (3, 0, 0, .5), (1, 0, 0, .25))
    yield M("four cells", 2, *[(n, f, l, v) for (n, v) in ((1, .9), (2, .3), (3, .2)) for f in (0, 1) for l in (0, 1)])
    yield M("two cells of unequal size", 2, (1, 0, 1, .9), (3, 0, 1, .1), (1, 1, 0, .2), (1, 1, 0, .4), (4, 1, 0, .8), (9, 0, 0, 1))
    yield M("tenths", 2, *[(1, 0, 0, .1)] * 10, (3, 0, 0, .1))
    rng = random.Random(14)
    for i in range(40):
        who = ["E", *"ABCDEF"[:rng.randint(1, 6)], rng.choice(["Z", *WIDE])]; q = rng.choice([.3, .6])
        ties = [rng.sample(p, 2) for p in combinations(who, 2) if rng.random() < (.8 if "E" in p else q)]; e = {frozenset(t) for t in ties}
        near = [x for x in who if frozenset((x, "E")) in e]; holes = [p for p in combinations(near, 2) if frozenset(p) not in e]
        used = [rng.sample(p, 2) for p in rng.sample(holes, rng.randint(0, len(holes)))]
        if i % 5 == 4: used.append(rng.sample(who, 2))
        yield B(f"random {i}", who, ties, "E", used)
        # The broker stands anywhere in the list and anywhere in the alphabet.
        some = list(dict.fromkeys(who)); names = dict(zip(some, rng.sample([*"ABEXZ", "a", "가", "가 나", *WIDE], len(some)))); near = [x for x in some[1:] if rng.random() < .8]; q = [p for p in combinations(some[1:], 2) if rng.random() < .4]
        holes = [p for p in combinations(near, 2) if p not in q]; new = lambda ps: [[names[x] for x in rng.sample(p, 2)] for p in ps]
        yield B(f"random {i}, the broker elsewhere", [names[x] for x in rng.sample(some, len(some))], new([("E", x) for x in near] + q), names["E"], new(rng.sample(holes, rng.randint(0, len(holes)))))
        s = 10 ** rng.randint(-3, 6); yield C(f"random {i}", *((rng.choice("abc"), round(rng.gauss(0, 1) * s, 3), rng.choice([rng.randint(0, 3), round(rng.gauss(5, 2), 4)])) for _ in range(rng.randint(1, 10))))
        yield M(f"random {i}", rng.randint(0, 5), *((rng.randint(0, 8), rng.randint(0, 1), rng.randint(0, 1), round(rng.random(), rng.randint(1, 4))) for _ in range(rng.randint(1, 12))))
