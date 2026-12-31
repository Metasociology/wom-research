"""Batch 04, friendship and help among students. Targets are counted over all ordered pairs, one relation at a time."""
from itertools import permutations
import random
from common import *

IDS = {"1/C04.directions", "1/C04.foretell", "1/C05.alone", "1/C05.waves"}
FILES = ["arguments/fields.json"]
MEASURES = ("received closeness", "given closeness", "received consultation", "given consultation", "own closeness",
            "own consultation", "conversations", "meetings")
CONTRACT = {
    "1/C04.directions": Row(List(NAME), List(NAME), List(Row(NAME, NAME, Count(4, 1)))),
    "1/C04.foretell": Row(Enum(*MEASURES)),
    "1/C05.alone": Row(List(Row(NAME, Opt(BIT))), List(Row(NAME, NAME))),
    "1/C05.waves": Row(List(NAME, 1), List(Row(WHOLE, NAME)), List(Row(WHOLE, NAME, NAME, NAME))),
}


def named(people, ties):
    """All ordered pairs, true when the first names the second. At most five names from one person."""
    inside(distinct(people)); e = edges(people, ties, True)
    grid = {(a, b): (a, b) in e for a in people for b in people}
    inside(all(sum(grid[a, b] for b in people) <= 5 for a in people))
    return grid


def directions(a):
    people, away, rows = a
    g = named(people, rows); inside(distinct(away) and set(away) <= set(people) and not any(r[0] in away for r in rows))
    s = {(x, y): 0 for x in people for y in people}; s.update({(x, y): int(n) for x, y, n in rows})
    return [[p, sum(s[q, p] for q in people), None if p in away else sum(s[p, q] for q in people),
             not [q for q in people if q != p and q in away]] for p in people]


# Printed in Tables 2 to 4, in thousandths, in the order of MEASURES.
PRINTED = [(2, 25), (2, 75), (2, 52), (2, 141), (3, 400), (3, 777), (4, 526), (4, 966)]


def foretell(a):
    t, p = PRINTED[MEASURES.index(a[0])]
    return dict(table=t, p=float(Q(p, 1000)), significant=p < 50, model=[-.103, .046, .902] if p < 50 else None)


def waves(a):
    people, asked, rows = a
    inside(distinct(people) and distinct([tuple(r) for r in asked]) and all(r[:2] in asked for r in rows))
    out = []
    for kind in sorted({k for _, k in asked}):
        for w in sorted(w for w, k in asked if k == kind):
            g = named(people, [r[2:] for r in rows if r[1] == kind and r[0] == w]); n = sum(g.values())
            got = {p: sum(g[q, p] for q in people) for p in people}
            out.append([kind, int(w), n, share(n, len(people)), share(sum(g[p] and g[p[::-1]] for p in g), n),
                        sorted(p for p in people if got[p] and all(got[p] >= got[q] for q in people))])
    return out


def alone(a):
    people = [p for p, _ in a[0]]; g = named(people, a[1])
    left = [(p, w) for p, w in a[0] if not any(g[p, q] or g[q, p] for q in people)]
    pick = lambda want: [p for p, w in left if w is not None and w == want]
    return dict(noProblem=pick(0), withProblem=pick(1), unknown=[p for p, w in left if w is None])


ORACLE = guard(CONTRACT, {"1/C04.directions": directions, "1/C04.foretell": foretell, "1/C05.waves": waves, "1/C05.alone": alone})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 2)
    yield from full("1/C04.directions", [["A", "B", "C"], ["C"], [["A", "B", 4], ["B", "C", 1]]], CONTRACT, "one absent")
    K = lambda k, name, *a: ("1/" + k, name, "new", list(a))
    D = lambda name, *a: K("C04.directions", name, *a)
    six = list("abcdefg"); fan = lambda n, *more: [["a", b, *more] for b in six[1:n + 1]]
    yield D("nobody", [], [], [])
    yield D("one student", ["A"], [], [])
    yield D("one student, absent", ["A"], ["A"], [])
    yield D("five named", six, [], fan(5, 4))
    yield D("six named", six, [], fan(6, 4))
    yield D("named by six", six, [], [[b, "a", 4] for b in six[1:]])
    yield D("both ways with unequal closeness", ["A", "B"], [], [["A", "B", 1], ["B", "A", 4]])
    yield D("two absent", ["A", "B", "C"], ["A", "B"], [["C", "A", 2], ["C", "B", 3]])
    yield D("absent twice", ["A", "B"], ["A", "A"], [])
    yield D("a stranger absent", ["A", "B"], ["Z"], [])
    yield D("everybody absent", ["A", "B"], ["B", "A"], [])
    yield D("one answer twice", ["A", "B"], [], [["A", "B", 1], ["A", "B", 1]])
    yield D("one answer twice, other closeness", ["A", "B"], [], [["A", "B", 1], ["A", "B", 2]])
    yield D("oneself", ["A", "B"], [], [["A", "A", 1]])
    yield D("a stranger named", ["A", "B"], [], [["A", "Z", 1]])
    yield D("student twice", ["A", "A"], [], [])
    yield D("closeness in two notations", ["A", "B"], [], [["A", "B", 4.0], ["B", "A", 1]])
    yield D("order is kept", [*WIDE[::-1], "B", "A"], [WIDE[0]], [["A", WIDE[0], 2]])
    yield D("names of numbers", ["1", "01", "1.0"], [], [["1", "01", 2], ["1.0", "1", 3]])
    yield D("accents apart", ["\u00e9", "e\u0301"], [], [["\u00e9", "e\u0301", 2]])
    for m in MEASURES: yield K("C04.foretell", "spaces", m + " ")
    yield K("C04.foretell", "capitals", "Meetings")
    yield K("C04.foretell", "property of every object", "constructor")
    yield K("C04.foretell", "a number", 1)
    A = lambda name, *a: K("C05.alone", name, *a)
    yield A("nobody", [], [])
    yield A("all three answers, no ties", [["c", None], ["b", 1], ["a", 0], ["d", 1.0], ["e", 0.0]], [])
    yield A("tie both ways", [["a", 1], ["b", 1], ["c", 0]], [["a", "b"], ["b", "a"]])
    yield A("tie twice", [["a", 1], ["b", 1]], [["a", "b"], ["a", "b"]])
    yield A("five names", [[p, 1] for p in six], fan(5))
    yield A("helper of six", [[p, 1] for p in six], [[b, "a"] for b in six[1:]])
    yield A("oneself", [["a", 1]], [["a", "a"]])
    yield A("a stranger", [["a", 1]], [["a", "z"]])
    yield A("student twice", [["a", 1], ["a", 0]], [])
    yield A("true for one", [["a", True]], [])
    yield A("false for nought", [["a", False]], [])
    yield A("order is kept", [[WIDE[1], 1], [WIDE[0], 1], ["b", 1], ["a", 1]], [])
    W = lambda name, *a: K("C05.waves", name, *a)
    yield W("nothing asked", ["a"], [], [])
    yield W("nothing asked, one answer", ["a", "b"], [], [[1, "s", "a", "b"]])
    yield W("no students", [], [[1, "s"]], [])
    yield W("one student", ["a"], [[1, "s"]], [])
    yield W("order of kinds and waves", ["a", "b"], [[10, WIDE[1]], [2, WIDE[1]], [10, WIDE[0]], [9, "s"], [0, "S"], [1, "s"]], [[10, WIDE[0], "a", "b"]])
    yield W("order of the centre", [WIDE[1], "b", WIDE[0], "a"], [[1, "s"]],
            [[1, "s", "a", "b"], [1, "s", "b", "a"], [1, "s", WIDE[0], WIDE[1]], [1, "s", WIDE[1], WIDE[0]]])
    yield W("five helpers", six, [[1, "s"]], [[1, "s", *t] for t in fan(5)])
    yield W("six helpers", six, [[1, "s"]], [[1, "s", *t] for t in fan(6)])
    yield W("six helpers over two problems", six, [[1, "s"], [1, "t"]], [[1, "s", *t] for t in fan(3)] + [[1, "t", *t] for t in fan(6)[3:]])
    yield W("one answer twice", ["a", "b"], [[1, "s"]], [[1, "s", "a", "b"]] * 2)
    yield W("one question twice", ["a", "b"], [[1, "s"], [1, "s"]], [])
    yield W("one question twice in two notations", ["a", "b"], [[1, "s"], [1.0, "s"]], [])
    yield W("wave in two notations", ["a", "b"], [[1, "s"]], [[1.0, "s", "a", "b"]])
    yield W("truth for a wave", ["a", "b"], [[1, "s"]], [[True, "s", "a", "b"]])
    yield W("falsehood for wave nought", ["a", "b"], [[0, "s"]], [[False, "s", "a", "b"]])
    yield W("text for a wave", ["a", "b"], [[1, "s"]], [["1", "s", "a", "b"]])
    yield W("a third returned", list("abc"), [[1, "s"]], [[1, "s", "a", "b"], [1, "s", "b", "a"], [1, "s", "c", "a"]])
    yield W("wave and kind run together", ["a", "b"], [[1, "1s"], [11, "s"]], [[1, "1s", "a", "b"], [11, "s", "b", "a"]])
    rng = random.Random(4)
    for i in range(24):
        n = rng.randint(2, 8); people = rng.sample(list("abcdefgh") + WIDE, n); pairs = list(permutations(people, 2))
        few = lambda: [p for p in rng.sample(pairs, rng.randint(0, len(pairs))) if rng.random() < .6]
        gone = rng.sample(people, rng.choice([0, 0, 1, 2]))
        yield D(f"random {i}", people, gone, [[a, b, rng.randint(1, 4)] for a, b in few() if a not in gone])
        yield A(f"random {i}", [[p, rng.choice([0, 1, None])] for p in people], [list(p) for p in few()[:rng.randint(0, 4)]])
        asked = [[w, k] for w in rng.sample(range(12), 2) for k in ("love", "study")]; rng.shuffle(asked)
        yield W(f"random {i}", people, asked, [[*q, *p] for q in asked for p in few()])
