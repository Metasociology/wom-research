"""Batch 01, 24 rules of the social capital claims. Targets follow the definitions by another route than the tested code."""
from collections import Counter, defaultdict
from itertools import combinations, permutations, product
from math import exp
from common import *

IDS = set("1/C07 1/C09 1/C01 1/C02 1/C04 1/C05 1/C06 1/C10 1/C11 1/C12 1/C15 1/C16 1/C23 1/F06 1/F10 1/F11 1/F12 1/F15 1/F17 1/R03 1/R05 1/R07 1/R13 1/R22".split())
FILES = [f"claims/{t}/cases.json" for t in ("theory", "networks", "health")]
M = 10**6
P2 = Row(Name(), Name())
EVENTS = ("A>B", "B>A", "close", "time", "promise", "withdraw", "end")
WAVE = List(Row(Name(), Bit(), Bit()), 0, 5)
CONTRACT = {
    "1/C07": Row(List(Name()), Name(), List(Row(Name(), Name(), Flag(), Count())), Flag()),
    "1/C09": Row(Count(M), Count(M), Count(M)),
    "1/F06": Row(List(P2), Opt(List(P2))),
    "1/R05": Row(List(Row(Bit(), Bit(), Count(9), Bit()))),
    "1/F10": Row(List(Row(Name(), Bit(), Bit())), Bit()),
    "1/F11": Row(List(Row(Name(), Count(100))), Opt(Name())),
    "1/F12": Row(List(Row(Enum("formal", "low", "high"), Count(100)))),
    "1/F17": Row(List(Row(Bit(), Bit()))),
    "1/R13": Row(WAVE, WAVE),
    "1/R07": Row(List(Enum(*EVENTS))),
    "1/R22": Row(Name(), List(P2), List(P2)),
    "1/R03": Row(Name(), List(Name(), 0, 5)),
    "1/F15": Row(*[List(Name())] * 4),
    "1/C01": Row(Real(), Real(), Real(), Real(), Count()),
    "1/C02": Row(Name(), List(Row(Count(), List(Name()))), List(Name()), Count(), Count(), Flag()),
    "1/C04": Row(List(Row(Name(), Opt(Count(4, 1)))), List(Flag())),
    "1/C05": Row(List(List(Count(), 0, 5)), List(List(Count(), 0, 5)), Count(lo=1)),
    "1/C06": Row(List(List(Count())), Count(lo=1)),
    "1/C23": Row(List(Row(Bit(), Bit()), 1, 1000), Count(M), Count(M)),
    "1/C10": Row(List(Row(Count(M), Enum(*map("".join, product("SD", repeat=3))), Count(M, 1)), 1, 1000), Count(M), Row(Real(-10, 10), Real(-10, 10))),
    "1/C12": Row(Enum("shared", "influence"), Row(Count(M), Count(M)), Count(M), Count(M, 1)),
    "1/C16": Row(List(Row(*[Count(M)] * 6, Count(4, 1), Count(4, 1)), 1, 1000), Count(M, 45)),
    "1/C15": Row(List(Row(Enum("child", "club"), Count(2)), 1, 1000), Count(9), Bit()),
    "1/C11": Row(List(Row(Row(*[Opt(Count(4, 1))] * 5), Bit(), Bit()), 1, 1000)),
}

def moves(a):
    city, focal, rows, external = a
    inside(distinct(city) and focal in city)
    table = defaultdict(int)
    for o, d, head, n in rows:
        if head: table[o, d] += int(n)
    places = {p for od in table for p in od} if external else set(city)
    into = sum(table.get((p, focal), 0) for p in places if p != focal)
    out = sum(table.get((focal, p), 0) for p in places if p != focal)
    inside(max(into, out) < 2**53)
    return dict(inbound=into, outbound=out, net=into - out)

def nonmembers(a):
    total, members, healthy = map(int, a)
    inside(total > 0 and members <= total and healthy <= total)
    rest = total - members
    if rest == 0: return [None, None]
    possible = [k for k in range(rest + 1) if 0 <= healthy - k <= members]
    return [min(possible) / rest, max(possible) / rest]

def dyads(rows):
    inside(all(a != b for a, b in rows))
    return sorted({tuple(sorted(r)) for r in rows})

def closure(a):
    e = dyads(a[0]); c = None if a[1] is None else dyads(a[1])
    return dict(eligible=len(e), closed=None if c is None else sum(Counter(e + c)[x] == 2 for x in set(e)))

def support(a):
    # Truth table of the eight profiles instead of a sum.
    strong_profiles = {(1, 1, 0), (1, 1, 1), (0, 1, 1), (1, 0, 1)}
    t = Counter(((int(i), int(v), int(n > 2)) in strong_profiles, int(h)) for i, v, n, h in a[0])
    s, p, j = t[True, 0] + t[True, 1], t[True, 1] + t[False, 1], t[True, 1]
    return dict(strong=s, providers=p, joint=j, helpGivenStrong=share(j, s), strongGivenHelp=share(j, p))

def loan(a):
    rows, got = a
    inside(distinct([r[0] for r in rows]))
    kinds = Counter((int(w), int(m)) for _, w, m in rows)
    can = kinds[1, 1] > 0
    return dict(willing=kinds[1, 0] + kinds[1, 1], feasible=can, received=got == 1, unlisted=got == 1 and not can)

def resources(a):
    rows, used = a
    inside(distinct([r[0] for r in rows]) and (used is None or used in [r[0] for r in rows]))
    ranks = sorted(int(r[1]) for r in rows)
    return dict(reachable=ranks[-1] if ranks else None, mobilized=next((int(s) for n, s in rows if n == used), None))

def attainment(a):
    pick = lambda *g: [int(s) for r, s in a[0] if r in g]
    return dict(between=gap(pick("low", "high"), pick("formal")), within=gap(pick("high"), pick("low")))

def dimensions(a):
    t = Counter(tuple(map(int, r)) for r in a[0])
    return dict(n=sum(t.values()), local=t[1, 0] + t[1, 1], across=t[0, 1] + t[1, 1], joint=t[1, 1])

def change(a):
    inside(all(distinct([r[0] for r in w]) for w in a))
    everyone = {r[0] for w in a for r in w}
    at = [{r[0]: (int(r[1]), int(r[2])) for r in w} for w in a]
    kind = Counter()
    for p in everyone:
        x, y = at[0].get(p), at[1].get(p)
        kind["exits" if y is None else "entries" if x is None else "behavior" if x[0] != y[0] else "reportsOnly" if x[1] != y[1] else "same"] += 1
    return dict(reports=[sum(int(r[2]) for r in w) for w in a], **{k: kind[k] for k in ("exits", "entries", "behavior", "reportsOnly")})

def exchange(a):
    ev = a[0]
    inside("end" not in ev[:-1])
    inside(all(ev[:i].count("withdraw") <= ev[:i].count("promise") for i in range(len(ev) + 1)))
    return dict(phases=ev, reciprocal={"A>B", "B>A"} <= set(ev), intensive={"close", "time"} <= set(ev), endpoint="observed" if ev[-1:] == ["end"] else "censored")

def perception(a):
    ego, real, said = a
    inside(all(x != y for x, y in real + said))
    r, s = {tuple(x) for x in real}, {tuple(x) for x in said}
    people = {p for e in r | s for p in e}
    return dict(outgoing=sum((ego, p) in r for p in people), incoming=sum((p, ego) in r for p in people),
                added=sum(e not in r for e in s), omitted=sum(e not in s for e in r))

def composition(a):
    ego, alters = a; n = len(alters)
    c = Counter(alters)
    return dict(egoDifference=share(n - c[ego], n), pairDifference=share(sum(x * y for x, y in combinations(c.values(), 2)), n * (n - 1) // 2))

def opportunities(a):
    inside(all(distinct(x) for x in a) and all(set(x) <= set(a[0]) for x in a))
    tasks, before, after, intro = a
    word = Counter((t in before, t in after, t in intro) for t in tasks)
    return dict(openBefore=sum(v for k, v in word.items() if not k[0]), openAfter=sum(v for k, v in word.items() if not k[1]),
                closed=word[False, True, False] + word[False, True, True], introducedAndClosed=word[False, True, True])

def quadratic(a):
    # Exact value of the stored binary numbers. The turning point is -b/(2c).
    b, c, lo, hi = map(Q, a[:4])
    inside(0 <= lo < hi and c <= 0)
    if a[4] != 1: return None
    if c == 0: return "increasing" if b > 0 else "decreasing" if b < 0 else "flat"
    top = -b / (2 * c)
    return "interior peak" if lo < top < hi else "increasing" if top >= hi else "decreasing"

def billing(a):
    actor, history, current, peers, writers, director = a
    inside(distinct(current) and actor in current and peers < len(current) and all(distinct(c) for _, c in history))
    after = sum(1 for y, cast in history if 0 < y < 6 for i, j in combinations(range(len(cast)), 2) if cast[i] == actor)
    ok = actor in current[:10]
    return dict(incoming=after, eligible=ok, teamLogOdds=float(Q(163 * int(peers) + 359 * int(writers) + 1224 * director, 1000)) if ok else None)

def retention(a):
    rows, terms = a
    inside(distinct([r[0] for r in rows]))
    w = [r[1] for r in rows]; s = None if None in w else sum(map(int, w))
    gone = [i for i, t in enumerate(terms, 1) if not t]
    return dict(n=len(rows), score=s, relativeHazard=None if s is None else exp(-0.103 * s), time=min(gone + [len(terms)]), event=bool(gone))

def nominations(a):
    study, friends, k = a; n = len(study)
    inside(n == len(friends))
    def top(layer):
        inside(all(j < n and j != i and distinct(row) for i, row in enumerate(layer) for j in row))
        deg = [sum(j in row for row in layer) for j in range(n)]
        return [j for j in range(n) if deg[j] and 1 + len({d for d in deg if d > deg[j]}) <= k]
    x, y = top(study), top(friends)
    return dict(study=x, friendship=y, overlap=[j for j in x if j in y])

def destinations(a):
    m, cut = a; n = len(m)
    inside(all(len(r) == n for r in m) and all(m[i][i] == 0 for i in range(n)))
    link = {(i, j) for i in range(n) for j in range(n) if m[i][j] >= cut}
    tot = [sum(int(r[j]) for r in m) for j in range(n)]
    inside(all(t < 2**53 for t in tot))
    return [dict(students=tot[j], origins=sum(b == j for _, b in link), paths=sum((h, i) in link and (i, j) in link for h, i in permutations(range(n), 2) if h != j)) for j in range(n)]

def efficacy(a):
    rows, chances, acts = a
    inside(acts <= chances)
    return [mean([int(r[0]) for r in rows]), mean([int(r[1]) for r in rows]), share(int(acts), int(chances))]

def groups(a):
    people, cut, (x, y) = a
    w = Counter()
    for n, g, k in people: w[(g == "SSS" and "a" or g == "DDD" and "b" or "c") if n >= cut else "c"] += int(k)
    t = sum(w.values())
    return [[share(w[k], t) for k in "abc"], [float(Q(-151, 1000) * Q(x)), float(Q(-53, 1000) * Q(y))]]

def cessation(a):
    model, (n0, n1), flips, trials = a[0], map(int, a[1]), int(a[2]), int(a[3])
    inside(n0 + n1 > 0 and flips <= trials)
    keep, t = trials - flips, trials * (n0 + n1)
    table = [n0 * keep, n0 * flips, n1 * flips, n1 * keep]
    return [table, [share(table[1] + table[3], t)] * 2 if model == "shared" else [share(flips, trials), share(keep, trials)]]

def ageing(a):
    rows, cut = a
    inside(all(45 <= r[0] <= r[1] for r in rows))
    rows = [list(map(int, r)) for r in rows]
    old = [r for r in rows if r[0] >= cut]
    if not old: return [None] * 4
    d = lambda rs: mean([r[3] - r[2] for r in rs])
    return [gap([r[3] for r in rows if r[1] >= cut], [r[2] for r in old]), d(old), d([r for r in old if r[5] < r[4]]), d([r for r in old if r[7] > r[6]])]

def roles(a):
    rows, other, wave = a
    d = int(other) + (["child", 2] in [[k, int(f)] for k, f in rows]) + any(k == "club" and f > 0 for k, f in rows)
    f = lambda x: (7 + 2 * int(wave)) * x - x * x
    return [d, f(d + 1) - f(d) if d < 11 else None]

def community(a):
    kept = [([int(x) for x in v if x is not None], int(g), int(y)) for v, g, y in a[0] if sum(x is not None for x in v) >= 3]
    arm = [[y for _, g, y in kept if g == k] for k in (0, 1)]
    return [float(sum(Q(sum(v), len(v)) for v, _, _ in kept) / len(kept)) if kept else None, mean([y for *_, y in kept]),
            float(sum(Q(sum(x), len(x)) for x in arm) / 2) if all(arm) else None]

ORACLE = guard(CONTRACT, {"1/C07": moves, "1/C09": nonmembers, "1/F06": closure, "1/R05": support, "1/F10": loan, "1/F11": resources, "1/F12": attainment,
    "1/F17": dimensions, "1/R13": change, "1/R07": exchange, "1/R22": perception, "1/R03": composition, "1/F15": opportunities, "1/C01": quadratic,
    "1/C02": billing, "1/C04": retention, "1/C05": nominations, "1/C06": destinations, "1/C23": efficacy, "1/C10": groups, "1/C12": cessation,
    "1/C16": ageing, "1/C15": roles, "1/C11": community})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)

def cases():
    yield from standard(IDS, FILES, CONTRACT, 2)
    big = 2**53 - 1
    N = lambda k, name, *a: (k, name, "new", list(a))
    yield N("1/C07", "largest count", ["A", "B"], "A", [["B", "A", True, big]], False)
    yield N("1/C07", "sum leaves the exact range", ["A", "B"], "A", [["B", "A", True, big], ["B", "A", True, 1]], False)
    yield N("1/C07", "repeated record adds", ["A", "B"], "A", [["B", "A", True, 2], ["B", "A", True, 2]], False)
    yield N("1/C07", "outside pair ignored", ["A", "B"], "A", [["X", "Y", True, 2]], True)
    yield N("1/C07", "outflow beyond city", ["A", "B"], "A", [["A", "X", True, 7]], False)
    yield N("1/C07", "outflow beyond city included", ["A", "B"], "A", [["A", "X", True, 7]], True)
    yield N("1/C07", "same net, other gross", ["A", "B"], "A", [["B", "A", True, 1], ["A", "B", True, 3]], False)
    yield N("1/C07", "focal outside city", ["A", "B"], "X", [], True)
    yield N("1/C07", "digits as names", ["1", "01"], "1", [["01", "1", True, 4]], False)
    yield N("1/C07", "punctuation in names", ["a:b", "c\td"], "a:b", [["c\td", "a:b", True, 4]], False)
    yield N("1/C07", "case matters", ["A", "a"], "A", [["a", "A", True, 4]], False)
    yield N("1/C07", "composed and decomposed letters", ["é", "e\u0301"], "é", [["e\u0301", "é", True, 4]], False)
    yield N("1/C07", "trailing space", ["A", "A "], "A", [["A ", "A", True, 4]], False)
    flows = [["B", "A", True, 1], ["A", "B", True, 20], ["C", "B", True, 300], ["B", "C", True, 4000], ["X", "B", True, 50000], ["B", "X", True, 600000], ["A", "C", True, 7000000]]
    for cities in (["A", "B", "C"], ["C", "B", "A"], ["B", "C", "A"], ["A", "C", "B"]):      # the place in question anywhere in the list
        for focal in "ABC":
            for beyond in (False, True): yield N("1/C07", f"{focal} among {'-'.join(cities)}", cities, focal, flows, beyond)
    yield "1/C07", "escaped name", "new", '[["\\u0041","B"],"A",[["B","A",true,9]],false]'
    yield "1/C07", "exponent count", "new", '[["A","B"],"A",[["B","A",true,9e0]],false]'
    for n in ("9e+0", "0.9E+1", "0.9e1", "90e-1", "90E-01", "9000e-3", "-0", "-0.0", "0e5", "0.5e+1", "5e-1", "1E+3", "9.0000000000000001"):      # the same number in other digits
        yield "1/C07", f"count written {n}", "new", f'[["A","B"],"A",[["B","A",true,{n}]],false]'
    for a, b in (("\\ud83d\\ude00", "😀"), ("\\uD83D\\uDE00", "😀"), ("a\\/b", "a/b"), ("\\u00e9", "é"), ("\\ud55c", "한"), ("\\t", "\\u0009"), ("\\b\\f\\n\\r", "\\u0008\\u000C\\u000a\\u000D"), ("\\\\n", "\\n"), ("\\\"", "\\u0022")):      # one name in two spellings, or two names
        yield "1/C07", "a name spelled two ways", "new", f'[["{a}","B"],"{b}",[["B","{a}",true,9],["{b}","B",true,4]],false]'
    yield "1/C07", "a name that starts with U+0000", "new", '[["\\u0000x","B"],"x",[["B","\\u0000x",true,9]],true]', dict(s="reject"), "R text cannot hold U+0000"
    yield "1/C07", "spaces between tokens", "new", ' [ [ "A" ,\t"B" ] , "A" , [ [ "B" , "A" , true , 9 ] ] ,  false ] '
    yield N("1/C09", "empty population", 0, 0, 0)
    yield N("1/C09", "largest", M, 1, M)
    yield N("1/C09", "thirds", 3, 0, 1)
    yield N("1/F06", "nobody", [], [])
    yield N("1/F06", "reversed repeats", [["P", "Q"], ["Q", "P"], ["P", "Q"]], [["Q", "P"], ["Q", "P"]])
    yield N("1/F06", "names that join alike", [["a", "b:c"], ["a:b", "c"]], [["a", "b:c"]])
    yield N("1/F06", "contact outside the friendships", [["P", "Q"]], [["P", "R"], ["R", "Q"]])
    yield N("1/F06", "order of capital letters", [["a", "B"], ["B", "a"]], [["B", "a"]])
    yield N("1/R05", "nobody", [])
    yield N("1/F10", "nobody listed, received", [], 1)
    yield N("1/F10", "nobody listed", [], 0)
    yield N("1/F10", "two halves of a lender", [["A", 1, 0], ["B", 0, 1]], 1)
    yield N("1/F10", "both kinds", [["A", 1, 1], ["B", 1, 0]], 1)
    yield N("1/F11", "nobody", [], None)
    yield N("1/F11", "nobody, one used", [], "A")
    yield N("1/F11", "rank zero", [["A", 0]], "A")
    yield N("1/F11", "ends of the scale", [["A", 0], ["B", 100]], "A")
    yield N("1/F12", "nobody", [])
    yield N("1/F12", "thirds", [["formal", 0], ["low", 1], ["low", 0], ["high", 0]])
    yield N("1/F12", "only formal", [["formal", 3]])
    yield N("1/F17", "nobody", [])
    yield N("1/R13", "nobody in either wave", [], [])
    yield N("1/R13", "both change", [["A", 1, 1]], [["A", 0, 1]])
    yield N("1/R13", "five kept, order changed", [[c, 1, 1] for c in "ABCDE"], [[c, 1, i % 2] for i, c in enumerate("EDCBA")])
    yield N("1/R13", "six friends", [[c, 1, 1] for c in "ABCDEF"], [])
    yield N("1/R07", "nothing yet", [])
    yield N("1/R07", "ended at once", ["end"])
    yield N("1/R07", "withdrawn before the promise", ["withdraw", "promise"])
    yield N("1/R07", "withdrawn twice", ["promise", "withdraw", "withdraw"])
    yield N("1/R07", "promise kept twice", ["promise", "promise", "withdraw", "close"])
    yield N("1/R07", "ended twice", ["end", "end"])
    yield N("1/R22", "repeats", "A", [["A", "B"], ["A", "B"]], [["A", "B"]])
    yield N("1/R22", "ego absent", "Z", [["A", "B"]], [["B", "A"]])
    yield N("1/R22", "ego as prefix and suffix", "A", [["AB", "BA"], ["A", "AB"]], [])
    yield N("1/R22", "ego with pattern signs", ".*", [["A", "B"], [".*", "B"]], [])
    yield N("1/R03", "nobody", "X", [])
    yield N("1/R03", "all different", "X", ["A", "B", "C", "D", "E"])
    yield N("1/F15", "no tasks", [], [], [], [])
    yield N("1/F15", "reopened", ["A", "B"], ["A", "B"], [], ["A"])
    yield N("1/F15", "repeated task", ["A", "A"], [], [], [])
    yield N("1/C01", "flat", 0, 0, 0, 1, 1)
    yield N("1/C01", "peak at the lower end", 1, -1, 0.5, 1, 1)
    yield N("1/C01", "straight decline", -1, 0, 0, 1, 1)
    yield N("1/C01", "other lag but bad interval", 1, -1, 1, 0, 2)
    yield N("1/C01", "U shape", -1, 1, 0, 1, 1)
    yield N("1/C01", "lag zero", 1, -1, 0, 1, 0)
    for a, z in (([0.3, -0.1, 0, 1.5, 1], "increasing"), ([0.7, -0.1, 0, 3.5, 1], "increasing"), ([0.6, -0.1, 3, 4, 1], "decreasing")):
        yield "1/C01", "peak on the end in decimals", "new", a, dict(s="ok", v=z), "Target from exact decimals. Binary numbers may move the peak across the end."
    yield N("1/C02", "sixth and first year", "A", [[0, ["A", "B"]], [1, ["A", "B"]], [5, ["B", "A", "C"]], [6, ["A", "B"]]], ["A", "B"], 1, 0, False)
    yield N("1/C02", "last of the cast", "A", [[1, ["B", "A"]]], ["B", "A"], 0, 3, False)
    yield N("1/C02", "tenth in the cast", "A", [], list("BCDEFGHIJA"), 9, 0, False)
    yield N("1/C02", "repeated name in an old film", "A", [[9, ["B", "B"]]], ["A"], 0, 0, False)
    yield N("1/C04", "nobody and no terms", [], [])
    yield N("1/C04", "gone at once", [["A", 4]], [False])
    yield N("1/C04", "repeated name with missing rating", [["A", None], ["A", None]], [True])
    yield N("1/C05", "nobody", [], [], 1)
    yield N("1/C05", "sizes differ", [[]], [[], []], 1)
    yield N("1/C05", "six names", [[1, 2, 3, 4, 5, 6]] + [[]] * 6, [[]] * 7, 1)
    yield N("1/C05", "five names", [[1, 2, 3, 4, 5]] + [[0]] + [[]] * 4, [[]] * 6, 1)
    yield N("1/C05", "one past the last student", [[2], [0]], [[1], [0]], 1)
    yield N("1/C05", "one past the last student among friends", [[1], [0]], [[1], [2]], 1)
    yield N("1/C05", "many ranks", [[1, 2], [2], [0]], [[1], [0], [0]], big)
    yield N("1/C05", "ten or more people", [[10], [10], [9], [9], [2]] + [[]] * 6, [[2]] + [[]] * 10, 2)
    yield N("1/C06", "nobody", [], 1)
    yield N("1/C06", "return trip left out", [[0, 5], [5, 0]], 5)
    yield N("1/C06", "chain and return", [[0, 5, 0], [5, 0, 5], [0, 5, 0]], 5)
    yield N("1/C06", "total leaves the exact range", [[0, 0, 0], [big, 0, 0], [1, 0, 0]], 1)
    yield N("1/C06", "largest total", [[0, 0, 0], [big - 1, 0, 0], [1, 0, 0]], 1)
    yield N("1/C06", "row too short", [[0, 1], [0]], 1)
    for k, row, rest in (("1/C23", [1, 0], [3, 1]), ("1/C10", [2, "SSS", 1], [2, [1, 0]]), ("1/C16", [75, 77, 4, 5, 4, 4, 1, 2], [75]), ("1/C15", ["club", 1], [2, 0]), ("1/C11", [[4, 3, 1, 4, 4], 0, 1], [])):
        yield N(k, "1000 rows", [row] * 1000, *rest); yield N(k, "1001 rows", [row] * 1001, *rest)
    yield N("1/C23", "thirds", [[1, 0], [0, 0], [0, 1]], 3, 1)
    yield N("1/C10", "threshold zero", [[0, "SSS", 1], [0, "DDD", 2]], 0, [0, 0])
    yield N("1/C10", "largest weights", [[1, "SSS", M], [1, "SDS", M], [1, "DDD", M]], 1, [0.1, -0.1])
    yield N("1/C12", "largest", "shared", [M, M], M, M)
    yield N("1/C12", "nobody", "influence", [0, 0], 0, 1)
    yield N("1/C12", "one empty side", "influence", [0, 5], 1, 3)
    yield N("1/C16", "youngest age, most lonely at both waves", [[45, 45, 1, 2, 1, 1, 4, 4]], 45)
    yield N("1/C16", "turns old during the study", [[60, 80, 9, 1, 1, 1, 1, 1]], 75)
    yield N("1/C16", "thirds", [[75, 75, 1, 2, 3, 2, 1, 2], [75, 76, 1, 1, 3, 2, 1, 2], [80, 90, 1, 1, 3, 2, 1, 4]], 75)
    yield N("1/C15", "child seen monthly only", [["child", 1]], 0, 0)
    yield N("1/C15", "ceiling reached", [["child", 2], ["club", 2]], 9, 0)
    yield N("1/C11", "nobody answered enough", [[[4, 4, None, None, None], 0, 1]])
    yield N("1/C11", "thirds", [[[1, 1, 2, None, None], 0, 1], [[4, 4, 3, None, None], 0, 0], [[4, 2, 1, 1, 1], 0, 0], [[1, 1, 1, 1, 2], 1, 0]])
