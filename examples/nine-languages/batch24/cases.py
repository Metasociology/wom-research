"""Batch 24, eight comparisons from the health studies. A request is [operation, parameters].

Targets come from fractions, 60-digit decimals, enumeration of corners and tables, not from the formulas of the tested programs."""
import csv, random
from decimal import Decimal, ROUND_HALF_EVEN, getcontext
from itertools import permutations, product
from common import *

getcontext().prec = 60
O = INPUT / "references/health-networks/contrasts"
LEVELS = {"H08": ["path"], "H09": ["child"], "H12": ["theory"], "nested": ["nested"], "scale": ["rounding", "orientation", "risk"],
          "H31": "rates age screening a02 companions concordance gap a11 chronic c3 loneliness support indicators external directions targeted paths".split(),
          "H33": ["classify", "compare"], "H34": "living change roster observed panel needs trend totals relative_deltas linear comparisons percentage".split()}
IDS = {"2/contrast." + g for g in LEVELS}
HOME = {k: "2/contrast." + g for g, ks in LEVELS.items() for k in ks}
OPS, FOR = {}, {}
F = lambda x: float(x)
SAFE = 2**53 - 1


def op(name, *ts):
    def add(f): FOR[name], OPS[name] = Row(*ts), f; return f
    return add


class Calls(T):
    """The operation decides which parameters are allowed."""
    def __init__(self, home): self.names = [k for k in FOR if HOME[k] == home]; self.first = Enum(*self.names)
    def pick(self, a): return Row(self.first, FOR[a[0]] if type(a) is list and a and type(a[0]) is str and a[0] in self.names else Row())
    def ok(self, v): return self.pick(v).ok(v)
    def swaps(self, v): return self.pick(v).swaps(v)
    def walk(self, v): return self.pick(v).walk(v)


class Loose(T):
    """A place where a value of the wrong kind has an answer of its own, such as null or a code."""
    def __init__(self, t): self.t = t
    def ok(self, v): return True
    def swaps(self, v): return self.t.swaps(v)
    def walk(self, v): return self.t.walk(v) if self.t.ok(v) else []


class Range(Count):
    """Whole numbers that may be negative."""
    def ok(self, v): return type(v) in (int, float) and self.lo <= v <= self.hi and v == int(v)


class Hundredths(Real):
    """A number that is printed with at most two decimals."""
    def ok(self, v): return super().ok(v) and (Q(repr(v)) * 100).denominator == 1
    def swaps(self, v): return super().swaps(v) + [9.491, 9.5, 1e-9]


class Pairs(T):
    """Bounds for unordered pairs of codes, under keys such as 2-3."""
    def ok(self, v):
        if type(v) is not dict: return False
        k = [x.split("-") for x in v]
        return (all(len(x) == 2 and x[0] in "123456" and x[1] in "123456" and len(x[0]) == len(x[1]) == 1 and x[0] != x[1] for x in k) and distinct([frozenset(x) for x in k])
                and all(type(x) in (int, float) and 0 <= x <= 1 for x in v.values()))
    def swaps(self, v): return [None, [], "x", {}, *[{**v, k: .02} for k in ("3-2", "1-1", "0-1", "7-1", "1-2-3", "12", "", "a-b", " 1-2", "1-2 ", "\uff11-\uff12", "1-\n")], {**v, "2-3": None}, {**v, "2-3": "0.02"}, {**v, "2-3": 2}, {**v, "2-3": True}]


class Text(T):
    """Any string, also the empty one."""
    def __init__(self, *near): self.near = near
    def ok(self, v): return type(v) is str
    def swaps(self, v): return [None, 7, True, "", v + " ", *self.near]


ANY = lambda *xs: Loose(Enum(*xs))
code = lambda lo, hi: Range(hi, lo)
def rounded(x): return (2 * x.numerator + x.denominator) // (2 * x.denominator)       # half goes up
def integral(v, lo=0, hi=10**6): return type(v) in (int, float) and lo <= v <= hi and v == int(v)
def ints(v): return [None if x is None else int(x) for x in v]


# ---- H08, nonreturn on six paths
TABLE8 = Rec(closed=False, overall=Hundredths(0, 100), global_p=Real(0, 1), nonreturn_pct=Row(*[Hundredths(0, 100)] * 6), p_vs_1=Row(*[Opt(Real(0, 1))] * 6), watch=List(code(1, 6)), scheffe_upper=Pairs())


@op("path", TABLE8, Loose(code(1, 6)), Loose(code(1, 6)))
def _(t, i, j):
    if not (integral(i, 1, 6) and integral(j, 1, 6)) or i == j: return None
    w = lambda x: Q(repr(x)); at = dict(zip(range(1, 7), t["nonreturn_pct"])); p = dict(zip(range(1, 7), t["p_vs_1"]))
    other = ({int(i), int(j)} - {1}).pop() if 1 in (i, j) else None
    bound = {frozenset(map(int, k.split("-"))): v for k, v in t["scheffe_upper"].items()}.get(frozenset((int(i), int(j))))
    f = lambda x: None if x is None else F(x)
    return dict(watch=i in t["watch"], delta_pp=F(w(at[i]) - w(at[j])), vs_overall_pp=F(w(at[i]) - w(t["overall"])), global_p=F(t["global_p"]), vs_1_p=f(p[other]) if other else None, scheffe_p_below=f(bound))


# ---- H09, living with a child
MARKED = Row(Real(-1e6, 1e6), Enum("", "\u2021", "*", "**", "***"))
TABLE9 = Rec(closed=False, columns=List(NAME), partner_child=List(MARKED), single_child=List(MARKED))


@op("child", TABLE9, Loose(Flag()))
def _(t, partner):
    names = t["columns"]; inside(distinct(names) and len(names) == len(t["partner_child"]) == len(t["single_child"]))
    inside(all(b != 0 or "*" not in m for b, m in t["partner_child"] + t["single_child"]))       # a marked zero has no direction
    if type(partner) is not bool: return None
    row = list(zip(names, *zip(*t["partner_child" if partner else "single_child"]))) if names else []
    good = {(n, (b > 0) != (n in {"demand", "disorder"})) for n, b, m in row if "*" in m}
    return dict(reference=["alone", "partner_only"][partner], gains=[n for n in names if (n, True) in good], losses=[n for n in names if (n, False) in good], marginal=[n for n, _, m in row if m == "\u2021"], hypothesis=None)


# ---- H12, visits
@op("theory", Loose(Real(.001, 1e6)), ANY("", "\u2020", "*", "**", "***"), Loose(Flag()))
def _(irr, mark, interaction):
    if type(irr) not in (int, float) or not 0 < irr < 1e300 or type(mark) is not str or mark not in {"", "\u2020", "*", "**", "***"} or type(interaction) is not bool: return None
    if not mark.startswith("*"): return "insufficient_at_05"
    return {(False, 1): "strain_direction", (False, -1): "support_or_control_direction", (True, 1): "ratio_increases", (True, -1): "ratio_decreases"}.get((interaction, (irr > 1) - (irr < 1)))


# ---- nested models of H20
PERIODS = "pre_gt7 pre_3_7 pre_1_3 pre_le1 post_le1 post_1_3 post_3_7 post_gt7".split()
KNOWN = {(1, 2, "main"), (2, 3, "main"), (2, 3, "interaction"), (5, 6, "men"), (7, 8, "women")}
CELL = Loose(Text("0.150", "0.1500", "-0.150", "0.000", " 0.150", "0.150\n", "00.150", "+0.150", "0,150", "\u0660.150", "1.5e1", ".150", "9.999"))
KEY = dict(source_id=Text("h20"), page=Text("1027", "1030"), table=Text("2", "3"), model=Text("6", "06"))
DATA = Rec(closed=False, values=List(Rec(closed=False, **KEY, term=Text("men"), contrast_group=Text("pre_gt7"), estimate=CELL, se=CELL)), rmse=List(Rec(closed=False, **KEY, rmse=CELL)),
           reports=List(Rec(closed=False, source_id=Text(), page=Text("1028", "1029"), from_model=Text(), to_model=Text(), term=Text(), contrast_group=Text(), printed_p=Text("<0.05"), prose=Text())))


def thousandths(x):
    return int(x.replace(".", "")) if type(x) is str and len(x.lstrip("-")) == 5 and x.count("-") <= 1 and x.lstrip("-")[1] == "." and all(c in "0123456789" for c in x.lstrip("-").replace(".", "", 1)) else None


@op("nested", DATA, Loose(code(1, 8)), Loose(code(1, 8)), ANY("main", "interaction", "men", "women"), ANY(*PERIODS))
def _(data, a, b, term, period):
    if not (integral(a) and integral(b) and type(term) is str and type(period) is str) or (a, b, term) not in KNOWN or period not in PERIODS: return None
    a, b = int(a), int(b); one = lambda x: x[0] if len(x) == 1 else None
    r = one([r for r in data["reports"] if (r["source_id"], r["page"], r["from_model"], r["to_model"], r["term"], r["contrast_group"]) == ("H20", ["1029", "1028"][a < 5], str(a), str(b), term, period)])
    out = dict(author_report=r and dict(page=r["page"], prose=r["prose"], p=r["printed_p"] or None), arithmetic=None, difference_test=None); cell = {}
    for m in (a, b):
        mine = lambda x: (x["source_id"], x["page"], x["table"], x["model"]) == ("H20", *(("1027", "2") if m < 5 else ("1030", "3")), str(m))
        v, e = one([x for x in data["values"] if mine(x) and (x["term"], x["contrast_group"]) == (term, period)]), one([x for x in data["rmse"] if mine(x)])
        cell[m] = [thousandths(x) for x in (v["estimate"], v["se"], e["rmse"])] if v and e else [None]
        if None in cell[m] or cell[m][1] <= 0 or cell[m][2] <= 0: return out
    full = 2 if a == 2 else b; f, s = cell[full], cell[a + b - full]; H = Q(1, 2)

    def bounds(n, d):
        corners = {o: (f[1] + o[0] * H)**2 - ((s[1] + o[1] * H) * (n + o[2] * H) / (d + o[3] * H))**2 for o in product((-1, 1), repeat=4)}       # squared thousandths
        lo, hi = min(corners, key=corners.get), max(corners, key=corners.get); mid = Q(f[1])**2 - (Q(s[1]) * n / d)**2; res = {}
        for name, value, unit in (("lower", corners[lo], lo[3]), ("printed", mid, 0), ("upper", corners[hi], hi[3])):
            den = (2000 * (2 * d + unit))**2; top = value / 10**6 * den; assert top.denominator == 1
            inside(abs(top) <= SAFE and den <= SAFE); res[name] = [int(top), den]
        return res
    change = cell[b][0] - cell[a][0]; out["arithmetic"] = dict(full_model=full, change=F(Q(change, 1000)), direct=bounds(f[2], s[2]), reciprocal=bounds(s[2], f[2]))
    num, den = out["arithmetic"]["direct"]["printed"]
    if num > 0: out["difference_test"] = dict(approx_abs_ratio=F((Decimal(abs(change)) / 1000 / (Decimal(num) / den).sqrt()).quantize(Decimal("1e-6"), ROUND_HALF_EVEN)))
    return out


# ---- scales
@op("rounding", *[Loose(Count(10**6))] * 3)
def _(n, d, p):
    if not all(integral(x) for x in (n, d, p)) or d == 0: return None
    n, d, p = (Q(int(x)) for x in (n, d, p)); h = Q(1, 2); ends = [(n + i * h) / (d + j * h) for i in (-1, 1) for j in (-1, 1)]
    return max(min(ends), (p - h) / 10**4) <= min(max(ends), (p + h) / 10**4)


@op("orientation", Loose(Row(*[Real(-1e9, 1e9)] * 3)), Loose(Flag()))
def _(delta, poorer):
    if poorer is not True or not Row(*[Real()] * 3).ok(delta): return None
    s = [Q(x) * k for x, k in zip(delta, (1, -1, -1))]
    return [{True: "favourable", False: "unfavourable"}[x > 0] if x else "same" for x in s]


@op("risk", Loose(Row(*[Row(*[Count(2000)] * 3)] * 2)), Loose(Count(10**6)))
def _(rows, n):
    if not integral(n, 1, SAFE) or not Row(*[Row(*[Count()] * 3)] * 2).ok(rows) or sum(sum(map(int, r)) for r in rows) != n: return None
    last = [int(r[-1]) for r in rows]; return [sum(last), last[1], last[0]]


# ---- H31, survey codes
O5, O4 = Opt(code(1, 5)), Opt(code(1, 4))
def upside(x, top): return None if x is None else list(range(top, 0, -1))[int(x) - 1]


@op("rates", Row(*[Count(10**7)] * 6))
def _(v):
    invited, took, main, *more = map(int, v); done = main + sum(more); inside(done and done <= took <= invited)
    return [sum(more), done, rounded(Q(1000 * done, invited)), rounded(Q(1000 * done, took))]


@op("age", Count(130))
def _(v): return [int(v) in r for r in (range(19, 80), range(18, 80), range(20, 65), range(19, 65))]


@op("screening", Row(*[Opt(Flag())] * 3))
def _(v): return {(True, True): 1, (True, False): 2, (False, True): 3, (False, False): 4}.get(tuple(v[1:]))


@op("a02", Row(*[O5] * 3))
def _(v): return [*[upside(x, 5) for x in v], None if None in (v[0], v[2]) else {v[0], v[2]} <= {4, 5}]


def ranked(v, top): inside(v and distinct(v) and len(v) <= top); return ints(v)


@op("companions", List(code(1, 12)))
def _(v): x = [{8: 2}.get(k, k) for k in ranked(v, 12)]; return [x[0], [k for k in range(1, 13) if k in x]]


@op("concordance", Row(*[Row(List(code(1, top)), code(1, last)) for top, last in ((12, 13), (20, 20), (25, 25))]))
def _(v):
    out = []
    names = [dict(zip([*range(1, 6), *range(7, 13)], range(1, 12))), *[{k: k for k in range(1, n)} for n in (20, 25)]]       # wanted code to code in the ranking. Others have no counterpart.
    for (row, want), top, same in zip(v, (12, 20, 25), names):
        r = ranked(row, top); k = same.get(int(want)); out.append(None if k is None else 0 if k not in r else [2, 1][r.index(k) > 0])
    return [*out, None if None in out else sum(out)]


@op("gap", Row(*[Count(1000)] * 3))
def _(v): m, w, s = map(int, v); return [w - m, s in (w - m, m - w)]


@op("a11", Row(code(1, 9), Opt(Row(*[O5] * 9))))
def _(reason, *_x):
    reason, v = reason
    if reason == 9: inside(v is None); return None
    inside(v is not None); return [[upside(v[i - 1], 5) if i in {1, 3, 4, 6} else ints(v)[i - 1] for i in (1, 2, 3, 4, 6, 7, 8)], None if v[4] is None else v[4] == 2]


@op("chronic", Row(*[Opt(code(1, 2))] * 13))
def _(v): return [min(4, sum(f(x) for x in v)) for f in (lambda x: x == 2, lambda x: x is None or x == 2)]


@op("c3", Row(*[O4] * 11))
def _(v):
    look = None if v[5] is None else v[5] == 3; rest = v[:5] + v[6:]
    return [None, None, look] if None in rest else [int(sum(rest)), sum(upside(x, 4) if i in {4, 7} else int(x) for i, x in enumerate(rest)), look]


@op("loneliness", Row(*[O4] * 3))
def _(v): return [upside(x, 4) for x in v]


@op("support", Row(*[O5] * 3, Opt(code(1, 6))))
def _(v):
    few = {1: [0, 0], 2: [1, 2], 3: [3, 4], 4: [5, 9], 5: [10, None]}; many = {1: [0, 0], 2: [1, 2], 3: [3, 5], 4: [6, 10], 5: [11, 20], 6: [21, None]}
    return [None if x is None else t[x] for x, t in zip(v, (few, few, few, many))]


TOPS = (5, 5, 5, 5, 10, 4, 4, 5, 5, 5, 5, 6, 10, 5)


@op("indicators", Row(*[Opt(code(0 if t == 10 else 1, t)) for t in TOPS]))
def _(v): return [upside(x, t) if i in {0, 1, 2, 3, 5, 7, 13} else None if x is None else int(x) for i, (x, t) in enumerate(zip(v, TOPS))]


@op("external", Row(*[O5] * 3))
def _(v): return [upside(v[i], 5) for i in (2, 0, 1)]


@op("directions", Row(*[Row(*[code(-1, 1)] * 7)] * 4))
def _(v):
    want = [[1, -1, 1, 1, 1, -1, -1]] + [[-1, 1, -1, -1, -1, 1, 1]] * 3
    return [[i + 1, "1234678".index(c) and int(c) or 1] for i in range(4) for j, c in enumerate("1234678") if v[i][j] != want[i][j]]


@op("targeted", Row(*[Count(1000)] * 4))
def _(v): v = ints(v); return [*[x - v[3] for x in v[:3]], v[2] > 200]


@op("paths", Row(*[code(-10**4, 10**4)] * 5))
def _(v): d, a, b, c, e = (Q(int(x), 100) for x in v); return [int(10**4 * x) for x in (d, a * b, c * e, a * b + c * e, d + a * b + c * e)]


# ---- H33
@op("classify", code(1, 6), Row(*[Opt(Flag())] * 3))
def _(k, seen):
    words = [f"{i:03b}" for i in range(8)]; words = [w for w in words if all(s is None or "01"[s] == c for s, c in zip(seen, w))]; n = sorted(w.count("1") for w in words)
    return dict(group={1: "alone", 2: "close", 3: "close", 4: "organized", 5: "organized"}.get(k), possible=words, lower=n[0], upper=n[-1], overlap=[n[0] > 1, n[-1] > 1])


@op("compare", Row(*[code(-10**4, 10**4)] * 3))
def _(v): return dict(direction=[(x > 0) - (x < 0) for x in v], residual=int(sum(v)))


# ---- H34
KINDS = [(True, False, False), (True, True, False), (True, False, True), (True, True, True), (False, False, False), (False, True, False), (False, False, True), (False, True, True)]
STEPS = [[0, 1, 1, 1, 2, 1, 1, 1], *[[3] * 8] * 3, [1, 1, 1, 1, 0, 1, 1, 1], *[[3] * 8] * 3]
PEOPLE = Row(Bit(), *[Count(10**4)] * 3)


@op("living", *[Loose(Flag())] * 3)
def _(*v): return KINDS.index(v) + 1 if all(type(x) is bool for x in v) else 0


@op("change", *[Loose(code(1, 8))] * 2)
def _(a, b): return STEPS[int(a) - 1][int(b) - 1] if integral(a, 1, 8) and integral(b, 1, 8) else 4


def home(v): return 1 + int(sum(v)), 1 + KINDS.index((v[0] == 1, v[1] != 0, v[2] != 0 or v[3] != 0))


@op("roster", PEOPLE)
def _(v): return list(home(v))


def seen_change(u, v):
    (n, a), (m, b) = home(u), home(v); s = STEPS[a - 1][b - 1]
    more = {(k, k): 0 for k in range(1, 9)} | {(2, 1): 2} | ({(2, 4): 1, (6, 8): 1} if v[2] and not v[3] else {})
    return [m - n, a, b, s, more.get((a, b), s)]


@op("observed", PEOPLE, PEOPLE)
def _(u, v): return seen_change(u, v)


@op("panel", *[List(Row(NAME, PEOPLE))] * 2)
def _(u, v):
    a, b = dict(keyed(u)), dict(keyed(v)); return [[[k, seen_change(a[k], b[k])] for k in a if k in b], [k for k in a if k not in b], [k for k in b if k not in a]]


@op("needs", *[Row(Opt(code(-10**7, 10**7)), Opt(code(1, 10**7)))] * 2)
def _(u, v):
    x = [None if None in w else Q(int(w[0]), int(w[1])) for w in (u, v)]; f = lambda q: None if q is None else [q.numerator, q.denominator]
    return [f(x[0]), f(x[1]), f(less(x[1], x[0])), *[None if q is None else q < 1 for q in x]]


@op("trend", Row(*[code(1, 10**7)] * 3))
def _(v): n, c, late = map(int, v); return [rounded(Q(late, n) * 1000 - 1000), rounded(Q(late, c) * 1000 - 1000), 100 * c - 112 * n]


@op("totals", Row(*[Count(10**6)] * 3), Row(*[Count(1000)] * 3))
def _(n, r): n, r = ints(n), ints(r); inside(sum(n)); return [sum(n), n[1] + n[2], rounded(1000 * (1 - Q(n[0], sum(n)))), r[1] + r[2], sum(r) - 1000]


@op("relative_deltas", Row(*[code(-10**4, 10**4)] * 3))
def _(v): s, lo, hi = map(int, v); return [(lo > 0) - (lo < 0), lo - s, hi - s]


# Log contrasts in hundredths against white stable households, group by change, and marital status.
GRID = {("complexity", 1): ([[0, -2, 4], [-8, -10, -4], [-29, -31, -25]], [0, -9, 22]), ("complexity", 2): ([[0, 1, 11], [0, -15, -12], [-19, -30, -50]], [0, -11, 23]),
        ("size", 1): ([[0, -3, 3], [-8, -11, -5], [-29, -32, -26]], [0, -8, 22]), ("size", 2): ([[0, 0, 9], [1, -14, -14], [-18, -35, -45]], [0, -11, 22])}
AXIS = Enum("complexity", "size")


@op("linear", AXIS, code(1, 2), Row(*[code(0, 2)] * 3, code(0, 130), Bit(), Bit(), code(-10**4, 10**4), code(-100, 100), Bit(), code(1, 10**4)))
def _(axis, model, x):
    grid, status = GRID[axis, int(model)]; m, s, g, *rest = map(int, x)
    base = {1: 102500, 2: 102400}[model]; by = zip(rest, (70, 0, 0, 1000, 3, 0, 2), (-100, -900, 3200, 39, 900, -900, 200 if model == 1 else 300))
    return base + 100 * (grid[g][m] + status[s]) + sum((a - b) * c for a, b, c in by)


@op("comparisons", AXIS, code(1, 2), code(0, 2), code(1, 2))
def _(axis, model, g, m):
    grid = GRID[axis, int(model)][0]; g, m = int(g), int(m); within = grid[g][m] - grid[g][0]
    return [within - grid[0][m] if g and model == 2 else None, within, grid[g][m], grid[g][m] - grid[0][m]]


@op("percentage", code(-500, 500))
def _(v): return int((1000 * ((Decimal(int(v)) / 100).exp() - 1) + Decimal("0.5")).to_integral_value("ROUND_FLOOR"))


CONTRACT = {i: Calls(i) for i in IDS}
ORACLE = guard(CONTRACT, {i: lambda a: OPS[a[0]](*a[1]) for i in IDS})
K = lambda name, case, *p, src="made here": (HOME[name], f"{name}: {case}", src, [name, list(p)])


# ---- earlier cases
def table(name): return list(csv.DictReader((O / "limits" / name).read_text("utf-8-sig").splitlines(), delimiter="\t"))
PRINTED = json.loads((O / "limits/printed.json").read_text("utf-8-sig"))
FULL = dict(values=table("H20-values.tsv"), rmse=table("H20-rmse.tsv"), reports=table("H20-tests.tsv"))
PLAN = [(1, 2, "main"), (2, 3, "main"), (2, 3, "interaction"), (5, 6, "men"), (7, 8, "women")]


def slim(a, b, term, period, **more):
    """Only the rows that this question may touch, and some that it must pass over."""
    keep = lambda r: r["contrast_group"] == period and r.get("model", r.get("from_model")) in (str(a), str(b)); d = dict(values=[r for r in FULL["values"] if keep(r)], rmse=FULL["rmse"], reports=[r for r in FULL["reports"] if keep(r)])
    return d | more


def checks(folder):
    """The cases and answers that the original check builds for itself."""
    import runpy, sys, importlib
    sys.path.insert(0, str(O / folder)); sys.modules.pop("rules", None)
    try: m = runpy.run_path(str(O / folder / "check.py"), run_name="cases")
    finally: sys.path.pop(0); sys.modules.pop("rules", None)
    return [(k, [a] if folder == "h31" else a, z) for (k, a), z in zip(m["cases"], m["answers" if folder == "h31" else "expected"])], m["fixed"]


def early(folder, whole=False):
    rows, fixed = checks(folder); seen = {}
    for i, (k, a, z) in enumerate(rows):
        seen[k] = seen.get(k, 0) + 1
        step = dict(chronic=211, c3=97, needs=11, linear=5, paths=9, a02=3).get(k, 1)
        if whole or i < fixed or seen[k] % step == 0: yield k, a, z


def published():
    return {(HOME[k], dump([k, a])): dict(s="reject") if z == "invalid" else dict(s="ok", v=z) for h in ("h31", "h34") for k, a, z in early(h)}


def cases():
    rng = random.Random(24); r, I = rng.random, rng.randint; dec = lambda lo, hi, d=2: round(rng.uniform(lo, hi), d)
    old = lambda name, *p: K(name, "checked before", *p, src="earlier checks")
    P8, P9 = PRINTED["H08"], PRINTED["H09"]
    for i, j in permutations(range(1, 7), 2): yield old("path", P8, i, j)
    for i, j in ((1, 1), (0, 2), (1, 7), (True, 2), (None, 1)): yield old("path", P8, i, j)
    for x in (True, False, None, 0, "0"): yield old("child", P9, x)
    for v in table("H12-values.tsv"): yield old("theory", float(v["IRR"]), v["mark_printed"], v["predictor"].endswith("_x_esteem"))
    for a in ((.7, "*", False), (.7, "*", True), (1.2, "*", True), (1.2, "\u2020", False), (1.2, "", False), (1.2, None, False), (1, "*", False), (-1, "**", False), (True, "**", False), (1.406, "**", None)): yield old("theory", *a)
    for a, b, t in PLAN:
        for p in PERIODS: yield old("nested", FULL if p in ("pre_gt7", "post_le1") else slim(a, b, t, p), a, b, t, p)
    for a in ((3, 2, "main", "pre_le1"), (2, 4, "interaction", "pre_1_3"), (1, 2, "interaction", "pre_le1"), (5, 6, "women", "pre_gt7"), (7, 8, "women", "stable")): yield old("nested", slim(*a), *a)
    A = (5, 6, "men", "pre_gt7"); S = slim(*A); V, E, R = S["values"], S["rmse"], S["reports"]; put_in = lambda rows, test, **new: [dict(x, **new) if test(x) else x for x in rows]
    six = lambda x: x["model"] == "6" and x.get("term", "men") == "men"; N = lambda name, **d: K("nested", name, S | d, *A, src="earlier checks")
    yield N("no error of model 6", rmse=[x for x in E if not six(x)]); yield N("zero error", rmse=put_in(E, six, rmse="0.000")); yield N("error twice", rmse=E + [x for x in E if six(x)]); yield N("negative se", values=put_in(V, six, se="-0.147"))
    yield N("another term", values=put_in(V, six, term="main")); yield N("no reports", reports=[]); yield N("report twice", reports=R * 2); yield N("stars", values=put_in(V, six, stars="***")); yield N("zero difference", values=put_in(V, six, se="0.150"), rmse=put_in(E, six, rmse="1.117"))
    yield N("larger se", values=put_in(V, six, se="0.200"))
    tables = json.loads((O / "measurement/tables.json").read_text("utf8")); by = json.loads((O / "trends/rest.json").read_text("utf8"))["by_capacity"]
    for a in ([by, tables["h31"]["n"]], [by, 2000], [[[0, 0, 0], [0, 0, 1]], 1]): yield old("risk", *a)
    for a in ([tables["h26"]["main"], True], [[0, -1, -1], True], [[1, 2, 3], False], [[None, 2, 3], True]): yield old("orientation", *a)
    for a in ([1, 0, 1], [500, 1000, 5000], *[[round(x * 10000) for x in (tables["h25"][g]["t8"][-1], tables["h25"][g]["t5"][0], tables["h25"][g]["t9"][0])] for g in ("with", "without")]): yield old("rounding", *a)
    for h in ("h31", "h34"):
        for k, a, _ in early(h): yield old(k, *a)
    for c in range(1, 7):
        for d in product((True, False, None), repeat=3): yield old("classify", c, list(d))
    for a in ([10, -7, -2], [-9, 3, 6], [0, 0, 0], None, "abc", {}, [0, 1], [True, 0, 0], [0, None, 0], [10001, 1, 0], [1.25, 1, 0], [1.0, 0, -1], [-10000, 10000, 0], [-10001, 0, 0]): yield old("compare", a)
    for c in (0, 7, None, True, "1", 1.25): yield old("classify", c, [None] * 3)
    for d in (None, "abc", {}, [0, 1, 1], [True, False], [None] * 4, [True, "no", None]): yield old("classify", 2, d)
    yield old("classify", 1.0, [True, None, False])
    # one change at a time to a valid input of every operation
    first = dict(path=[P8, 6, 3], child=[P9, True], theory=[1.406, "**", False], nested=[S, *A], rounding=[500, 1000, 5000], orientation=[[.1, .4, -.2], True], risk=[by, 1500], rates=[[16262, 4304, 1500, 200, 200, 100]], age=[19], screening=[[True, False, True]], a02=[[4, 1, 5]],
                 companions=[[8, 1, 2, 6]], concordance=[[[[6, 2], 7], [[2, 3], 3], [[1], 4]]], gap=[[490, 682, 192]], a11=[[2, [1, 5, 1, 1, 2, 1, 5, 5, 4]]], chronic=[[2, 2, 2, 1] + [None] * 9], c3=[[1, 1, 1, 1, 4, 3, 1, 1, 4, 1, 1]], loneliness=[[1, 2, 4]], support=[[3, 3, 3, 3]],
                 indicators=[[1, 1, 1, 1, 10, 1, 4, 1, 5, 5, 5, 6, 10, 1]], external=[[1, 2, 5]], directions=[[[1, -1, 1, 1, 1, -1, -1]] + [[-1, 1, -1, -1, -1, 1, 1]] * 3], targeted=[[95, 144, 206, 129]], paths=[[70, -44, -130, 28, 45]], classify=[3, [True, None, False]], compare=[[10, -7, -2]],
                 living=[True, False, True], change=[1, 5], roster=[[1, 0, 2, 0]], observed=[[1, 1, 0, 0], [1, 1, 1, 0]], panel=[[["a", [0, 0, 0, 0]], ["b", [1, 0, 0, 0]]], [["c", [1, 0, 0, 0]], ["a", [1, 0, 0, 0]]]], needs=[[40000, 20000], [45000, 30000]], trend=[[42681, 47654, 43220]],
                 totals=[[1479, 412, 319], [681, 186, 134]], relative_deltas=[[-16, 24, -97]], linear=["complexity", 2, [2, 1, 1, 70, 1, 0, 1000, 3, 1, 2]], comparisons=["size", 2, 1, 2], percentage=[22])
    assert set(first) == set(FOR)
    for name, a in first.items():
        for case, p in probes([name, a], CONTRACT[HOME[name]]): yield HOME[name], f"{name}: {case}", "probe", p
    for i in range(4): yield old("nested", FULL, *(*PLAN[0], "pre_le1")[:i], [*PLAN[0], "pre_le1"][i], *(*PLAN[0], "pre_le1")[i + 1:])
    # tables of our own
    T8 = lambda **d: P8 | d
    yield K("path", "a path that nobody tested", T8(p_vs_1=[None] * 6), 1, 4); yield K("path", "the first p is not read", T8(p_vs_1=[.5] * 6), 1, 4); yield K("path", "no bounds, nobody watched", T8(scheffe_upper={}, watch=[]), 2, 3); yield K("path", "bound under the other order", T8(scheffe_upper={"3-2": .5, "1-6": 0}), 2, 3); yield K("path", "bound of zero", T8(scheffe_upper={"3-2": .5, "1-6": 0}), 6, 1)
    yield K("path", "floats", T8(watch=[2.0]), 2.0, 1.0); yield K("path", "rates alike", T8(nonreturn_pct=[5, 5.0, 100, 0, .07, .3]), 1, 2); yield K("path", "both codes wrong", P8, 0, 0); yield K("path", "more fields", T8(note="x"), 5, 6); yield K("path", "a third decimal", T8(nonreturn_pct=[5, 5, 5, 5, 5, 5.001]), 1, 2)
    for _ in range(30): yield K("path", "random rates", T8(nonreturn_pct=[dec(0, 100) for _ in range(6)], overall=dec(0, 100), p_vs_1=[None if r() < .2 else dec(0, 1, 3) for _ in range(6)], watch=rng.sample(range(1, 7), I(0, 6))), *rng.sample(range(1, 7), 2))
    T9 = lambda **d: P9 | d; rows = lambda n: [[rng.choice([-1, 1]) * dec(.01, 3), rng.choice(["", "\u2021", "*", "**", "***"])] for _ in range(n)]
    yield K("child", "no columns", dict(columns=[], partner_child=[], single_child=[]), True); yield K("child", "rows of two lengths", T9(single_child=P9["single_child"][:4]), True); yield K("child", "a column twice", T9(columns=["network"] * 5), False); yield K("child", "a marked zero", T9(single_child=[[0, "*"]] * 5), False); yield K("child", "a marked zero in the other row", T9(single_child=[[0.0, "*"]] * 5), True)
    yield K("child", "an unmarked zero", T9(single_child=[[0, ""], [0.0, "\u2021"]] + [[1e-9, "*"], [-1e-9, "*"], [-1e-9, "***"]]), False); yield K("child", "the other mark", T9(single_child=[[1, "\u2020"]] * 5), False); yield K("child", "columns of our own", dict(columns=["Demand", "disorder ", "demand", "\u00e9", "e\u0301"], partner_child=[[1, "*"]] * 5, single_child=[[-1, "**"]] * 5), True)
    for i in range(20): n = I(1, 5); yield K("child", "random", dict(columns=rng.sample(P9["columns"], n), partner_child=rows(n), single_child=rows(n)), i % 2 == 0)
    for x in (1.0, 1.0000000000000002, .9999999999999999, 1e-300, 1e299, 0, 0.0, -0.0, -.5, "1.4", [1.4], 2, 1):
        for m in ("", "\u2020", "*"): yield K("theory", "around one", x, m, x == 1); yield K("theory", "around one", x, m, x != 1)
    for m in ("****", "* ", "\u2021", "+", " ", 0, False, ["*"]): yield K("theory", "another mark", 1.4, m, True)
    # printed cells of our own. Large values pass the range that every JSON reader keeps exact.
    def made(a, b, t, p, cells, report=True):
        q = lambda x: f"{'-' * (x < 0)}{abs(x) // 1000}.{abs(x) % 1000:03}"; pg, tb = ("1027", "2") if a < 5 else ("1030", "3"); at = lambda m: dict(source_id="H20", page=pg, table=tb, model=str(m))
        return dict(values=[at(m) | dict(term=t, contrast_group=p, estimate=q(c[0]), se=q(c[1])) for m, c in zip((a, b), cells)], rmse=[at(m) | dict(rmse=q(c[2])) for m, c in zip((a, b), cells)],
                    reports=[dict(source_id="H20", page="1028" if a < 5 else "1029", from_model=str(a), to_model=str(b), term=t, contrast_group=p, printed_p=rng.choice(["", "<0.05"]), prose="made up")] if report else []), a, b, t, p
    for name, x, y in (("nothing changes", (100, 200, 1000), (100, 200, 1000)), ("smallest", (0, 1, 1), (0, 1, 1)), ("tiny radicand", (0, 2, 1), (9999, 2, 1)), ("zero change", (-500, 300, 900), (-500, 100, 900)), ("largest", (-9999, 9999, 9999), (9999, 9999, 9999)), ("largest full", (0, 9999, 9999), (0, 1, 1)), ("wide", (0, 4700, 5000), (1, 4699, 5000)), ("wide alike", (0, 6999, 6999), (1, 6999, 6999)), ("near the limit", (0, 6000, 7908), (0, 1, 7908)), ("past the limit", (0, 6000, 7909), (0, 1, 7909)), ("large squares, small gap", (0, 7007, 7001), (1, 7003, 7005))):
        for q in PLAN[:4]: yield K("nested", name, *made(*q, "post_1_3", (x, y)))
    for i in range(60): yield K("nested", "random cells", *made(*rng.choice(PLAN), rng.choice(PERIODS), [(I(-999, 999), I(1, 400), I(900, 1300)) for _ in "ab"], r() < .7))
    for i in range(40): yield K("nested", "random large cells", *made(*rng.choice(PLAN), rng.choice(PERIODS), [(I(-9999, 9999), I(1, 9999), I(1, 9999)) for _ in "ab"], r() < .7))
    d, *q = made(5, 6, "men", "pre_le1", [(100, 150, 1100), (200, 160, 1000)]); yield K("nested", "a row twice", d | dict(values=d["values"] * 2), *q); yield K("nested", "nothing at all", dict(values=[], rmse=[], reports=[]), *q); yield K("nested", "floats", d, 5.0, 6.0, "men", "pre_le1"); yield K("nested", "a list as term", d, 5, 6, ["men"], "pre_le1"); yield K("nested", "halves", d, 5.5, 6, "men", "pre_le1")
    for a in ((0, 1, 0), (0, 1, 10000), (0, 1, 10001), (1, 1, 10000), (0, 10**6, 0), (0, 10**6, 1), (10**6, 1, 10**6), (10**6, 10**6, 10000), (10**6, 0, 1), (1, 2, 10**6), (1, 3, 3333), (1, 3, 1429), (1, 3, 6000), (1.0, 2, 5000)): yield K("rounding", str(a), *a)
    # the interval touches the printed one exactly
    touching = [a for a in ((n, d, p) for d in (2, 12, 62, 312, 499, 562, 812) for p in range(0, 10**4, 7) for n in {(2 * p + 1) * (2 * d + 1) // 40000, ((2 * p - 1) * (2 * d - 1) // 20000 - 1) // 2} if n >= 0) if (2 * a[0] - 1) * 20000 == (2 * a[2] + 1) * (2 * a[1] + 1) or (2 * a[0] + 1) * 20000 == (2 * a[2] - 1) * (2 * a[1] - 1)]
    for d in range(1, 40):       # denominators for which the ends can meet: (2d+1)(2p+1) is a multiple of 20000 only when it is even, which it never is
        n = I(0, 3 * d); lo = Q(2 * n - 1, 2 * d + 1); hi = Q(2 * n + 1, 2 * d - 1)
        for p in {(lo * 10**4 - Q(1, 2)).__floor__(), (lo * 10**4 - Q(1, 2)).__ceil__(), (hi * 10**4 + Q(1, 2)).__floor__(), (hi * 10**4 + Q(1, 2)).__ceil__()}:
            if p >= 0: yield K("rounding", "at the edge", n, d, p)
    assert not touching
    for a in ([[0, 0.0, -0.0], True], [[1e-300, 1e-300, -1e-300], True], [[1, 2], True], [[1, 2, 3], None], ["abc", True], [[1, "2", 3], True], [[1, 2, 3], 1], [None, True]): yield K("orientation", str(a), *a)
    for a in ([[[1, 2, 3], [4, 5, 6]], 21], [[[1, 2, 3], [4, 5, 6]], 21.0], [[[1.0, 2, 3], [4, 5, 6]], 21], [[[0] * 3] * 2, 0], [[[1, 2, 3], [4, 5]], 15], [[[1, 2, 3]], 6], [[[2, -1, 0], [0, 0, 0]], 1], [[[True, 0, 0], [0, 0, 0]], 1]): yield K("risk", str(a), *a)
    # survey codes
    for v in ([1, 1, 1, 0, 0, 0], [10**7] * 3 + [0] * 3, [10**7, 10**7, 0, 1, 0, 0], [2000, 2000, 1, 0, 0, 0], [2000, 400, 3, 0, 0, 0], [3000, 200, 113, 0, 0, 0], [10**7, 10**7, 9999, 1, 0, 0], [200, 200, 113, 0, 0, 0], [5, 4, 5, 0, 0, 0], [0] * 6): yield K("rates", str(v), v)
    for v in (*range(17, 22), *range(63, 67), 78, 79, 81, 0, 130, 131, 19.0, 19.5, "19"): yield K("age", str(v), v)
    for v in ([None] * 3, [1, None, None], [False, None, True]): yield K("screening", str(v), v)
    for v in ([5, 5, 5], [None] * 3, [4, 6, 4], [4.0, 1.0, 5.0]): yield K("a02", str(v), v)
    for v in ([*range(1, 13)], [*range(12, 0, -1)], [8], [2], [2, 8], [8.0, 2], [8, 2, 8], [10, 9, 11, 1], [*range(1, 13), 12]): yield K("companions", str(v), v)
    for w in range(1, 15): yield K("concordance", f"wanted {w}", [[[11, 5, 6, w % 12 + 1] if w % 12 + 1 not in (11, 5, 6) else [11, 5, 6], w], [[3, 1], 1], [[24, 25], 24]])
    for v in ([[[1], 1], [[20], 20], [[1], 1]], [[[1], 1], [[1], 1], [[1], 25]], [[[1], 1], [[1], 21], [[1], 1]], [[[1], 1], [[], 1], [[1], 1]], [[[1.0], 1], [[1], 1.0], [[2, 1], 1]], [[[1, 1.0], 1], [[1], 1], [[1], 1]]): yield K("concordance", str(v), v)
    for v in ([1, 1, 0], [0, 1000, 1000], [1000, 0, 1000], [5, 3, 3]): yield K("gap", str(v), v)
    for v in ([9, None], [9.0, None], [1, None], [9, []], [8, [None] * 9], [8, [1.0] * 9], [10, None], [3, [1, 2, 3, 4, None, 5, 4, 3, 2]]): yield K("a11", str(v), v)
    for v in ([None] * 13, [1] * 13, [2] * 5 + [1] * 8, [1, 2.0] + [None, 1, 2] * 3 + [1, 1], [2] * 3 + [1] * 9 + [None], [2] * 12): yield K("chronic", str(v), v)
    for v in ([4] * 11, [1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3], [1, 2, 3, 4, 1, None, None, 4, 1, 2, 3], [1.0] * 11, [2] * 10 + [5]): yield K("c3", str(v), v)
    for v in ([None] * 3, [5, 1, 1], [3.0, 1, 1]): yield K("loneliness", str(v), v)
    for x in range(0, 8): yield K("support", f"code {x}", [min(x, 5)] * 3 + [x])
    yield K("indicators", "zeros", [1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1]); yield K("indicators", "unknown", [None] * 14); yield K("indicators", "zero elsewhere", [0] * 14); yield K("indicators", "all apart", [2, 3, 4, 1, 7, 2, 3, 4, 5, 1, 2, 6, 3, 2])
    yield K("directions", "all zero", [[0] * 7] * 4); yield K("directions", "all reversed", [[-1, 1, -1, -1, -1, 1, 1]] + [[1, -1, 1, 1, 1, -1, -1]] * 3)
    for v in ([0, 0, 200, 1000], [1000, 0, 201, 0]): yield K("targeted", str(v), v)
    for v in ([-10**4] * 5, [10**4, -10**4, 10**4, 10**4, 10**4], [0] * 5): yield K("paths", str(v), v)
    for v in ([-0.0, 0, 1], [10**4] * 3, [-10**4] * 3): yield K("compare", str(v), v)
    # households
    for v in product((True, False), repeat=3): yield K("living", str(v), *v)
    for a in ((1.0, 5.0), (5, 0), (0, 5), (9, 9), (2.5, 1), (None, None), (4, 4), (8, 8)): yield K("change", str(a), *a)
    H4 = [[1, 0, 0, 0], [1, 2, 0, 0], [1, 0, 1, 0], [1, 1, 1, 0], [1, 1, 0, 2], [1, 1, 1, 1], [0, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 3], [0, 0, 2, 0], [0, 2, 1, 0], [0, 1, 0, 1], [0, 1, 1, 1]]
    for a in H4:
        for b in H4: yield K("observed", "every kind", a, b)
    yield K("observed", "large", [1, 10**4, 10**4, 10**4], [0, 0, 0, 0]); names = ["\u00e9", "e\u0301", "10", "1", "01", "z", "A", "\uff61", "\U0001f600", "__proto__", "constructor"]
    yield K("panel", "names", [[k, rng.choice(H4)] for k in names[:9]], [[k, rng.choice(H4)] for k in reversed(names)]); yield K("panel", "same names", [[k, H4[1]] for k in names], [[k, H4[0]] for k in sorted(names)]); yield K("panel", "a name twice in the second", [], [["a", H4[0]], ["a", H4[0]]]); yield K("panel", "names like numbers", [["10", H4[0]], ["9", H4[1]], ["1", H4[2]]], [["1", H4[0]], ["9", H4[2]], ["2", H4[2]]])
    for i in range(15): u, v = (rng.sample(names, I(0, 7)) for _ in "ab"); yield K("panel", "random", [[k, rng.choice(H4)] for k in u], [[k, rng.choice(H4)] for k in v])
    for a in (([None, None], [None, None]), ([None, 0], [1, 1]), ([None, "x"], [1, 1]), ([1, None], [1, 1]), ([10**7, 1], [-10**7, 1]), ([9999991, 9999973], [-9999991, 9999971]), ([-3, 6], [6, 4]), ([0, 7], [0, 9]), ([7, 7], [8, 7]), ([1, 3], [5, 6]), ([1.0, 2], [1, 2.0])): yield K("needs", str(a), *a)
    for _ in range(25): yield K("needs", "random", *[[I(-10**7, 10**7), I(1, 10**7)] for _ in "ab"])
    for v in ([1, 1, 1], [1, 10**7, 10**7], [10**7, 1, 1], [2000, 2000, 2001], [2000, 2000, 1999], [2000, 2000, 1997], [400, 80, 401], [16, 48, 17], [10**7, 10**7 - 1, 9995000], [3, 7, 10**7], [10**7, 9999999, 1]): yield K("trend", str(v), v)
    for _ in range(15): yield K("trend", "random", [I(1, 10**I(1, 7)) for _ in range(3)])
    for a in (([1, 0, 0], [0, 0, 0]), ([0, 1, 0], [1000] * 3), ([1999, 1, 0], [500, 500, 0]), ([1997, 1, 2], [333] * 3), ([10**6] * 3, [334, 333, 333]), ([87, 100, 13], [1, 1, 1]), ([0, 0, 0], [1, 2, 3])): yield K("totals", str(a), *a)
    for v in ([0, 0, 0], [10**4, -10**4, 10**4], [-1, 1, -0.0]): yield K("relative_deltas", str(v), v)
    for ax, m in GRID:
        for _ in range(6): yield K("linear", "random", ax, m, [I(0, 2), I(0, 2), I(0, 2), I(0, 130), I(0, 1), I(0, 1), I(-10**4, 10**4), I(-100, 100), I(0, 1), I(1, 10**4)])
        for g, k in product(range(3), (1, 2)): yield K("comparisons", "every cell", ax, m, g, k)
    yield K("linear", "Size", "Size", 1, [0, 0, 0, 0, 0, 0, 0, 0, 0, 1]); yield K("linear", "floats", "size", 1.0, [2.0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0]); yield K("comparisons", "no change", "size", 1, 0, 0)
    for v in (*range(-500, 501, 25), -501, 501, 0, -0.0, 1, -1, 22.0, 22.5, "22"): yield K("percentage", str(v), v)
