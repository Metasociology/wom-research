"""Batch 05, moves between districts, the make-up of places, and distrust between inequality and deaths."""
import random
from common import *

IDS = {"1/C07.moves", "1/C07.position", "1/C09.composition", "1/C09.pathway"}
FILES = ["arguments/fields.json", "arguments/health.json"]
CONTRACT = {
    "1/C07.moves": Row(List(Row(NAME, NAME, NAME, WHOLE)), Opt(NAME)),
    "1/C07.position": Row(List(Row(NAME, WHOLE, WHOLE, WHOLE), 1)),
    "1/C09.composition": Row(List(Row(NAME, BIT, NAME, BIT))),
    "1/C09.pathway": Row(Real(-1, 1), Real(-1, 1), Real(-1, 1)),
}


def moves(a):
    flows, age = a
    inside(age is None or any(r[2] == age for r in flows))
    use = [(x, y, int(n)) for x, y, g, n in flows if age is None or g == age]
    out = []
    for p in sorted({r[0] for r in flows} | {r[1] for r in flows}):
        end = [n * ((y == p) - (x == p)) for x, y, n in use]        # a move inside a district gives nought
        out.append([p, sum(n for n in end if n > 0), -sum(n for n in end if n < 0), sum(end)])
    return out


def position(a):
    rows = keyed(a[0]); top = lambda k: sorted(r[0] for r in rows if not any(s[k] > r[k] for s in rows))
    return dict(residents=top(1), arrivals=top(2), departures=top(3), net=[[r[0], int(r[2]) - int(r[3])] for r in rows])


def pathway(a):
    x, y, z = (Q(repr(r)) for r in a)      # the numbers as written. Inequality and distrust, inequality and deaths, distrust and deaths
    inside(abs(x) < 1 and 1 + 2 * x * y * z - x * x - y * y - z * z >= Q(-1, 10**12))
    # The two normal equations of the standardized regression.
    second = (z - x * y) / (1 - x * x); direct = y - x * second
    assert direct + x * second == y and x * direct + second == z
    return dict(direct=float(direct), second=float(second), through=float(x * second))


ORACLE = guard(CONTRACT, {"1/C07.moves": moves, "1/C07.position": position, "1/C09.pathway": pathway,
                          "1/C09.composition": lambda a: standardized([(g, 1 - p, y) for _, p, g, y in keyed(a[0])])})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 2, True)
    K = lambda k, name, *a: ("1/" + k, name, "new", list(a))
    M = lambda name, *a: K("C07.moves", name, *a)
    yield M("no flows", [], None)
    yield M("no flows, one age", [], "old")
    yield M("only moves inside", [["P", "P", "old", 5]], None)
    yield M("only moves inside, one age", [["P", "P", "old", 5]], "old")
    yield M("no households", [["P", "Q", "old", 0]], None)
    yield M("one flow in two rows", [["P", "Q", "old", 3], ["P", "Q", "old", 4]], None)
    yield M("a million in each of three rows", [["P", "Q", "old", 10**6], ["R", "Q", "old", 1e6], ["Q", "R", "young", 10**6]], None)
    yield M("over a million", [["P", "Q", "old", 10**6 + 1]], None)
    yield M("households in two notations", [["P", "Q", "old", 3.0], ["Q", "P", "old", 2]], None)
    yield M("districts without a move at this age", [["P", "Q", "old", 3], ["R", "S", "young", 4]], "old")
    yield M("order of districts", [[WIDE[1], "b", "old", 3], [WIDE[0], "a", "old", 4], ["B", "\u00e9", "old", 1], ["e\u0301", "z", "old", 1]], None)
    yield M("age called null", [["P", "Q", "null", 3], ["P", "Q", "x", 4]], "null")
    yield M("age in a list", [["P", "Q", "old", 3]], ["old"])
    yield M("age in an object", [["P", "Q", "old", 3]], {})
    yield M("age false", [["P", "Q", "old", 3]], False)
    yield M("property names", [["constructor", "__proto__", "toString", 3], ["__proto__", "x", "toString", 2]], "toString")
    P = lambda name, *a: K("C07.position", name, *a)
    yield P("no district", [])
    yield P("one district", [["P", 0, 0, 0]])
    yield P("all equal, order of names", [[WIDE[1], 1, 1, 1], [WIDE[0], 1, 1, 1], ["b", 1, 1, 1], ["a", 1, 1, 1]])
    yield P("two lead", [["Q", 5, 1, 9], ["P", 5, 2, 9], ["R", 4, 2, 0]])
    yield P("equal in two notations", [["Q", 5.0, 1, 9], ["P", 5, 2, 9.0]])
    yield P("largest", [["Q", 10**6, 0, 10**6], ["P", 1e6, 10**6, 0]])
    yield P("over the limit", [["Q", 10**6 + 1, 0, 0]])
    yield P("district twice", [["Q", 1, 0, 0], ["Q", 2, 0, 0]])
    yield P("text among numbers", [["Q", "9", 0, 0], ["P", 10, 0, 0]])
    G = lambda name, *a: K("C09.composition", name, *a)
    yield G("nobody", [])
    yield G("one person", [["a", 1, "x", 1]])
    yield G("one place only", [["a", 1, "x", 1], ["b", 1, "y", 0]])
    yield G("no group in both places", [["a", 1, "x", 1], ["b", 0, "y", 0]])
    yield G("one group in both places", [["a", 1, "x", 1], ["b", 0, "x", 0], ["c", 0, "y", 1]])
    yield G("unequal groups", [["a", 1, "x", 1], ["b", 0, "x", 0], ["c", 0, "x", 0], ["d", 1, "y", 0], ["e", 0, "y", 1], ["f", 1, "y", 1], ["g", 1, "y", 1]])
    yield G("person twice", [["a", 1, "x", 1], ["a", 0, "x", 0]])
    yield G("truth values", [["a", True, "x", 1], ["b", 0, "x", 0]])
    yield G("whole numbers in two notations", [["a", 1.0, "x", 1], ["b", 0.0, "x", 0], ["c", 1, "x", 0.0]])
    yield G("groups apart by an accent", [["a", 1, "\u00e9", 1], ["b", 0, "e\u0301", 0]])
    yield G("groups apart by a capital and a space", [["a", 1, "x", 1], ["b", 0, "X", 0], ["c", 0, "x ", 0]])
    W = lambda name, *a: K("C09.pathway", name, *a)
    yield W("nothing goes together", 0, 0, 0)
    yield W("whole numbers", 0, 1, 0)
    yield W("whole numbers, opposite", 0, 0, -1)
    yield W("the first is one", 1, 0.5, 0.5)
    yield W("the first is minus one", -1, 0.5, -0.5)
    yield W("the others are one", 0.5, 1, 0.5)
    yield W("both others are one", 0.5, 1, 1)
    yield W("just possible", 0.6, 0.96, 0.8)
    yield W("just possible, opposite", 0.6, 0, 0.8)
    yield W("just possible in halves", 0.5, -0.5, 0.5)
    yield W("a millionth too far", 0.6, 0.960001, 0.8)
    yield W("a millionth inside", 0.6, 0.959999, 0.8)
    yield W("close to one", 0.999, 0.5, 0.5)
    yield W("over one", 0.5, 1.0001, 0.5)
    yield W("all through, negative", -0.5, 0.25, -0.5)
    yield W("a third", 0.3, 0.1, 0.2)
    # The first edition only looked at these two, since floats magnify the last digit of the inputs. As written they have one answer.
    yield W("very close to one", 1 - 1e-6, 0.5, 0.5)
    yield W("nearly one", 1 - 1e-9, 0.5, 0.5)
    rng = random.Random(5)
    for i in range(20):
        where = rng.sample(["P", "Q", "R", "S", *WIDE], rng.randint(2, 5)); ages = ["young", "middle", "old"]
        flows = [[rng.choice(where), rng.choice(where), rng.choice(ages), rng.randint(0, 900)] for _ in range(rng.randint(1, 9))]
        yield M(f"random {i}", flows, rng.choice([None, *ages]))
        yield P(f"random {i}", [[p, *(rng.randint(0, 4) for _ in range(3))] for p in where])
        yield G(f"random {i}", [[f"p{j}", rng.randint(0, 1), rng.choice(["x", "y", "z", "\u00e9"]), rng.randint(0, 1)] for j in range(rng.randint(2, 14))])
        while True:
            t = [round(rng.uniform(-.98, .98), 2) for _ in range(3)]; d = 1 + 2 * t[0] * t[1] * t[2] - sum(x * x for x in t)
            if abs(d) > 1e-6: break
        yield W(f"random {i}", *t)
    yield from edges_of_pathway(W)
    # Exactly on the edge. The first edition had no case that told "at least" from "more than" here.
    for raw in ("[0,0.000001,1]", "[0,0.000001,-1]", "[0,1,0.000001]", "[0,-1,0.000001]"): yield "1/C09.pathway", "exactly on the edge", "review", raw
    # The same number in other notations, and with more digits than a float keeps.
    for raw in ("[0.30,0.10,0.2000]", "[3e-1,1E-1,0.2e0]", "[-0.0,0.5,0.5]", "[0.10000000000000001,0.2,0.30000000000000000001]", "[0.29999999999999998889776975,0.1,0.2]"): yield "1/C09.pathway", "other notations", "new", raw
    yield "1/C07.position", "the first and the last letter that takes two escapes", "new", '[[["\\ud800\\udc00",3,0,1],["\\udbff\\udfff",4,1,0]]]'
    # Decimals that as.numeric in R (the first four) or double.Parse in C# (the last four) reads one step away from the nearest float.
    for raw in ("[0.2523656730693411,0.2523646730693411,1]", "[0.1480940972933341,0.1480930972933341,1]", "[0.3160241987252993,0.3160251987252993,1]", "[0.1082067125849134,0.1082077125849134,1]",
                "[0.2456822760285,0.24568327602850001,1]", "[0.9628959,0.9628969000000001,1.0]", "[-0.9999999999999996,-0.19529476240121801,0.19529478530879607]", "[0.9999999999990971,0.8287258666899734,0.8287255359883197]"): yield "1/C09.pathway", "a decimal that is read one step off", "new", raw


def edges_of_pathway(W):
    """Near one, on both sides of the edge -1e-12, and each with the last two correlations exchanged."""
    def both(name, a, c, b): yield W(name, a, c, b); yield W(name + ", exchanged", a, b, c)
    for a in ("0.9999999999999999", "0.99999999999999", "0.999999999999", "0.99999999", "0.9999"):
        for s in (1, -1):
            for t in (.3, .8, 1, .1234567890123456): yield from both("the others alike", s * float(a), t, s * t)
    for a in (1e-6, 1e-7, 1.0000000000000002e-6, 9.999999999999999e-7, 1.000001e-6):
        for s in (1, -1): yield from both("on the edge, a small first", s * a, 0, 1); yield from both("on the edge, a small other", 0, s * a, 1); yield from both("on the edge, a small other", 0, s * a, -1)
    rng = random.Random(9)
    for _ in range(60):          # 1 - a*a - b*b - c*c + 2abc is -(b-a)^2 when c is one, so a millionth is the edge
        a = round(rng.uniform(-.99, .99), rng.randint(1, 9)); s = rng.choice((1, -1))
        for far in ("0.000001", "0.00000099999999", "0.00000100000001", "0.0000009", "0.0000011"): yield from both("a step from the edge", a, s, float(s * Q(repr(a)) + rng.choice((1, -1)) * Q(far)))
    for a in (1e-300, 5e-324, -2.5e-200): yield from both("tiny", a, a, 1e-170); yield from both("tiny beside one", a, 1, a); yield from both("tiny beside a half", .5, a, .25)
    for _ in range(60):          # close to one, with the partial correlation inside or far outside
        a = 1 - rng.uniform(1, 9) * 10.0 ** -rng.randint(3, 16); b = round(rng.uniform(-1, 1), rng.randint(1, 16)); h = float(1 - Q(repr(a)))
        yield from both("random near one", a, b, max(-1.0, min(1.0, b + rng.uniform(-1, 1) * h ** rng.choice((.5, 1)))))
