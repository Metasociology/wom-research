"""Shared loading of earlier cases for the oracle files."""
import json
from fractions import Fraction as Q
from pathlib import Path
from contract import *
from paths import INPUT

WORK = Path(__file__).resolve().parents[1]
STUDIES = INPUT / "references/social-capital/studies"


class Outside(Exception): pass


def inside(x):
    if not x: raise Outside


def dump(o): return json.dumps(o, ensure_ascii=False, separators=(",", ":"))


def distinct(xs): return len(set(xs)) == len(xs)


def share(a, b): return float(Q(a) / Q(b)) if b else None


def mean(xs): return share(sum(map(Q, xs)), len(xs)) if xs else None


def gap(a, b): return float(sum(map(Q, a)) / len(a) - sum(map(Q, b)) / len(b)) if a and b else None


def guard(contract, oracle):
    def wrap(k):
        def g(a):
            inside(contract[k].ok(a)); return oracle[k](a)
        return g
    return {k: wrap(k) for k in oracle}


def reference(ids, files):
    for f in files:
        for k, name, args, z in json.loads((STUDIES / f).read_text("utf8")):
            if "1/" + k in ids: yield "1/" + k, name, args, z


def published(ids, files):
    return {(k, dump(a)): dict(s="reject") if z == "invalid" else dict(s="ok", v=z) for k, _, a, z in reference(ids, files)}


def traced(ids):
    for line in (WORK / "traces/asked.jsonl").read_text("utf8").splitlines():
        k, origin, a = json.loads(line)
        if "1/" + k in ids: yield "1/" + k, "asked by " + origin, "earlier checks", a


def full(key, args, contract, note, wrapped=True):
    """Probes of a sample whose lists all hold a row. An empty list in the first sample leaves the shape of its rows untried."""
    args = json.loads(json.dumps(args)); assert contract[key].ok(args), args
    for name, p in probes(args, contract[key]): yield key, f"{name}, {note}", "probe", p
    if wrapped:
        for path, t, v in nodes(contract[key], args):
            if type(v) is str: yield key, "probe word in a list at " + ".".join(map(str, path)) + f", {note}", "probe", put(args, path, [v])


def standard(ids, files, contract, bases=1, wrapped=False):
    """Earlier cases first, then probes of the first valid earlier inputs of each rule."""
    base = {}
    for k, name, a, z in reference(ids, files):
        if z != "invalid": base.setdefault(k, []).append(a)
        yield k, name, "references", a
    yield from traced(ids)
    for k, xs in base.items():
        for a in xs[:bases]:
            for name, p in probes(a, contract[k]): yield k, name, "probe", p
        if wrapped:       # a word inside a list. Some languages turn it back into the word.
            for path, t, v in nodes(contract[k], xs[0]):
                if type(v) is str: yield k, "probe word in a list at " + ".".join(map(str, path)), "probe", put(xs[0], path, [v])


# Shared by the argument batches, whose rules live in studies/arguments.
N, SHARE, WHOLE, NAME, BIT = Real(-1e9, 1e9), Real(0, 1), Count(10**6), Name(), Bit()


def exact(x): return Q(x)
def avg(xs): xs = list(xs); return sum(map(Q, xs)) / len(xs) if xs else None
def less(a, b): return None if a is None or b is None else a - b
def num(x): return None if x is None else float(x)
def keyed(rows): inside(distinct([r[0] for r in rows])); return rows


def edges(names, ties, directed=False):
    """Set of ordered pairs. Repeats, self ties and strangers are outside the domain."""
    seen = set()
    for a, b, *_ in ties:
        inside(a != b and a in names and b in names and (a, b) not in seen)
        seen |= {(a, b)} if directed else {(a, b), (b, a)}
    return seen


def reach(names, e):
    """Distances by powers of the adjacency relation."""
    far, layer, k = {(a, a): 0 for a in names}, {(a, a) for a in names}, 0
    while layer:
        k += 1; layer = {(a, c) for a, b in layer for c in names if (b, c) in e and (a, c) not in far}
        far.update(dict.fromkeys(layer, k))
    return far


def clusters(names, e):
    e = {p for p in e if set(p) <= set(names)}; far = reach(names, e)
    return sorted({tuple(sorted(b for b in names if (a, b) in far)) for a in names})


def standardized(rows):
    """Rows (stratum, first or second group, outcome). Weighted gap from exact totals."""
    rows = [(s, int(g), Q(y)) for s, g, y in rows]
    pick = lambda g, z=None: [y for s, h, y in rows if h == g and (z is None or s == z[0])]
    both = [z for z in dict.fromkeys(s for s, _, _ in rows) if pick(0, [z]) and pick(1, [z])]
    size = {z: sum(s == z for s, _, _ in rows) for z in both}
    return dict(raw=num(less(avg(pick(0)), avg(pick(1)))),
                adjusted=num(sum(size[z] * (avg(pick(0, [z])) - avg(pick(1, [z]))) for z in both) / sum(size.values())) if both else None, strata=len(both))


def apart_jointly(rows, names):
    """Rows (factors, outcome), factors 0 or 1."""
    return {k: standardized([(tuple(f[:i]) + tuple(f[i + 1:]), 1 - f[i], y) for f, y in rows]) for i, k in enumerate(names)}


WIDE = ["\uff61", "\U0001f600"]      # this order by code point, the reverse by UTF-16 unit
