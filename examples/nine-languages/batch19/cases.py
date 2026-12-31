"""Batch 19, networks and support in two studies. Table 2 is compared with the published targets and with its own totals only.
The two articles were not opened here."""
import random
from itertools import product
from common import *

IDS = {"1/R03.available", "1/R03.density", "1/R03.order", "1/R03.related", "1/R03.together", "1/R05.explain", "1/R05.supply"}
FILES = ["arguments/ties.json"]
N9 = Real(-1e9, 1e9); CLOSE = dict(friends=Q(1), family=Q(3, 4), acquaintances=Q(1, 2), strangers=Q(0), dislike=Q(0))
# Signs by predictor, one string for each outcome: known, discuss, density, sex, race, age.
SIGNS = {"age squared": "000100", "asian": "00-0+-", "black": "--00+0", "female": "0-0-00", "hispanic": "--00+0", "native": "0000-0", "other": "0000+0",
         "extroversion": "+++00-", "openness": "0000+0", "quality": "00+000", "accuracy": "0000+0"}
OUTCOMES = ["known", "discuss", "density", "sex", "race", "age"]
CONTRACT = {"1/R03.available": Row(List(Row(NAME, WHOLE)), NAME, List(NAME)), "1/R03.density": Row(List(Opt(Enum(*CLOSE)))), "1/R03.order": Row(List(Row(NAME, BIT, BIT, N9))),
            "1/R03.related": Row(Enum(*OUTCOMES)), "1/R03.together": Row(List(Row(NAME, BIT, BIT, BIT, N9))), "1/R05.explain": Row(List(Row(NAME, BIT, BIT, BIT, BIT))), "1/R05.supply": Row(List(Row(NAME, WHOLE, SHARE), 1))}


def available(a):
    people = [(g, i) for g, n in keyed(a[0]) for i in range(int(n))] if sum(r[1] for r in a[0]) < 3000 else None
    size = dict(map(tuple, keyed(a[0]))); own, met = a[1:]; inside(size.get(own, 0) >= 1 and sum(size.values()) > 1 and all(g in size for g in met))
    left = {g: int(n) - (g == own) for g, n in size.items()}; inside(all(met.count(g) <= n for g, n in left.items()))
    if people: others = [g for g, i in people if (g, i) != (own, 0)]; expected = Q(sum(g != own for g in others), len(others))      # everybody but this person, one by one
    else: expected = Q(sum(n for g, n in left.items() if g != own), sum(left.values()))
    seen = avg([g != own for g in met]); return dict(observed=num(seen), expected=float(expected), excess=num(less(seen, expected)))


def density(a):
    known = [CLOSE[p] for p in a[0] if p is not None]; return dict(density=num(avg(known)), missing=len(a[0]) - len(known), ifZero=share(sum(known), len(a[0])))


def order(a):
    r = keyed(a[0]); gap_ = lambda f: less(*(avg([y for _, t, g, y in r if (t, g) == (k, f)]) for k in (1, 0))); b, c = gap_(1), gap_(0)
    return dict(before=num(b), after=num(c), interaction=num(less(c, b)))


def related(a):
    col = OUTCOMES.index(a[0]); ids = list(SIGNS); pick = lambda names: [[p, {"+": 1, "1": 1, "-": -1}[SIGNS[p][col]]] for p in names if SIGNS[p][col] in "+-1"]
    return dict(opportunity=pick(ids[:7]), preference=pick(ids[7:9]), ability=pick(ids[9:]), unmarked=[["openness", -1]] if a[0] == "density" else [])


def together(a): return apart_jointly([(r[1:4], r[4]) for r in keyed(a[0])], ("opportunity", "preference", "ability"))
def explain(a): return apart_jointly([(r[1:4], r[4]) for r in keyed(a[0])], ("strength", "parentChild", "woman"))


def supply(a):
    r = keyed(a[0]); W = lambda x: Q(repr(x)); p = {k: W(q) for k, _, q in r}; s = {k: int(n) * W(q) for k, n, q in r}; top = lambda d: sorted(k for k in d if not any(v > d[k] for v in d.values()))
    return dict(supply=[[k, float(s[k])] for k, _, _ in r], total=float(sum(s.values())), likeliest=top(p), largest=top(s))


ORACLE = guard(CONTRACT, {**{"1/R03." + f.__name__: f for f in (available, density, order, related, together)}, **{"1/R05." + f.__name__: f for f in (explain, supply)}})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/R0" + k, name, "new", json.loads(json.dumps(a)))
    for o in [*OUTCOMES, "Known", "constructor", "__proto__"]: yield K("3.related", "every outcome, " + o, o)
    yield K("3.related", "a list for a word", ["known"])
    D = lambda name, *p: K("3.density", name, p)
    yield D("nobody")
    for n in range(1, 3):
        for p in product([None, *CLOSE], repeat=n): yield D(f"every answer of {n}, " + " ".join(map(str, p)), *p)
    yield D("a list for a word", ["friends"], "family")
    yield D("names of properties", "constructor")
    yield D("three thirds", "friends", "strangers", "strangers", None, None, "family", "dislike")
    A = lambda name, size, own, met: K("3.available", name, size, own, met)
    yield A("everybody of one group", [["A", 5]], "A", ["A"])
    yield A("one person in all", [["A", 1]], "A", [])
    yield A("nobody at all", [["A", 0]], "A", [])
    yield A("nobody in the list", [], "A", [])
    yield A("all the others", [["A", 2], ["B", 3]], "A", ["A", "B", "B", "B"])
    yield A("one too many of one's own group", [["A", 2], ["B", 3]], "A", ["A", "A"])
    yield A("one too many of another group", [["A", 2], ["B", 3]], "A", ["B"] * 4)
    yield A("the only one of the group", [["A", 1], ["B", 3]], "A", ["B"])
    yield A("a contact of an unlisted group", [["A", 2], ["B", 3]], "A", ["C"])
    yield A("a contact in a list", [["A", 2], ["B", 3]], "A", [["B"]])
    yield A("a list for one's own group", [["A", 2], ["B", 3]], ["A"], ["B"])
    yield A("sizes as floats", [["A", 2.0], ["B", 3.0]], "A", ["B"])
    yield A("very large groups", [["A", 10**6], ["B", 10**6], ["C", 1]], "C", ["A", "B", "B"])
    yield A("groups of properties", [["constructor", 2], ["__proto__", 3]], "constructor", ["__proto__", "constructor"])
    yield A("groups apart by an accent", [["\u00e9", 2], ["e\u0301", 3]], "\u00e9", ["e\u0301"])
    O = lambda name, *r: K("3.order", name, [[f"p{i}", *x] for i, x in enumerate(r)])
    yield O("nobody")
    yield O("only asked first", (1, 1, 5), (0, 1, 2))
    yield O("large and close together", (1, 1, 1e9), (0, 1, 1e9 - .1), (1, 0, 1e9 - 1), (0, 0, 1e9 - .7), (0, 0, 1e9 - .2))
    yield O("tenths alike", *[(t, f, .1) for t in (0, 1) for f in (0, 1) for _ in range(3 + 2 * t + f)])
    yield O("unequal cells", (1, 1, 1.5), (1, 1, 2), (0, 1, 4), (1, 0, -3), (0, 0, 2), (0, 0, 2.5), (0, 0, 7))
    T = lambda name, *r: K("3.together", name, [[f"p{i}", *x] for i, x in enumerate(r)]); E = lambda name, *r: K("5.explain", name, [[f"t{i}", *x] for i, x in enumerate(r)])
    yield T("nobody"); yield E("nobody"); yield E("one tie", (1, 1, 1, 1))
    yield T("every kind of person once", *((*f, 2 * f[0] - f[1] + .5 * f[2]) for f in product((0, 1), repeat=3)))
    yield T("large and close together", *((*f, 1e9 - 10 + 2 * f[0] - f[1] + .1 * f[2]) for f in product((0, 1), repeat=3)), (1, 1, 1, 1e9))
    yield T("nobody alike in the other two", (1, 0, 0, 5), (0, 1, 0, 3), (0, 0, 1, 1))
    yield E("every kind of tie once", *((*f, f[0] & f[2]) for f in product((0, 1), repeat=3)))
    S = lambda name, *r: K("5.supply", name, r)
    yield S("none", )
    yield S("nobody to ask", ("A", 0, .9), ("B", 0, .3))
    yield S("nobody helps", ("A", 5, 0), ("B", 7, 0.0))
    yield S("three tenths are not three times a tenth in floats", ("A", 3, .1), ("B", 1, .3))
    yield S("the other way round", ("A", 1, .3), ("B", 3, .1))
    yield S("thirds as far as they are written", ("A", 3, .3333333333333333), ("B", 1, 1))
    yield S("larger by the last digit", ("A", 1, .30000000000000004), ("B", 3, .1))
    yield S("very small shares", ("A", 10**6, 5e-324), ("B", 10**6 - 1, 5e-324))
    yield S("a tie in both, by code point", (WIDE[1], 2, .5), (WIDE[0], 2, .5), ("b", 2, .5), ("B", 2, .5), ("10", 2, .5), ("9", 2, .5))
    yield S("names of properties", ("constructor", 1, .5), ("__proto__", 1, .5))
    rng = random.Random(19); b = lambda: rng.randint(0, 1)
    for i in range(35):
        g = ["A", "B", "C", WIDE[0]][:rng.randint(1, 4)]; size = [[x, rng.randint(0, 6)] for x in g]; own = rng.choice(g); pool = [x for x, n in size for _ in range(n)]
        if own in pool: pool.remove(own)
        met = rng.sample(pool, rng.randint(0, len(pool))) + ([rng.choice(g)] if i % 5 == 4 else []); yield A(f"random {i}", size, own, met)
        yield D(f"random {i}", *(rng.choice([None, *CLOSE]) for _ in range(rng.randint(3, 9)))); y = lambda: rng.choice([rng.randint(-5, 5), round(rng.gauss(3, 2), 2)])
        yield O(f"random {i}", *((b(), b(), y()) for _ in range(rng.randint(1, 12))))
        yield T(f"random {i}", *((b(), b(), b(), y()) for _ in range(rng.randint(1, 14))))
        yield E(f"random {i}", *((b(), b(), b(), b()) for _ in range(rng.randint(1, 14))))
        yield S(f"random {i}", *((x, rng.randint(0, 12), rng.randint(0, 10) / 10) for x in "ABCDEF"[:rng.randint(1, 6)]))
