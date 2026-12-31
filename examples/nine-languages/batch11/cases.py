"""Batch 11, collective efficacy in neighbourhoods. The chain of effects is worked out with fractions of the written decimals."""
import random
from common import *

IDS = {"1/C23.control", "1/C23.feedback", "1/C23.places", "1/C23.tasks"}
FILES = ["arguments/health.json"]
B = Real(-10, 10)
CONTRACT = {
    "1/C23.control": Row(List(Row(NAME, BIT, BIT, BIT, Real(0, 1e9)))),
    "1/C23.tasks": Row(List(Row(NAME, NAME, Opt(BIT)))),
    "1/C23.places": Row(List(Row(NAME, NAME)), List(Row(NAME, Count(10**6, 1)))),
    "1/C23.feedback": Row(B, B, B, B, B, Count(50, 1)),
}
W = lambda x: Q(repr(x))


def control(a):
    r = [(t, int(c == 1 and e == 1), y) for _, t, c, e, y in keyed(a[0])]
    return dict(efficacy=standardized([(t, 1 - e, y) for t, e, y in r]), ties=standardized([(e, 1 - t, y) for t, e, y in r]))


def tasks(a):
    inside(distinct([(p, t) for p, t, _ in a[0]])); g = {}
    for _, t, x in a[0]: g.setdefault(t, []).extend([] if x is None else [x])
    return [[t, num(avg(g[t])), len(g[t])] for t in sorted(g)]


def places(a):
    size = dict(keyed(a[1])); inside(all(v in size for e in a[0] for v in e))
    return [[p, *(share([e[k] for e in a[0]].count(p), n) for k in (1, 0))] for p, n in a[1]]


def feedback(a):
    d, c, t, f, b = map(W, a[:5]); e, v = [], []
    for k in range(int(a[5])): e.append(t * d + (b * v[-1] if k else 0)); v.append(c * d + f * e[-1])
    return dict(efficacy=[float(x) for x in e], violence=[float(x) for x in v], mediated=share(f * t * d, v[0]))


ORACLE = guard(CONTRACT, {"1/C23." + f.__name__: f for f in (control, tasks, places, feedback)})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/C23." + k, name, "new", list(a))
    C = lambda name, text: K("control", name, [[f"p{i}", *map(int, x[:3]), float(x[4:]) if "." in x else int(x[4:])] for i, x in enumerate(text.split())])
    yield C("nobody", "")
    yield C("cohesion alone and expectation alone", "010:4 001:6 011:1")
    yield C("no comparison inside either group of ties", "111:3 000:5")
    yield C("strata of unequal size", "111:1 111:2 110:9 011:3 000:4 000:8 000:0")
    yield C("tenths", "111:0.1 111:0.2 100:0.3 011:0.7 000:0.1 001:0.4")
    yield C("largest counts", "111:1000000000 100:0 011:0 000:1000000000")
    T = lambda name, *r: K("tasks", name, [list(x) for x in r])
    yield T("nobody")
    yield T("one task unanswered beside one answered", ["a", "x", None], ["b", "x", None], ["a", "y", 0])
    yield T("order of the tasks", *(["a", t, 1] for t in ("\U0001f600", "\uff61", "b", "B", "10", "9", "aa", "a")))
    yield T("the same person and task, once unanswered", ["a", "x", None], ["a", "x", 1])
    yield T("the borders of person and task", ["ab", "c", 1], ["a", "bc", 0])
    yield T("thirds", ["a", "x", 1], ["b", "x", 0], ["c", "x", 0])
    yield T("properties as names", ["constructor", "__proto__", 1], ["__proto__", "constructor", 0], ["a", "toString", None])
    P = lambda name, e, r: K("places", name, [list(x) for x in e], [list(x) for x in r])
    yield P("no events", [], [("A", 3), ("B", 7)])
    yield P("no areas", [], [])
    yield P("an event but no areas", [("A", "A")], [])
    yield P("an area without residents", [], [("A", 0)])
    yield P("more events than residents", [("A", "A")] * 5, [("A", 2)])
    yield P("the areas keep their order", [("Z", "A"), ("A", "Z"), ("Z", "Z")], [("Z", 3), ("A", 7), ("M", 1)])
    yield P("an area twice", [], [("A", 1), ("A", 2)])
    yield P("the home is unknown", [("C", "A")], [("A", 1)])
    yield P("one in a million", [("A", "B")], [("A", 10**6), ("B", 10**6)])
    yield P("properties as names", [("constructor", "__proto__")], [("constructor", 3), ("__proto__", 7)])
    F = lambda name, *a: K("feedback", name, *a)
    yield F("nothing", 0, 0, 0, 0, 0, 1)
    yield F("no disadvantage", 0, 1, 1, 1, 1, 3)
    yield F("limits", 10, 10, 10, 10, 10, 50)
    yield F("limits, alternating", 10, 10, 10, 10, -10, 50)
    yield F("limits, alternating, negative", -10, -10, 10, -10, 10, 49)
    yield F("feedback of one", 1, 1, 0, 1, 1, 50)
    yield F("feedback of minus one", 1, 1, 0, 1, -1, 50)
    yield F("feedback of one, in tenths", 0.7, 0.1, 0.2, 0.1, 10, 50)
    yield F("feedback just below one", 1, 0.2, 0.5, 0.99, 1, 50)
    yield F("the two paths cancel in whole numbers", 1, 6, 2, -3, 1, 4)
    yield F("the two paths cancel in tenths", 1, 0.3, 3, -0.1, 0, 3)
    yield F("the two paths cancel in tenths, with strong feedback", 1, 0.3, 0.1, -3, 10, 50)
    yield F("the two paths cancel in hundredths, with strong feedback", 3, 0.07, -0.7, 0.1, 10, 50)
    yield F("the two paths cancel in thousandths, with strong feedback", 0.9, -0.021, 0.003, 7, 9.9, 50)
    yield F("the two paths nearly cancel", 1, 0.3000001, 0.1, -3, 10, 20)
    yield F("the two paths nearly cancel, last digits", 1, 0.3, 0.1, -3.0000000000000004, 10, 20)
    yield F("very small direct path", 1, 1e-300, 0, 1, 0, 2)
    yield F("very small beside large", 1, 1e-300, 1, 1, 0.5, 5)
    yield F("very small paths cancel", 1, 1e-300, 1e-200, -1e-100, 2, 5)
    yield F("very small paths cancel but for one part in ten", 1, 1.1e-300, 1e-200, -1e-100, 2, 5)
    yield F("mediated share above one", 1, -0.2, 0.5, 1, 0, 2)
    yield F("fifty-one periods", 1, 1, 1, 1, 0, 51)
    yield F("half a period", 1, 1, 1, 1, 0, 0.5)
    yield F("periods as 3.0", 1, 0.5, 1, 1, 0.1, 3.0)
    rng = random.Random(1111)
    for i in range(12):      # products of two numbers with all their digits
        t, f = rng.uniform(-3, 3), rng.uniform(-3, 3); yield F(f"every digit {i}", rng.uniform(-3, 3), rng.uniform(-2, 2) if i % 2 else round(-t * f, 15 - i // 2), t, f, rng.uniform(-1, 1), 5)
    rng = random.Random(11)
    for i in range(30):
        n = rng.randint(1, 12)
        yield C(f"random {i}", " ".join(f"{rng.randint(0, 1)}{rng.randint(0, 1)}{rng.randint(0, 1)}:{rng.choice([rng.randint(0, 30), round(rng.uniform(0, 9), 1)])}" for _ in range(n)))
        yield T(f"random {i}", *({(f"p{rng.randint(0, 5)}", rng.choice(["x", "y", *WIDE])): rng.choice([0, 1, 1, None]) for _ in range(n)}.items() and
                                 [[p, t, x] for (p, t), x in sorted({(f"p{rng.randint(0, 5)}", rng.choice(["x", "y", *WIDE])): rng.choice([0, 1, 1, None]) for _ in range(n)}.items(), key=lambda z: rng.random())]))
        names = rng.sample("ABCDE", rng.randint(1, 5)); yield P(f"random {i}", [rng.choices(names, k=2) for _ in range(n)], [(p, rng.randint(1, 400)) for p in names])
        t, f = round(rng.uniform(-3, 3), 1), round(rng.uniform(-3, 3), 1)
        yield F(f"random {i}", round(rng.uniform(-3, 3), 1), float(-W(t) * W(f)) if i % 3 == 0 else round(rng.uniform(-2, 2), 2), t, f, round(rng.uniform(-4, 4), 1), rng.randint(1, 50))
