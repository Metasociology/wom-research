"""Batch 20, help from kin, disposable ties and similarity among contacts. Pairs are listed one by one and counted."""
import random
from itertools import combinations, permutations, product
from common import *

IDS = {"1/R07.disposable", "1/R07.kin", "1/R08.baselines", "1/R08.consolidation", "1/R08.turnover", "1/R22.formation", "1/R22.synthesis"}
FILES = ["arguments/ties.json"]
N9, MAYBE, TIES = Real(-1e9, 1e9), Opt(BIT), List(Row(NAME, NAME)); KIN = ("none", "not asked", "refused", "helped")
CONTRACT = {"1/R07.disposable": Row(*[MAYBE] * 5, N9, Opt(N9), N9), "1/R07.kin": Row(List(Row(NAME, Opt(Enum(*KIN))))), "1/R08.baselines": Row(List(Row(NAME, NAME, NAME)), TIES),
            "1/R08.consolidation": Row(List(Row(BIT, BIT, BIT))), "1/R08.turnover": Row(List(Row(BIT, BIT))), "1/R22.formation": Row(List(Row(NAME, BIT)), TIES, TIES),
            "1/R22.synthesis": Row(List(Row(*[NAME] * 4, Enum("+", "-", "ns"))), NAME, NAME)}


def kin(a):
    s = [x for _, x in keyed(a[0])]; n = {k: s.count(k) for k in (*KIN, None)}
    return dict(none=n["none"], notAsked=n["not asked"], refused=n["refused"], helped=n["helped"], unknown=n[None], helpedIfAsked=share(n["helped"], n["helped"] + n["refused"]))


def disposable(a):
    new, near, here, give, trust, start, end, seen = a; inside(start <= seen and (end is None or start <= end <= seen))
    # What is known settles an answer when both values of every unknown entry give it.
    def settled(f, *x): z = {f(*y) for y in product(*([0, 1] if v is None else [int(v)] for v in x))}; return z.pop() if len(z) == 1 else None
    return dict(candidate=settled(lambda *x: all(x), new, near, here, give), days=num(Q(seen if end is None else end) - Q(start)), ended=end is not None, apart=settled(lambda *x: len(set(x)) == 2, near, here, give, trust))


def baselines(a):
    who = {p: (c, u) for p, c, u in keyed(a[0])}; e = edges(who, a[1]); out = {}
    for k in ("whole", "within"):
        pairs = [(p, q) for p, q in combinations(who, 2) if k == "whole" or who[p][1] == who[q][1]]; same = lambda x: avg([who[p][0] == who[q][0] for p, q in x])
        seen, chance = same([x for x in pairs if x in e]), same(pairs); out[k] = dict(observed=num(seen), expected=num(chance), excess=num(less(seen, chance)))
    return dict(out, crossing=sum(who[p][1] != who[q][1] for p, q in a[1]))


def consolidation(a): return standardized([(b, 1 - x, t) for x, b, t in a[0]])


def turnover(a):
    n = Counter((int(s), int(e)) for s, e in a[0]); return dict(formed=share(n[1, 0] + n[1, 1], len(a[0])), remaining=share(n[1, 0], n[1, 0] + n[0, 0]), endedSame=share(n[1, 1], n[1, 0] + n[1, 1]), endedDifferent=share(n[0, 1], n[0, 0] + n[0, 1]))


def formation(a):
    high = dict(map(tuple, keyed(a[0]))); w1, w2 = (edges(high, w, True) for w in a[1:]); out = {}
    for k, level in (("high", 1), ("low", 0)):
        p = {x for x in permutations(high, 2) if high[x[0]] == level}; out[k] = dict(formed=share(len((p - w1) & w2), len(p - w1)), kept=share(len(p & w1 & w2), len(p & w1)))
    return out


def synthesis(a):
    f, trait, measure = a; inside(distinct([tuple(x[:4]) for x in f])); r = [x for x in f if x[2:4] == [trait, measure]]; n = Counter(x[4] for x in r)
    word = {(): "not assessed", ("+",): "positive", ("-",): "negative", ("ns",): "not significant", ("+", "ns"): "mixed", ("-", "ns"): "mixed", ("+", "-"): "conflicting", ("+", "-", "ns"): "conflicting"}[tuple(sorted(n))]
    return dict(studies=len({x[0] for x in r}), positive=n["+"], negative=n["-"], ns=n["ns"], reading=word)


from collections import Counter
ORACLE = guard(CONTRACT, {**{"1/R07." + f.__name__: f for f in (disposable, kin)}, **{"1/R08." + f.__name__: f for f in (baselines, consolidation, turnover)}, **{"1/R22." + f.__name__: f for f in (formation, synthesis)}})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/R" + k, name, "new", json.loads(json.dumps(a)))
    for x in product((0, 1, None), repeat=5): yield K("07.disposable", "every state " + " ".join("?" if v is None else str(v) for v in x), *x, 0, 30, 60)
    D = lambda name, *t: K("07.disposable", name, 1, 1, 1, 1, 1, *t)
    yield D("begun and ended on the last day", 60, 60, 60)
    yield D("ended after the last day", 0, 61, 60)
    yield D("begun after the last day", 61, None, 60)
    yield D("days in tenths", 10.1, 10.3, 11)
    yield D("days before nought", -5, None, 0)
    yield D("very far apart", -1e9, None, 1e9)
    yield K("07.kin", "nobody", [])
    yield K("07.kin", "every reason", [[str(i), s] for i, s in enumerate((*KIN, None) * 2 + ("helped",))])
    yield K("07.kin", "a word for nothing recorded", [["a", "null"]])
    yield K("07.kin", "a reason in a list", [["a", ["helped"]]])
    yield K("07.kin", "the name of a property", [["a", "constructor"]])
    B = lambda name, r, t: K("08.baselines", name, r, t)
    yield B("nobody", [], [])
    yield B("one person", [["a", "X", "1"]], [])
    yield B("no ties", [["a", "X", "1"], ["b", "X", "1"], ["c", "Y", "2"]], [])
    yield B("every tie", [["a", "X", "1"], ["b", "X", "1"], ["c", "Y", "2"]], [["a", "b"], ["c", "a"], ["c", "b"]])
    yield B("the same tie the other way round", [["a", "X", "1"], ["b", "X", "1"]], [["a", "b"], ["b", "a"]])
    yield B("a tie to oneself", [["a", "X", "1"], ["b", "X", "1"]], [["a", "a"]])
    yield B("a tie to a stranger", [["a", "X", "1"], ["b", "X", "1"]], [["a", "z"]])
    yield B("a unit called like a category", [["a", "X", "Y"], ["b", "Y", "X"], ["c", "X", "X"]], [["a", "b"], ["b", "c"]])
    yield B("categories apart by an accent", [["a", "\u00e9", "1"], ["b", "e\u0301", "1"]], [["a", "b"]])
    yield B("names of properties", [["constructor", "__proto__", "toString"], ["__proto__", "__proto__", "toString"], ["a", "constructor", "toString"]], [["constructor", "__proto__"], ["a", "constructor"]])
    for n in range(4):
        for i, r in enumerate(product(product((0, 1), repeat=2), repeat=n) if n < 3 else []): yield K("08.turnover", f"every history of {n}, {i}", r)
    yield K("08.turnover", "thirds", [[1, 0]] * 2 + [[1, 1]] + [[0, 1]] * 2 + [[0, 0]])
    for i, r in enumerate(combinations(product((0, 1), repeat=3), 3)): yield K("08.consolidation", f"three kinds of pair, {i}", r)
    yield K("08.consolidation", "no pairs", [])
    yield K("08.consolidation", "the sign turns round", [[1, 1, 1]] * 8 + [[1, 1, 0]] * 1 + [[0, 1, 1]] * 2 + [[1, 0, 1]] * 1 + [[1, 0, 0]] * 4 + [[0, 0, 0]] * 6 + [[0, 0, 1]] * 2)
    F = lambda name, r, x, y: K("22.formation", name, r, x, y)
    two = [["a", 1], ["b", 0]]
    yield F("nobody", [], [], [])
    yield F("one person", [["a", 1]], [], [])
    for i, (x, y) in enumerate(product([[], [["a", "b"]], [["b", "a"]], [["a", "b"], ["b", "a"]]], repeat=2)): yield F(f"every change of two, {i}", two, x, y)
    yield F("a nomination twice", two, [["a", "b"], ["a", "b"]], [])
    yield F("a stranger later", two, [], [["a", "z"]])
    yield F("oneself later", two, [], [["b", "b"]])
    yield F("everybody high", [["a", 1], ["b", 1], ["c", 1]], [["a", "b"]], [["a", "b"], ["c", "b"]])
    yield F("names of properties", [["constructor", 1], ["__proto__", 0]], [["constructor", "__proto__"]], [["__proto__", "constructor"]])
    S = lambda name, r, t="E", m="size": K("22.synthesis", name, r, t, m); R = lambda s, z, p="whole", t="E", m="size": [s, p, t, m, z]
    yield S("no findings", [])
    for i, w in enumerate(w for n in (1, 2, 3) for w in combinations(("+", "-", "ns"), n)): yield S("every mix of results, " + " ".join(w), [R(str(j), z) for j, z in enumerate(w)])
    yield S("the same result twice for another trait", [R("1", "+", t="N"), R("1", "ns", t="N")])
    yield S("one study, two parts", [R("1", "+"), R("1", "+", "personal")])
    yield S("study 1 and study 01", [R("1", "+"), R("01", "+")])
    yield S("parts that run together when joined", [["1", "2", "3", "size", "+"], ["1", "23", "", "size", "+"]])
    yield S("parts that would run together when joined", [["1", "2 3", "E", "size", "+"], ["1 2", "3", "E", "size", "+"], ["1", "2", "3 E", "size", "+"], ["1\",\"2", "3", "E", "size", "-"], ["1", "2\",\"3", "E", "size", "-"], ["1,2", "3", "E", "size", "ns"]])
    yield S("trait and measure the other way round", [R("1", "+", t="size", m="E")])
    yield S("a result in capitals", [R("1", "NS")])
    yield S("studies apart by an accent", [R("\u00e9", "+"), R("e\u0301", "+")])
    rng = random.Random(20); b = lambda: rng.randint(0, 1); names = ["a", "b", "c", "d", *WIDE]
    for i in range(35):
        who = names[:rng.randint(2, 6)]; und = [rng.choice([x, x[::-1]]) for x in combinations(who, 2)]; dire = list(permutations(who, 2)); pick = lambda x: [list(y) for y in rng.sample(x, rng.randint(0, min(len(x), 7)))]
        yield B(f"random {i}", [[p, rng.choice("XYZ"), rng.choice("12")] for p in who], pick(und)); yield F(f"random {i}", [[p, b()] for p in who], pick(dire), pick(dire))
        yield K("08.turnover", f"random {i}", [[b(), b()] for _ in range(rng.randint(3, 14))]); yield K("08.consolidation", f"random {i}", [[b(), b(), b()] for _ in range(rng.randint(4, 16))])
        yield K("07.kin", f"random {i}", [[p, rng.choice([*KIN, None])] for p in who])
        f = {(str(rng.randint(1, 5)), rng.choice(["whole", "personal"]), rng.choice("EEN"), rng.choice(["size", "size", "density"])): rng.choice(["+", "+", "-", "ns", "ns"] if i % 3 else ["+", "ns"]) for _ in range(rng.randint(1, 10))}; yield S(f"random {i}", [[*k, z] for k, z in f.items()])
        t = sorted(round(rng.uniform(-9, 99), 1) for _ in range(3)); yield K("07.disposable", f"random {i}", *(rng.choice([None, 0, 1, 1, 1]) for _ in range(5)), t[0], rng.choice([t[1], None]), t[2])
