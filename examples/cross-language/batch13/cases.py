"""Batch 13, obligations and sanctions. Amounts are fractions of the written decimals, so that .1 + .7 reaches .8."""
import random
from common import *

IDS = {"1/F06.credit", "1/F06.family", "1/F06.invest", "1/F06.sanction"}
FILES = ["arguments/classics.json"]
P9 = Real(0, 1e9)


class Sanction(T):
    """The capacities are numbers when the requirement is one, and lists of tasks when it is a list."""
    def pick(self, a):
        by_task = type(a) is list and len(a) == 3 and type(a[1]) is list
        return Row(List(Row(NAME, BIT, List(NAME) if by_task else P9)), List(NAME, 1) if by_task else P9, Opt(List(Row(NAME, NAME))))
    def ok(self, v): return self.pick(v).ok(v)
    def swaps(self, v): return self.pick(v).swaps(v)
    def walk(self, v): return self.pick(v).walk(v)


CONTRACT = {"1/F06.sanction": Sanction(), "1/F06.credit": Row(List(Row(NAME, P9, Opt(SHARE)))), "1/F06.family": Row(P9, P9, SHARE), "1/F06.invest": Row(P9, P9, List(P9))}
W = lambda x: Q(repr(x))


def sanction(a):
    rows, need, ties = a; keyed(rows); by_task = type(need) is list
    inside(distinct(need) if by_task else need > 0)
    e = None if ties is None else edges([r[0] for r in rows], ties)
    held = {p: c for p, h, c in rows if h}
    able = (lambda g: all(any(t in held[p] for p in g) for t in need)) if by_task else (lambda g: sum(W(held[p]) for p in g) >= W(need))
    alone = sorted(p for p in held if able([p]))
    if e is None: joint = None if len(held) > 1 and able(held) else False
    else: joint = any(len(g) > 1 and able(g) for g in clusters(list(held), e))
    return dict(externality=len(held) > 0, alone=alone, joint=joint, possible=True if alone else joint)


def credit(a):
    keyed(a[0]); q = [(W(n), None if t is None else W(t)) for _, n, t in a[0]]
    return dict(outstanding=float(sum(n for n, _ in q)), callable=[float(sum(n * (z if t is None else t) for n, t in q)) for z in (0, 1)])


def family(a):
    less_, more, r = map(Q, a); inside(less_ <= more)
    return dict(product=float(more * r - less_ * r), minimum=float((more if more < r else r) - (less_ if less_ < r else r)), additive=float(more - less_))


def invest(a):
    gain = W(a[1]); alone = gain > W(a[0]); both = gain + sum(map(W, a[2])) > W(a[0])
    return dict(alone=alone, together=both, underinvestment=both and not alone)


ORACLE = guard(CONTRACT, {"1/F06." + f.__name__: f for f in (sanction, credit, family, invest)})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 1, True)
    K = lambda k, name, *a: ("1/F06." + k, name, "new", list(a))
    S = lambda name, rows, need, ties: K("sanction", name, [list(r) for r in rows], need, None if ties is None else [list(t) for t in ties])
    tasks = [["B", 1, ["see"]], ["C", 1, ["punish"]]]
    for n, a in probes([tasks, ["see", "punish"], [["B", "C"]]], CONTRACT["1/F06.sanction"]): yield "1/F06.sanction", n + ", tasks", "probe", a
    yield S("nobody", [], 1, [])
    yield S("nobody, ties unknown", [], 1, None)
    yield S("a requirement of nought", [("B", 1, 0)], 0, [])
    yield S("the smallest requirement", [("B", 1, 0), ("C", 1, 5e-324)], 5e-324, [])
    yield S("one person, ties unknown", [("B", 1, 1)], 2, None)
    yield S("ties unknown, one is enough", [("B", 1, 2), ("C", 1, 1)], 2, None)
    yield S("tenths reach the requirement", [("B", 1, 0.1), ("C", 1, 0.7)], 0.8, [("B", "C")])
    yield S("tenths reach the requirement, ties unknown", [("B", 1, 0.1), ("C", 1, 0.7)], 0.8, None)
    yield S("ten tenths make one", [(f"p{i}", 1, 0.1) for i in range(10)], 1, [(f"p{i}", f"p{i + 1}") for i in range(9)])
    yield S("tenths stay below by the last digit", [("B", 1, 0.1), ("C", 1, 0.2)], 0.30000000000000004, [("B", "C")])
    yield S("a small part beside a large one", [("B", 1, 999999999.9), ("C", 1, 1e-9), ("D", 1, 0.1)], 1000000000, [("B", "C"), ("C", "D")])
    yield S("a small part beside a large one is decisive", [("B", 1, 999999999.9), ("C", 1, 1e-9), ("D", 1, 0.099999999)], 1000000000, [("B", "C"), ("C", "D")])
    yield S("the small part is missing", [("B", 1, 999999999.9), ("C", 1, 1e-10), ("D", 1, 0.099999999)], 1000000000, [("B", "C"), ("C", "D")])
    yield S("connected only through somebody not harmed", [("B", 1, 1), ("C", 0, 5), ("D", 1, 1)], 2, [("B", "C"), ("C", "D")])
    yield S("two groups, neither enough", [("B", 1, 1), ("C", 1, 1), ("D", 1, 1), ("E", 1, 1)], 3, [("B", "C"), ("D", "E")])
    yield S("capacity of those not harmed must still be valid", [("B", 1, 1), ("C", 0, -1)], 1, [])
    yield S("order of those who are enough", [("\U0001f600", 1, 1), ("\uff61", 1, 1), ("b", 1, 1), ("B", 1, 1), ("10", 1, 1), ("9", 1, 1)], 1, [])
    yield S("a tie twice", [("B", 1, 1), ("C", 1, 1)], 2, [("B", "C"), ("C", "B")])
    yield S("harmed as 1.0", [("B", 1.0, 1), ("C", 0.0, 1)], 1, [])
    yield S("tasks, one person has all", [("B", 1, ["see", "punish"]), ("C", 1, [])], ["punish", "see"], [])
    yield S("tasks, more than required", [("B", 1, ["see", "talk", "see"]), ("C", 1, ["punish"])], ["see", "punish"], [("B", "C")])
    yield S("tasks, ties unknown", tasks, ["see", "punish"], None)
    yield S("tasks, a required task twice", tasks, ["see", "see"], None)
    yield S("tasks, none required", tasks, [], None)
    yield S("tasks for a number", tasks, 2, None)
    yield S("numbers for tasks", [("B", 1, 1)], ["see"], None)
    yield S("tasks named by properties", [("B", 1, ["constructor"]), ("C", 1, ["__proto__"])], ["__proto__", "constructor"], [("B", "C")])
    yield S("tasks apart by an accent", [("B", 1, ["\u00e9"])], ["e\u0301"], [])
    yield S("tasks, a word inside a word", [("B", 1, ["oversee"])], ["see"], [])
    C = lambda name, *r: K("credit", name, [list(x) for x in r])
    yield C("nobody")
    yield C("all unknown", ("B", 3, None), ("C", 0.5, None))
    yield C("tenths", ("B", 0.1, 0.3), ("C", 0.2, 0.7), ("D", 0.7, None))
    yield C("large beside small", ("B", 1e9, 0), ("C", 0.1, 1), ("D", 1e-9, None))
    yield C("nought slips of an unknown debtor", ("B", 0, None))
    yield C("debtor twice", ("B", 1, 1), ("B", 2, 1))
    for a in ((0, 0, 0), (0, 1e9, 1), (1e9 - 1, 1e9, 0.3), (1e9 - 2**-23, 1e9, 0.5), (0.1, 0.3, 0.2), (0.2, 0.2, 0.2), (0, 1, 0.5), (0.3, 0.2, 0.5), (0.7, 0.9, 0.8), (1e-300, 2e-300, 1), (5, 7, 1.0)):
        yield K("family", f"from {a[0]!r} to {a[1]!r}, relation {a[2]!r}", *a)
    I = lambda name, *a: K("invest", name, *a)
    yield I("nothing at all", 0, 0, [])
    yield I("breaks even alone", 0.3, 0.3, [])
    yield I("tenths do not reach the cost", 0.8, 0.1, [0.7])
    yield I("tenths pass the cost by the last digit", 0.3, 0.1, [0.20000000000000004])
    yield I("ten tenths make one", 1, 0.1, [0.1] * 9)
    yield I("ten tenths and a little", 1, 0.1, [0.1] * 9 + [1e-300])
    yield I("a small gain beside a large cost", 1e9, 1e9, [5e-324])
    yield I("the smallest cost", 5e-324, 5e-324, [5e-324])
    yield I("seventeen digits", 0.12345678901234568, 0.12345678901234566, [1e-17, 1e-17])
    yield I("seventeen digits and more", 0.12345678901234568, 0.12345678901234566, [1e-17, 1.1e-17])
    yield I("no others and too little", 5, 4.999999999999999, [])
    rng = random.Random(13); tenth = lambda n: rng.randint(0, n) / 10
    for i in range(40):
        n = rng.randint(1, 7); who = [f"p{j}" for j in range(n - 1)] + [rng.choice(["q", *WIDE])]
        ties = rng.choice([None, *[[[a, b] for x, a in enumerate(who) for b in who[:x] if rng.random() < .35]] * 4])
        if i % 2: cap = [tenth(9) for _ in who]; need = max(.1, round(sum(rng.sample(cap, rng.randint(1, n))), 1))
        else: cap = [rng.choices("abcd", k=rng.randint(0, 3)) for _ in who]; need = rng.sample("abc", rng.randint(1, 3))
        yield S(f"random {i}", [(p, int(rng.random() < .8), c) for p, c in zip(who, cap)], need, ties)
        yield C(f"random {i}", *((p, tenth(90), rng.choice([None, tenth(10), round(rng.random(), 3)])) for p in who))
        o = [tenth(9) for _ in range(rng.randint(0, 5))]; own = tenth(9)
        yield I(f"random {i}", float(W(own) + sum(map(W, o))) if i % 2 else tenth(20), own, o)
        x = sorted([tenth(30), tenth(30)]); yield K("family", f"random {i}", *x, tenth(10))
