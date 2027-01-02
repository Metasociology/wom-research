"""Batch 17, what brokers do. Shortest paths are found by listing every simple path, sides by looking at every pair of groups."""
import random
from collections import Counter
from itertools import combinations, permutations, product
from common import *

IDS = {"1/F15.act", "1/F15.depend", "1/F15.sides", "1/F15.trust"}
FILES = ["arguments/fields.json"]
N9 = Real(-1e9, 1e9); PAIR = Row(NAME, NAME); TRIP = Row(NAME, NAME, NAME); PAIRS = List(PAIR)
CONTRACT = {"1/F15.act": Row(List(NAME), PAIRS, PAIRS, PAIRS, NAME, List(TRIP), PAIRS), "1/F15.depend": Row(List(NAME), PAIRS, NAME),
            "1/F15.sides": Row(List(Row(NAME, NAME)), PAIRS, List(TRIP)), "1/F15.trust": Row(List(Row(NAME, BIT, BIT, N9)))}


def act(a):
    who, old, new, unseen, m, flows, met = a; inside(distinct(who)); old, new, unseen, met = (edges(who, t) for t in (old, new, unseen, met)); inside(m in who)
    inside(not any(m in p for p in unseen | met)); inside(not old & (unseen | met)); knows = lambda e, p: (m, p) in e
    inside(all(knows(old, p) for e in met for p in e)); inside(all(v == m and a != b and knows(old, a) and knows(old, b) for a, b, v in flows))
    passed = {p for a, b, _ in flows for p in ((a, b), (b, a))}
    KIND = {(1, 1): "catalyst", (1, 0): "closed without record", (0, 1): "introduced, no tie yet"}
    pairs = [[a, b, "undetermined" if (a, b) in unseen else KIND.get(((a, b) in new, (a, b) in met)) or ("middleman" if (a, b) in passed else "position only")]
             for a in sorted(who) for b in sorted(who) if a < b and knows(old, a) and knows(old, b) and (a, b) not in old]
    return dict(pairs=pairs, before=len([1 for a, b, _ in pairs if (a, b) not in unseen]), after=sum(knows(new, a) and knows(new, b) and (a, b) not in new for a, b in combinations(who, 2)))


def depend(a):
    who, ties, m = a; inside(distinct(who)); e = edges(who, ties); inside(m in who); near = {p: [q for q in who if (p, q) in e] for p in who}
    def paths(p, end, seen):
        if p == end: yield seen
        else:
            for q in near[p]:
                if q not in seen: yield from paths(q, end, seen + [q])
    through, lost = Q(0), 0
    for p, q in combinations([x for x in who if x != m], 2):
        every = list(paths(p, q, [p]))
        if every:
            best = min(map(len, every)); short = [x for x in every if len(x) == best]
            through += Q(sum(m in x for x in short), len(short)); lost += all(m in x for x in every)
    return dict(through=float(through), lost=lost)


def sides(a):
    who, ties, flows = a; g = dict(map(tuple, keyed(who))); e = edges(list(g), ties)
    inside(all(p in g and q in g and p != q and (m, p) in e and (m, q) in e for p, q, m in flows)); via = {f[2] for f in flows}; out = []
    for x, y in combinations(sorted(set(g.values())), 2):
        n = [sum({g[p], g[q]} == {x, y} for p, q, _ in flows), sum({g[p], g[q]} == {x, y} for p, q in ties if p not in via and q not in via)]
        if any(n): out.append([x, y, *n])
    return out


def trust(a):
    r = keyed(a[0]); cell = lambda g, c: avg([t for _, v, k, t in r if (v, k) == (g, c)])
    cost = [less(cell(1, c), cell(0, c)) for c in (1, 0)]; return dict(cohesive=num(cost[0]), loose=num(cost[1]), difference=num(less(*cost)))


ORACLE = guard(CONTRACT, {"1/F15." + f.__name__: f for f in (act, depend, sides, trust)})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    yield from full("1/F15.act", [["A", "E", "B", "C", "D"], [["E", "A"], ["E", "B"], ["C", "E"], ["D", "E"], ["A", "D"]], [["A", "E"], ["A", "B"]], [["B", "C"], ["D", "B"]], "E", [["A", "C", "E"], ["C", "A", "E"]], [["A", "B"], ["C", "D"]]], CONTRACT, "every record filled")
    K = lambda k, name, *a: ("1/F15." + k, name, "new", json.loads(json.dumps(a))); abc = [["A", "B"], ["B", "C"]]
    # One pair of contacts and every combination of what is known about it.
    for old, new, unseen, met, passed in product((0, 1), repeat=5):
        t = [["C", "A"]]; yield K("act", f"every record of one pair, {old}{new}{unseen}{met}{passed}", list("ABC"), abc + t * old, abc + t * new, t * unseen, "B", [["A", "C", "B"]] * passed, t * met)
    star = lambda m, xs: [[m, x] for x in xs]
    A = lambda name, who, *r: K("act", name, list(who), *r)
    odd = ["\b\f\n\r\t", "\u0001", "\u007f", "\u2028", "\"\\/", "</a>", "😀", "\u00a0"]      # names that have to be escaped on the way out
    yield K("act", "names of control characters and quotes", ["E", *odd], star("E", odd), [], [], "E", [], [])
    last = ["\uffffb", "\uffff", "😀", "\uffffa", "\ue000", "\uffff😀", "\U0010ffff"]      # the end of the 16-bit code points
    yield K("act", "names around the last 16-bit code point", ["E", *last], star("E", last), [], [], "E", [], [])
    yield K("act", "the same, in ASCII only", ["E", *odd], star("E", odd), [], [], "E", [], [])[:3] + (json.dumps([["E", *odd], star("E", odd), [], [], "E", [[odd[0], odd[6], "E"]], []]),)
    yield A("nobody", "", [], [], [], "B", [], [])
    yield A("the broker alone", "B", [], [], [], "B", [], [])
    yield A("contacts gained later count after", "ABCD", star("B", "A"), star("B", "ACD"), [], "B", [], [])
    yield A("the broker lost everybody", "ABC", abc, [], [], "B", [], [])
    yield A("an unseen pair with the broker", "ABC", abc, abc, [["A", "B"]], "B", [], [])
    yield A("the broker introduces himself", "ABC", [["B", "C"]], abc, [], "B", [], [["A", "B"]])
    yield A("an introduction of a stranger", "ABCD", abc, abc, [], "B", [], [["A", "D"]])
    yield A("an unseen pair of strangers", "ABCD", abc, abc, [["A", "D"]], "B", [], [])
    yield A("a flow through somebody else", "ABC", abc, abc, [], "B", [["A", "C", "A"]], [])
    yield A("a flow to oneself", "ABC", abc, abc, [], "B", [["A", "A", "B"]], [])
    yield A("a flow from the broker", "ABC", abc, abc, [], "B", [["B", "C", "B"]], [])
    yield A("a flow to a stranger", "ABCD", abc, abc, [], "B", [["A", "D", "B"]], [])
    yield A("two flows, both ways", "ABC", abc, abc, [], "B", [["A", "C", "B"], ["C", "A", "B"], ["A", "C", "B"]], [])
    yield A("a flow between two who are tied", "ABC", abc + [["A", "C"]], abc, [], "B", [["A", "C", "B"]], [])
    yield A("an introduction twice", "ABC", abc, abc, [], "B", [], [["A", "C"], ["C", "A"]])
    yield A("a flow of lists", "ABC", abc, abc, [], "B", [[["A"], "C", "B"]], [])
    yield A("order of the pairs by code point", ["B", "\U0001f600", "\uff61", "b", "a", "10", "9"], star("B", ["\U0001f600", "\uff61", "b", "a", "10", "9"]), [], [], "B", [], [])
    yield A("names with a line break", ["m", "a", "a\n", "a\nb", "z"], star("m", ["a", "a\n", "a\nb", "z"]), [], [], "m", [], [])
    D = lambda name, who, ties, m: K("depend", name, list(who), ties, m)
    ring = lambda s: [[s[i], s[i - 1]] for i in range(len(s))]
    yield D("the broker alone", "B", [], "B")
    yield D("nobody", "", [], "B")
    yield D("nobody tied", "ABC", [], "B")
    yield D("a star", "MABCDE", star("M", "ABCDE"), "M")
    yield D("at the edge of a star", "MABCDE", star("M", "ABCDE"), "A")
    yield D("a ring of six", "ABCDEF", ring("ABCDEF"), "A")
    yield D("a ring of seven", "ABCDEFG", ring("ABCDEFG"), "A")
    yield D("two parts", "ABCDEF", [["A", "B"], ["B", "C"], ["D", "E"], ["E", "F"]], "B")
    yield D("three ways of one length", "SXYZT", [["S", x] for x in "XYZ"] + [[x, "T"] for x in "XYZ"], "X")
    cube = [["%d%d%d" % p, "%d%d%d" % q] for p, q in combinations(product((0, 1), repeat=3), 2) if sum(x != y for x, y in zip(p, q)) == 1]
    yield D("a cube", ["%d%d%d" % p for p in product((0, 1), repeat=3)], cube, "000")
    grid = [f"{i}{j}" for i in range(3) for j in range(3)]; near = [[p, q] for p, q in combinations(grid, 2) if abs(int(p[0]) - int(q[0])) + abs(int(p[1]) - int(q[1])) == 1]
    yield D("a grid, in the middle", grid, near, "11"); yield D("a grid, at the side", grid, near, "01"); yield D("a grid, in the corner", grid, near, "00")
    yield D("a list for the broker", "ABC", abc, ["B"])
    S = lambda name, who, ties, flows: K("sides", name, who, ties, flows)
    four = [["a", "X"], ["m", "X"], ["c", "Y"], ["d", "Y"]]
    yield S("nobody", [], [], [])
    yield S("the same exchange twice", four, [["a", "m"], ["m", "c"]], [["a", "c", "m"], ["c", "a", "m"]])
    yield S("the broker takes part", four, [["a", "m"], ["m", "c"]], [["m", "c", "m"]])
    yield S("the broker in a third group", [["a", "X"], ["m", "Z"], ["c", "Y"], ["e", "Z"]], [["a", "m"], ["m", "c"], ["e", "c"], ["e", "a"]], [["a", "c", "m"]])
    yield S("two brokers", four + [["n", "Y"]], [["a", "m"], ["m", "c"], ["a", "n"], ["n", "d"], ["a", "c"], ["m", "n"]], [["a", "c", "m"], ["d", "a", "n"]])
    yield S("a flow in lists", four, [["a", "m"], ["m", "c"]], [["a", "c", ["m"]]])
    yield S("groups from both ends of the code points", [["a", WIDE[1]], ["b", WIDE[0]], ["c", "Z"], ["d", "a"]], [["a", "b"], ["b", "c"], ["c", "d"], ["a", "d"]], [])
    yield S("groups that a separator would join", [["a", "x"], ["b", "y z"], ["c", "x y"], ["d", "z"]], [["a", "b"], ["c", "d"]], [])
    yield S("groups named by properties", [["a", "constructor"], ["b", "__proto__"]], [["a", "b"]], [])
    T = lambda name, *r: K("trust", name, [[f"b{i}", *x] for i, x in enumerate(r)])
    yield T("nobody")
    yield T("one cell missing", (1, 1, 1), (0, 1, 2), (1, 0, 3))
    yield T("tenths alike", *[(g, c, .1) for g in (0, 1) for c in (0, 1) for _ in range(3 + 2 * g + c)])
    yield T("large and close together", (1, 1, 1e9), (0, 1, 1e9 - .1), (1, 0, 1e9 - 1), (0, 0, 1e9 - .7), (0, 0, 1e9 - .2))
    yield T("unequal cells", (1, 1, 1.5), (1, 1, 2), (0, 1, 4), (1, 0, -3), (0, 0, 2), (0, 0, 2.5), (0, 0, 7))
    rng = random.Random(17)
    for i in range(40):
        n = rng.randint(2, 7); who = [*"abcdefg"[:n - 1], rng.choice(["z", *WIDE])]; rng.shuffle(who); m, *rest = who; q = rng.choice([.3, .6])
        turn = lambda ps, r: [rng.sample(p, 2) for p in ps if rng.random() < r]
        old = turn([(m, x) for x in rest], .8) + turn(combinations(rest, 2), .3); e = {frozenset(p) for p in old}
        c = [x for x in rest if frozenset((m, x)) in e]; open_ = [p for p in combinations(c, 2) if frozenset(p) not in e]; free = [p for p in combinations(rest, 2) if frozenset(p) not in e]
        flows = [[*rng.sample(c, 2), m] for _ in range(rng.randint(0, 3))] if len(c) > 1 else []
        yield A(f"random {i}", who, old, turn(combinations(who, 2), .5), turn(free, .2), m, flows, turn(open_, .4))
        yield D(f"random {i}", who, turn(combinations(who, 2), q), m)
        ties = turn(combinations(who, 2), q); e = {frozenset(p) for p in ties}; ok = [(a, b, v) for a, b in permutations(who, 2) for v in who if frozenset((a, v)) in e and frozenset((b, v)) in e]
        yield S(f"random {i}", [[p, rng.choice(["X", "Y", "Z", WIDE[0]])] for p in who], ties, [list(x) for x in rng.sample(ok, min(len(ok), rng.randint(0, 3)))])
        yield T(f"random {i}", *((rng.randint(0, 1), rng.randint(0, 1), rng.choice([rng.randint(-5, 5), round(rng.gauss(3, 2), 2)])) for _ in range(rng.randint(1, 12))))
