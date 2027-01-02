"""Direct links available for the two batches with no embedded published() answers."""
from collections import Counter
from contextlib import closing
from fractions import Fraction
import json
import runpy
import sqlite3

from paths import INPUT
from registry import require

SOCIAL = INPUT / "references/social-capital"


def rounding(rows):
    counts = Counter()
    for r in rows:
        raw = json.loads(r["raw"], parse_float=Fraction)
        if not raw or raw[0] != "R13.adjusted":
            continue
        a = raw[1]
        if not (type(a) is list and len(a) == 2 and
                all(type(n) in (int, Fraction) and 0 <= n <= 1 for n in a) and a[1]<1):
            require(r["want"] == {"s":"reject"}, r["n"])
            counts["reject"] += 1
            continue
        x, c = map(Fraction, a)
        v = 100*(x-c)/(1-c)
        lo, rem = divmod(v*10**6, 1)
        counts["ties" if rem*2 == 1 else "other"] += 1
        rounded = Fraction(lo + (rem*2 >= 1), 10**6)
        require(r["want"] == {"s":"ok", "v":{"pct":float(v), "rounded":float(rounded)}}, r["n"])
    require(counts == {"reject":17, "ties":74, "other":183}, counts)
    print("R13.adjusted, exact decimal inputs, signed ties toward +infinity:", dict(counts))


def targets22(rows):
    rounding(rows)
    result = runpy.run_path(str(SOCIAL/"studies/calculations/relations/check.py"))["worldview"]()
    ex = result["example"]
    # Only the fields directly present in the published calculation. The last
    # row reports a rounded bound, the first two report unrounded percentages.
    targets = {(0.66,0.526): ("pct", ex["adjusted_agreement_pct"]),
               (0.67,0.526): ("pct", ex["from_33_pct_changed"]),
               (0.665,0.5255): ("rounded", result["max_adjusted_pct"])}
    for r in rows:
        if r["src"] == "references":
            op, a = json.loads(r["raw"])
            if op == "R13.adjusted":
                key, answer = targets.pop(tuple(a))
                yield r, r["want"]["v"][key], float(answer)
    require(not targets, "Missing R13 links")


def targets23(rows):
    with closing(sqlite3.connect(":memory:")) as db:
        facts = {(k,x):v for k,x,v in db.execute((SOCIAL/"compare.sql").read_text("utf8"))}
    measures = runpy.run_path(str(SOCIAL/"exposure.py"))["measures"]
    world = runpy.run_path(str(SOCIAL/"twins.py"))["world"]

    def exposure(args):
        return dict(zip(("p","e","twice_p","bias"), measures(*args), strict=True))

    for r in rows:
        if r["src"] != "references":
            continue
        op, a = json.loads(r["raw"])
        if op == "role":
            val = facts["F15", "".join(s or "?" for s in a[0])]
        elif op == "tally":
            val = dict(Counter(v for (k,_), v in facts.items() if k=="F15"))
        elif op == "pairs":
            val = {k:v for (topic,k),v in facts.items() if topic=="F17"}
        elif op in ("choices","matrix"):
            val = {key:facts["R22","M."+key] for key in ("in","out")}
        elif op == "claims":
            val = [[k,v] for (topic,k),v in facts.items() if topic=="C23"]
        elif op == "measures":
            val = exposure(a)
        elif op == "table":
            val = [dict(scenario=k, **exposure(params)) for k,*params in sorted(a[0])]
        elif op == "story":
            val = world({"common_cause":lambda u,t:u, "influence":lambda u,t:t}[a[0]])
        elif op == "world":
            val = world(lambda u,t:a[0][u][t])
        else:
            raise ValueError(op)
        yield r, r["want"]["v"], val


def compare_sources(batch, rows, judge):
    if batch not in ("batch22","batch23"):
        return
    pairs = list((targets22 if batch=="batch22" else targets23)(rows))
    seen = set()
    for row,actual,expected in pairs:
        require(row["n"] not in seen and "look" not in row and row["want"]["s"]=="ok", row["n"])
        seen.add(row["n"])
        result = judge(dict(s="ok",v=expected),dict(s="ok",v=actual))
        require(result in ("same","near","kind"), f"{batch} source mismatch at {row['n']}: {result}")
    n = sum(r["src"]=="references" for r in rows)
    require((len(seen),n)==((3,173) if batch=="batch22" else (80,80)), "Source coverage changed")
    print(f"{batch}: supplemental source links {len(seen)}/{n} reference inputs,"
          f" {n-len(seen)} unmapped; scope: " +
          ("one field each" if batch=="batch22" else "whole outputs including re-encodings"))
