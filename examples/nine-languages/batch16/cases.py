"""Batch 16, access to resources, routes in a printed figure, and the return on capital. Every pair of variables of the figure
and every record of the process is listed. Attained status is compared after exact subtraction."""
import random
from itertools import product
from common import *

IDS = {"1/F11.access", "1/F11.propositions", "1/F11.routes", "1/F12.process"}
FILES = ["arguments/classics.json"]
P9 = Real(0, 1e9); MAYBE = Opt(BIT)
NAMES = ["attained", "contact", "education", "extensity", "network", "origin", "tie"]
CONTRACT = {"1/F11.access": Row(List(Row(NAME, P9)), Opt(NAME)), "1/F11.propositions": Row(List(Row(NAME, BIT, MAYBE, MAYBE, P9))),
            "1/F11.routes": Row(Enum(*NAMES), Enum(*NAMES)), "1/F12.process": Row(BIT, BIT, BIT, MAYBE)}
# Figure 1, printed page 473. Rows send arrows to columns in the order of NAMES.
SIGNS = dict(network=[1, 1, 0, 0, 0, 0, -1], education=[1, 1, 0, 0, 1, 0, 0], tie=[0, -1, 0, 0, 0, 0, 0], contact=[1, 0, 0, 0, 0, 0, 0],
             origin=[0, 0, 0, 0, 1, 0, 0], extensity=[0, 0, 0, 0, 1, 0, 0], attained=[0] * 7)


def access(a):
    c = dict(map(tuple, keyed(a[0]))); inside(a[1] is None or a[1] in c); v = sorted(map(Q, c.values()))
    return dict(highest=num(v[-1]) if v else None, count=len(c), range=num(v[-1] - v[0]) if v else None, used=None if a[1] is None else float(c[a[1]]))


def routes(a):
    s, e = a; inside(s != e); out = []
    # Every ordered choice of variables in between is tried, longest route four arrows and more.
    order = ["origin", "extensity", "education", "network", "tie", "contact", "attained"]
    for pick in product((0, 1), repeat=7):
        path = [n for n, x in zip(order, pick) if x]
        if len(path) > 1 and path[0] == s and path[-1] == e:
            sign = 1
            for p, q in zip(path, path[1:]): sign *= SIGNS[p][NAMES.index(q)]
            if sign: out.append([">".join(path), sign])
    return sorted(out)


def propositions(a):
    r = keyed(a[0]); inside(all((x[2] is None) == (x[3] is None) for x in r)); users = [x for x in r if x[3] is not None]
    return dict(resources=standardized([(x[1], 1 - x[3], x[4]) for x in users]), tie=standardized([(x[1], 1 - x[2], x[3]) for x in users]),
                position=num(less(avg([x[3] for x in users if x[1]]), avg([x[3] for x in users if not x[1]]))),
                informal=num(less(avg([x[4] for x in users]), avg([x[4] for x in r if x[3] is None]))))


def process(a):
    order = [a[0], a[1], a[2], a[3] or 0]; inside(order == sorted(order, reverse=True))
    return dict(capital=a[1] == a[2] == 1, processed=int(a[1] + a[2]), returned=None if a[3] is None else a[3] == 1)


ORACLE = guard(CONTRACT, {**{"1/F11." + f.__name__: f for f in (access, routes, propositions)}, "1/F12.process": process})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/F" + k, name, "new", list(a))
    for s, e in product([*NAMES, "Tie", "constructor"], repeat=2): yield K("11.routes", f"every pair, {s} to {e}", s, e)
    yield K("11.routes", "a list for a name", ["tie"], "attained")
    for v in product((0, 1), (0, 1), (0, 1), (None, 0, 1)): yield K("12.process", "every record, " + " ".join(map(str, v)), *v)
    yield K("12.process", "numbers written as floats", 1.0, 1.0, 1.0, 1.0)
    A = lambda name, c, used=None: K("11.access", name, [list(x) for x in c], used)
    yield A("nobody", [])
    yield A("nobody, but one was used", [], "a")
    yield A("status nought, used", [("a", 0), ("b", 0)], "b")
    yield A("floats and whole numbers", [("a", 2), ("b", 10.0), ("c", 9.5)], "b")
    yield A("a used number stays a float", [("a", 3.0)], "a")
    yield A("tenths", [("a", 0.1), ("b", 0.3), ("c", 0.2)], "c")
    yield A("large and close together", [("a", 1e9), ("b", 1e9 - 0.1)], "b")
    yield A("a list for the contact used", [("a", 1)], ["a"])
    yield A("names of properties", [("constructor", 1), ("__proto__", 2)], "__proto__")
    yield A("names apart by an accent", [("\u00e9", 1), ("e\u0301", 2)], "e\u0301")
    P = lambda name, *r: K("11.propositions", name, [[f"p{i}", *x] for i, x in enumerate(r)])
    yield P("nobody")
    yield P("nobody used a contact", (1, None, None, 5), (0, None, None, 3))
    yield P("everybody used one", (1, 1, 1, 5), (0, 0, 0, 3))
    yield P("contact unknown, tie known", (1, 1, None, 5))
    yield P("the same contact everywhere", (1, 1, 1, 5), (1, 0, 1, 7), (0, 1, 1, 1), (0, 0, 1, 2))
    yield P("one origin only", (1, 1, 1, 5), (1, 0, 0, 7), (1, None, None, 1))
    yield P("strata of unequal size", (1, 1, 1, 9), (1, 1, 0, 4), (0, 0, 1, 7), (0, 0, 0, 1), (0, 1, 0, 2), (0, 1, 0, 2.5), (0, None, None, 3))
    yield P("large and close together", (1, 1, 1, 1e9), (1, 0, 0, 1e9 - 0.1), (0, 0, 1, 1e9 - 3), (0, 1, 0, 1e9 - 3.3), (0, 1, 0, 1e9 - 7), (1, None, None, 1e9 - 0.7))
    yield P("tenths alike", *[(1, 1, 1, 0.1)] * 10, *[(1, 0, 0, 0.1)] * 3, (0, None, None, 0.1))
    yield P("the used numbers come second", (0, None, None, 3), (1, None, None, 8), (1, 0, 1, 2), (1, 0, 0, 1))
    rng = random.Random(16)
    for i in range(40):
        n = rng.randint(1, 6); c = [(p, rng.choice([rng.randint(0, 90), round(rng.uniform(0, 90), 2)])) for p in ["a", "b", "c", "d", *WIDE][:n]]; rng.shuffle(c)
        yield A(f"random {i}", c, rng.choice([None, *[x[0] for x in c]]))
        r = []
        for _ in range(rng.randint(1, 14)):
            t = [None, None] if rng.random() < .25 else [rng.randint(0, 1), rng.randint(0, 1)]; r.append((rng.randint(0, 1), *t, rng.choice([rng.randint(10, 90), round(rng.uniform(0, 90), 1)])))
        yield P(f"random {i}", *r)
