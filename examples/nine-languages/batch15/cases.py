"""Batch 15, claims, hiring, loans and motives. Three of the rules have few enough inputs to list them all."""
import random
from itertools import product
from common import *

IDS = {"1/F10.claim", "1/F10.hiring", "1/F10.loan", "1/F10.motives"}
FILES = ["arguments/classics.json"]
N9 = Real(-1e9, 1e9); MAYBE = Opt(BIT)
CONTRACT = {"1/F10.claim": Row(List(NAME, 1), List(NAME, 1), Opt(Row(N9, N9)), MAYBE, MAYBE), "1/F10.hiring": Row(WHOLE, WHOLE, WHOLE, BIT),
            "1/F10.loan": Row(List(Row(NAME, BIT, BIT)), BIT, BIT), "1/F10.motives": Row(Opt(Enum("nobody", "recipient", "community")), MAYBE, MAYBE, MAYBE)}


def claim(a):
    d, o, t, r, g = a
    c = dict(separate=not any(x == y for x in d for y in o), ordered=None if t is None else Q(t[1]) - Q(t[0]) > 0, rivals=None if r is None else r == 1, origin=None if g is None else g == 1)
    known = [x for x in c.values() if x is not None]
    return dict(c, ready=False if not all(known) else True if len(known) == 4 else None)


def hiring(a):
    m, o, j, closed = map(int, a)
    pool = m if closed else m + o                    # everybody in the pool has the same chance of one of the jobs
    chance = share(min(j, pool), pool)
    return dict(members=chance if m else None, outsiders=None if not o else 0.0 if closed else chance)


def loan(a):
    rows, complete, received = a; keyed(rows); able = [w * m for _, w, m in rows].count(1)
    # Worlds that fit: an unlisted lender exists or not, and only an incomplete roster leaves room for one.
    worlds = [able > 0 or extra for extra in ((False,) if complete else (False, True))]
    if received: worlds = [w for w in worlds if w]
    inside(worlds); return dict(willing=int(sum(w for _, w, _ in rows)), feasible=worlds[0] if len(set(worlds)) == 1 else None, received=received == 1)


def motives(a):
    def source(who, guarantee, bounded, schedule):
        if who == "nobody": return "bounded solidarity" if bounded else "value introjection"
        if who == "community" or guarantee: return "enforceable trust"
        return "market exchange" if schedule else "reciprocity"
    return sorted({source(*w) for w in product(*[(x,) if x is not None else z for x, z in zip(a, [("nobody", "recipient", "community")] + [(0, 1)] * 3)])})


ORACLE = guard(CONTRACT, {"1/F10." + f.__name__: f for f in (claim, hiring, loan, motives)})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/F10." + k, name, "new", list(a)); say = lambda v: " ".join("?" if x is None else str(x) for x in v)
    for w in product((None, "nobody", "recipient", "community"), (None, 0, 1), (None, 0, 1), (None, 0, 1)): yield K("motives", "every record, " + say(w), *w)
    for w in product((["a"], ["b", "a"]), (["a"], ["c"]), (None, [1, 2], [2, 2], [2, 1]), (None, 0, 1), (None, 0, 1)): yield K("claim", "every answer, " + say(w), *w)
    for w, m, c, r in product((0, 1), repeat=4): yield K("loan", f"every single lender, {w}{m}{c}{r}", [["kin", w, m]], c, r)
    for c, r in product((0, 1), repeat=2):
        yield K("loan", f"no lender listed, {c}{r}", [], c, r)
        yield K("loan", f"will and means in different people, {c}{r}", [["a", 1, 0], ["b", 0, 1]], c, r)
        yield K("loan", f"the last one can, {c}{r}", [["a", 1, 0], ["b", 0, 1], ["c", 1, 1]], c, r)
    yield K("loan", "numbers written as floats", [["a", 1.0, 1.0], ["b", 1.0, 0.0]], 1.0, 0.0)
    yield K("claim", "the same name twice in one list", ["a", "a"], ["b", "b"], [0, 1], 1, 1)
    yield K("claim", "names apart by a space", ["a"], ["a "], [0, 1], 1, 1)
    yield K("claim", "names apart by an accent", ["\u00e9"], ["e\u0301"], [0, 1], 1, 1)
    yield K("claim", "times a last digit apart", ["a"], ["b"], [0.3, 0.1 + 0.2], 1, 1)
    yield K("claim", "times below nought", ["a"], ["b"], [-2, -1.5], 1, 1)
    yield K("claim", "nought and minus nought", ["a"], ["b"], [-0.0, 0.0], 1, 1)
    yield K("claim", "names of properties", ["constructor"], ["__proto__"], [0, 1], 1, 1)
    for m, o, j, c in ((0, 0, 5, 0), (0, 0, 5, 1), (0, 3, 5, 0), (0, 3, 2, 1), (3, 0, 0, 0), (3, 4, 0, 1), (3, 4, 7, 0), (3, 4, 6, 0), (3, 4, 3, 1), (3, 4, 2, 1), (10**6, 10**6, 999999, 0), (10**6, 1, 10**6, 1), (1, 2, 1, 0), (3.0, 4.0, 1.0, 1.0)):
        yield K("hiring", f"{m} and {o} for {j}, {c}", m, o, j, c)
    rng = random.Random(15); bit = lambda: rng.randint(0, 1)
    for i in range(40):
        yield K("hiring", f"random {i}", rng.randint(0, 50), rng.randint(0, 50), rng.randint(0, 60), bit())
        yield K("loan", f"random {i}", [[f"p{j}", bit(), bit()] for j in range(rng.randint(1, 6))], bit(), bit())
        some = lambda: [rng.choice(["a", "b", "c", "d", *WIDE]) for _ in range(rng.randint(1, 3))]
        yield K("claim", f"random {i}", some(), some(), rng.choice([None, [round(rng.uniform(-9, 9), 2), round(rng.uniform(-9, 9), 2)]]), rng.choice([None, 0, 1, 1]), rng.choice([None, 0, 1, 1]))
