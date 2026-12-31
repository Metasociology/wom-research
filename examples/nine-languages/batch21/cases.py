"""Batch 21, worldview and friends at two waves. The two tables are held here by column, apart from the programs. They repeat what the
published code holds. The article itself was not opened here."""
import random
from decimal import Decimal, getcontext
from itertools import product
from common import *

IDS = {"1/R13.forward", "1/R13.published", "1/R13.reverse", "1/R13.second"}
FILES = ["arguments/ties.json"]
FIVE = Count(5); OUTCOMES = ["substances", "trouble", "volunteering"]; VIEWS = ["community", "expressive", "utilitarian", "theistic"]
TABLE1 = {"expressive": "129* 203* -305*", "utilitarian": "80 77 -303*", "theistic": "-211* -226* 27"}
ROWS = ["expressivist", "utilitarian", "theistic", "moral relativist", "friends using substances", "friends in trouble", "friends volunteering", "friends of the same religion", "adult network closure", "dating", "number of friends"]
TABLE2 = {"expressive": "1106*** 534** 553** 225 -9 -6 49 18 -162** 35 177", "utilitarian": "876*** 848*** 733** -120 -81 -172 -20 -40 -168* 34 270*",
          "theistic": "25 205 1242*** -391** 15 -67 82 58 61 -150 -28", "joint": "0*** 0** 0*** 0*** 0 0 0 0 0** 0 0"}
CONTRACT = {"1/R13.forward": Row(List(Row(NAME, NAME, FIVE, Opt(FIVE))), NAME, NAME), "1/R13.published": Row(Enum(*OUTCOMES), Enum(*VIEWS), Enum(*VIEWS)),
            "1/R13.reverse": Row(List(Row(NAME, NAME, FIVE, Opt(NAME))), NAME), "1/R13.second": Row(Enum(*ROWS))}


def forward(a):
    r, view, other = a; keyed(r); inside(view != other)
    return dict(standardized([(n, 0 if w == view else 1, m) for _, w, n, m in r if m is not None and w in (view, other)]), missing=sum(x[3] is None for x in r))


def reverse(a):
    r, view = a; keyed(r); return dict(standardized([(w, 0 if n else 1, int(z == view)) for _, w, n, z in r if z is not None]), missing=sum(x[3] is None for x in r))


def published(a):
    o, v, w = a; inside(v != w); getcontext().prec = 40; cell = lambda x: TABLE1[x].split()[OUTCOMES.index(o)]; value = lambda x: 0 if x == "community" else int(cell(x).strip("*")); tested = [x for x in (v, w) if x != "community"]
    return dict(ratio=float((Decimal(value(v) - value(w)) / 1000).exp()), differs="*" in cell(tested[0]) if len(tested) == 1 else None)


def second(a):
    i = ROWS.index(a[0]); cut = lambda s: (s.rstrip("*"), "*" * s.count("*")); z = {k: cut(s.split()[i]) for k, s in TABLE2.items()}
    return {k: m if k == "joint" else [float(Decimal(n) / 1000), m] for k, (n, m) in z.items()}


ORACLE = guard(CONTRACT, {"1/R13." + f.__name__: f for f in (forward, published, reverse, second)})
from common import published as _published
_ids = IDS
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/R13." + k, name, "new", json.loads(json.dumps(a)))
    for o, v, w in product(OUTCOMES, VIEWS, VIEWS): yield K("published", f"every pair, {o} {v} {w}", o, v, w)
    for x in (["substances"], "constructor", "__proto__"): yield K("published", f"not an outcome, {x}", x, "expressive", "community")
    for x in (["expressive"], "constructor", "__proto__", "toString"): yield K("published", f"not a response, {x}", "substances", x, "community"); yield K("published", f"not the other response, {x}", "substances", "community", x)
    for x in [*ROWS, *(["dating"],), "constructor", "Dating", "friends"]: yield K("second", f"every predictor, {x}", x)
    F = lambda name, v, w, *r: K("forward", name, [[f"p{i}", *x] for i, x in enumerate(r)], v, w); R = lambda name, v, *r: K("reverse", name, [[f"p{i}", *x] for i, x in enumerate(r)], v)
    yield F("nobody", "E", "C"); yield R("nobody", "E")
    yield F("the same view twice", "E", "E", ("E", 1, 1))
    yield F("nobody holds either view", "E", "C", ("T", 1, 1), ("T", 1, None))
    yield F("nobody was found again", "E", "C", ("E", 1, None), ("C", 1, None))
    yield F("everybody at every number", "E", "C", *((v, n, (n * 2 + (v == "E")) % 6) for v in "EC" for n in range(6)))
    yield F("unequal numbers at each level", "E", "C", *[("E", 0, 1)] * 3, *[("C", 0, 0)] * 1, *[("E", 5, 4)], *[("C", 5, 5)] * 4, ("E", 3, 0), ("C", 2, 0))
    yield F("views of properties", "constructor", "__proto__", ("constructor", 1, 2), ("__proto__", 1, 0))
    yield F("views apart by an accent", "\u00e9", "e\u0301", ("\u00e9", 1, 2), ("e\u0301", 1, 0))
    yield F("counts as floats", "E", "C", ("E", 1.0, 2.0), ("C", 1, 0.0))
    yield R("a view that nobody holds", "Z", ("E", 1, "E"), ("E", 0, "C"))
    yield R("five friends are some", "E", ("C", 5, "E"), ("C", 0, "C"), ("C", 1, "C"))
    yield R("nought as a float", "E", ("C", 0.0, "E"), ("C", 1, "C"))
    yield R("everybody has friends", "E", ("C", 1, "E"), ("E", 2, "C"))
    yield R("views of properties", "constructor", ("constructor", 1, "constructor"), ("constructor", 0, "__proto__"), ("__proto__", 1, "__proto__"), ("__proto__", 0, "constructor"))
    yield R("views apart by an accent", "\u00e9", ("\u00e9", 1, "\u00e9"), ("\u00e9", 0, "e\u0301"), ("e\u0301", 1, "e\u0301"))
    yield R("a view called null", "null", ("null", 1, "null"), ("null", 0, None))
    rng = random.Random(21)
    for i in range(60):
        n = rng.randint(1, 14); v = ["C", "E", "T"][:2 + i % 2]
        yield F(f"random {i}", *rng.sample(v, 2), *((rng.choice(v), rng.randint(0, 2 if i % 3 else 5), rng.choice([None, *range(6)])) for _ in range(n)))
        yield R(f"random {i}", rng.choice(v), *((rng.choice(v), rng.choice([0, 0, 1, 3]), rng.choice([None, *v, *v])) for _ in range(n)))
