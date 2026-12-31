"""Batch 07, trust and health in two kinds of places among people of the same schooling."""
import random
from common import *

IDS = {"1/C11.composition"}
FILES = ["arguments/health.json"]
CONTRACT = {"1/C11.composition": Row(List(Row(NAME, BIT, NAME, BIT)))}
ORACLE = guard(CONTRACT, {"1/C11.composition": lambda a: standardized([(g, 1 - p, y) for _, p, g, y in keyed(a[0])])})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 3, True)
    G = lambda name, a: ("1/C11.composition", name, "new", [a])
    rows = lambda text: [[f"p{i}", int(x[0]), x[2:], int(x[1])] for i, x in enumerate(text.split())]
    yield G("nobody", [])
    yield G("one person", rows("11x"))
    yield G("one place only", rows("11x 10y 11y"))
    yield G("no group in both places", rows("11x 00y"))
    yield G("one of three groups in both places", rows("11x 00x 01y 11z 10z"))
    yield G("equal rates in every group, unequal in all", rows("11x 11x 10x 01x 01x 00x 00x 00x 00x 10y 00y 00y 00y"))
    yield G("the sign turns", rows("11x 11x 11x 10x 01x 10y 00y 00y 00y 00y 00y 01y"))
    yield G("weights by size, not by place", rows("11x 00x 00x 00x 00x 10y 01y"))
    yield G("thirds", rows("11x 10x 10x 01x 01x 00x 10y 11y 00y"))
    yield G("sevenths", rows("11x 10x 10x 10x 10x 10x 10x 01x 01x 00x 00x 00x 00x 00x 10y 01y 01y"))
    yield G("person twice", [["a", 1, "x", 1], ["a", 0, "x", 0]])
    yield G("truth values", [["a", True, "x", 1], ["b", 0, "x", 0]])
    yield G("truth value for the outcome", [["a", 1, "x", 1], ["b", 0, "x", False]])
    yield G("whole numbers in two notations", [["a", 1.0, "x", 1], ["b", 0.0, "x", 0], ["c", 1, "x", 0.0]])
    yield G("groups apart by an accent", [["a", 1, "\u00e9", 1], ["b", 0, "e\u0301", 0]])
    yield G("groups apart by a capital and a space", [["a", 1, "x", 1], ["b", 0, "X", 0], ["c", 0, "x ", 0]])
    yield G("groups named by numbers", [["a", 1, "1", 1], ["b", 0, "1.0", 0], ["c", 0, "01", 1], ["d", 0, "1", 0]])
    yield G("names of properties", [["constructor", 1, "__proto__", 1], ["__proto__", 0, "__proto__", 0], ["toString", 0, "constructor", 1]])
    rng = random.Random(7)
    for i in range(60):
        n, k = rng.randint(2, 24), rng.randint(1, 5)
        yield G(f"random {i}", [[f"p{j}", rng.randint(0, 1), rng.choice(["low", "middle", "high", *WIDE][:k]), int(rng.random() < .4)] for j in range(n)])
