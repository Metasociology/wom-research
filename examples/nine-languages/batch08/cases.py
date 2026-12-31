"""Batch 08, schooling and trust in log odds and in probability, and the trust of a place."""
import random
from decimal import Decimal as D, localcontext
from common import *

IDS = {"1/C11.gap", "1/C11.pooled"}
FILES = ["arguments/health.json"]
F = Real(-50, 50)
CONTRACT = {"1/C11.gap": Row(F, F, F, F, F, F), "1/C11.pooled": Row(List(Row(NAME, NAME, Opt(N))))}


def gap(a):
    with localcontext() as c:
        c.prec = 60
        base, trust, school, both, lo, hi = map(D, a); inside(lo < hi)
        odds = lambda z: z.exp()
        out = [(school + both * t, base + trust * t) for t in (lo, hi)]
        # One odds ratio times the other odds. The share is odds / (1 + odds).
        return dict(logOdds=[float(g) for g, _ in out], probability=[float(1 / (1 + odds(-(z + g))) - 1 / (1 + odds(-z))) for g, z in out])


def pooled(a):
    rows = keyed(a[0]); got = lambda place, but=None: num(avg([t for p, q, t in rows if q == place and p != but and t is not None]))
    return [[p, got(q), got(q, p)] for p, q, _ in rows]


ORACLE = guard(CONTRACT, {"1/C11.gap": gap, "1/C11.pooled": pooled})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 2, True)
    K = lambda k, name, *a: ("1/" + k, name, "new", list(a))
    T = lambda name, *a: K("C11.gap", name, *a)
    yield T("all nought", 0, 0, 0, 0, 0, 1)
    yield T("the same trust twice", 0, 0, 1, 1, 2, 2)
    yield T("trust a hair apart", 0, 1, 1, 1, 2, 2 + 2**-50)
    yield T("limits of every input", 50, 50, 50, 50, -50, 50)
    yield T("limits, other signs", -50, 50, -50, 50, -50, 50)
    yield T("certain either way", 0, 50, 50, 0, -50, 50)
    yield T("over the limit", 50.5, 0, 0, 0, 0, 1)
    yield T("a very small chance", -40, 0, 1, 0, 0, 1)
    yield T("a very large chance", 40, 0, -1, 0, 0, 1)
    yield T("tenths", 0.1, 0.2, 0.3, 0.4, 0.5, 0.6)
    yield T("log odds cancel", 0, 0, 0.3, -0.1, 3, 4)
    yield T("truth value", 0, 0, 0, 0, False, True)
    P = lambda name, *a: K("C11.pooled", name, *a)
    yield P("nobody", [])
    yield P("one answer", [["a", "X", 0]])
    yield P("no answer at all", [["a", "X", None], ["b", "X", None]])
    yield P("nought is an answer", [["a", "X", 0], ["b", "X", None], ["c", "X", 2]])
    yield P("place without answers beside one with", [["a", "X", None], ["b", "Y", 3], ["c", "Y", 4]])
    yield P("tenths", [["a", "X", 0.1], ["b", "X", 0.2], ["c", "X", 0.3], ["d", "X", 0.7]])
    yield P("one large answer among small ones", [["a", "X", 1e9], ["b", "X", 0.1]])
    yield P("one large answer among three", [["a", "X", 0.1], ["b", "X", 1e9], ["c", "X", 0.2]])
    yield P("large answers cancel", [["a", "X", 1e9], ["b", "X", 0.1], ["c", "X", -1e9]])
    yield P("large answers cancel, small first", [["a", "X", 0.1], ["b", "X", 0.7], ["c", "X", 1e9], ["d", "X", -1e9], ["e", "X", 1e-3]])
    yield P("a very small answer", [["a", "X", 1e-9], ["b", "X", 1], ["c", "X", 1]])
    yield P("over the limit", [["a", "X", 1e9 + 1]])
    yield P("person twice", [["a", "X", 1], ["a", "Y", 1]])
    yield P("places apart by an accent and a space", [["a", "\u00e9", 1], ["b", "e\u0301", 2], ["c", "\u00e9 ", 3]])
    yield P("whole numbers in two notations", [["a", "X", 1.0], ["b", "X", 2]])
    yield P("person and place share a name", [["X", "X", 1], ["Y", "X", 2], ["Z", "Y", 3]])
    yield P("names of properties", [["constructor", "__proto__", 1], ["__proto__", "__proto__", 2], ["b", "constructor", 3]])
    rng = random.Random(8)
    for i in range(40):
        lo = round(rng.uniform(-10, 10), 2)
        yield T(f"random {i}", *(round(rng.uniform(-5, 5), rng.randint(1, 4)) for _ in range(4)), lo, lo + rng.choice([.01, 1, 3.7]))
        n = rng.randint(1, 12); size = rng.choice([1, 10, 1e6])
        yield P(f"random {i}", [[f"p{j}", rng.choice(["X", "Y", *WIDE]), rng.choice([None, *[round(rng.uniform(-size, size), 3)] * 4])] for j in range(n)])
