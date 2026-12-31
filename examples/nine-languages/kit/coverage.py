"""Which parts of each input contract has no case broken on its own? A list that is empty in the sample leaves its rows unprobed.
usage: python -B -X utf8 kit/coverage.py [batchNN ...]"""
import collections, json, runpy, sys
from pathlib import Path
KIT = Path(__file__).resolve().parent; WORK = KIT.parent; sys.path.insert(0, str(KIT))
import contract as C

def breaks(t, v, path=()):
    """The places where a value leaves its contract, with the way it does."""
    if t.ok(v): return []
    if isinstance(t, C.Opt): return breaks(t.t, v, path)
    kind = type(v).__name__
    if isinstance(t, C.Row) and type(v) is list:
        if len(v) != len(t.ts): return [(path, "length")]
        return [b for i, (s, x) in enumerate(zip(t.ts, v)) for b in breaks(s, x, path + (i,))]
    if isinstance(t, C.List) and type(v) is list:
        inner = [b for x in v for b in breaks(t.t, x, path + ("*",))]
        return inner or [(path, "length")]
    if isinstance(t, C.Rec) and type(v) is dict:
        if set(t.ts) - set(v) or (t.closed and set(v) - set(t.ts)): return [(path, "keys")]
        return [b for k, s in t.ts.items() for b in breaks(s, v[k], path + (k,))]
    return [(path, kind if not (kind in ("int", "float") and isinstance(t, (C.Count, C.Real))) else "range")]

def places(t, path=()):
    """What should be broken once: every value by a wrong type, every row by a wrong length."""
    if isinstance(t, C.Opt): return places(t.t, path)
    if t.ok(object()): return []      # a part that takes anything, because the operation itself answers null
    out = [(path, "type")] if path else []
    if isinstance(t, C.Row): out += [(path, "length")] + [p for i, s in enumerate(t.ts) for p in places(s, path + (i,))]
    elif isinstance(t, C.List): out += places(t.t, path + ("*",))
    elif isinstance(t, C.Rec): out += [(path, "keys")] + [p for k, s in t.ts.items() for p in places(s, path + (k,))]
    return out

def look(b):
    sys.path[:] = [p for p in sys.path if "batch" not in p]; sys.path.insert(0, str(b))
    for m in [m for m in sys.modules if m in ("cases",)]: del sys.modules[m]
    M = runpy.run_path(str(b / "cases.py")); table = M.get("FOR") or M["CONTRACT"]; seen = collections.defaultdict(set); unknown = collections.Counter()
    # Some operations answer null to a wrong value, so the wanted answer is not asked.
    for l in (b / "cases.jsonl").read_text("utf8").strip("\n").split("\n"):
        r = json.loads(l); a = json.loads(r["raw"]); key = r["id"]
        if "FOR" in M:
            if type(a) is not list or len(a) != 2 or type(a[0]) is not str or a[0] not in table: continue
            key, a = a
        if key not in table: unknown[key] += 1; continue
        w = breaks(table[key], a)
        if len(set(p for p, _ in w)) == 1: seen[key].add((w[0][0], w[0][1] if w[0][1] in ("length", "keys") else "type"))
    return {k: [p for p in places(t) if p not in seen[k]] for k, t in table.items() if hasattr(t, "ok")}, unknown

if __name__ == "__main__":
    for name in sys.argv[1:] or [f"batch{i:02d}" for i in range(1, 27)]:
        try: gaps, unknown = look(WORK / name)
        except Exception as e: print(name, "!!", type(e).__name__, e); continue
        for k, g in gaps.items():
            if g: print(name, k, "; ".join(".".join(map(str, p)) + " " + w for p, w in g))
        print(name, len(gaps), "contracts,", sum(map(bool, gaps.values())), "with gaps", dict(unknown) or "")
