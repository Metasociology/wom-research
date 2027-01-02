"""usage: python -I -B -X utf8 regression/sweep.py [cases] [seed] [language...]   (from examples/cross-language/)

Many random inputs for the two repaired rules, near one, near the edge -1e-12 and near the middle of the sixth place.
Every language answers all of them. The targets come from exact fractions of the numbers as written. Nothing is kept but the counts."""
import collections, concurrent.futures as cf, json, random, runpy, sys
from fractions import Fraction as Q
from math import nextafter
from pathlib import Path

WORK = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(WORK / "kit")]
import harness as H

sys.stdout.reconfigure(encoding="utf8")
H.LIMIT[0] = 900
N, SEED = (list(map(int, sys.argv[1:3])) + [2000, 1][len(sys.argv[1:3]):])[:2]; ONLY = sys.argv[3:]
W = lambda x: Q(repr(x))


def pathways(rng):
    kind = rng.randrange(4); sign = rng.choice((1, -1))
    if kind == 0: a = sign * (1 - rng.uniform(1, 10) * 10.0 ** -rng.randint(1, 16))
    elif kind == 1: a = sign * rng.random()
    else: a = round(sign * rng.random(), rng.randint(1, 15))
    a = max(-0.9999999999999999, min(0.9999999999999999, a)); b = rng.uniform(-1, 1); h = float(1 - W(a) ** 2)
    if kind == 3: b = rng.choice((1.0, -1.0)); c = float(W(a) * W(b)) + rng.choice((1, -1)) * rng.choice((1e-6, 1.0000000000000002e-6, 9.99999999999e-7, 1e-6 * rng.random() * 2))
    else: c = float(W(a) * W(b)) + rng.uniform(-1.02, 1.02) * (h * (1 - b * b)) ** .5
    return [a, max(-1.0, min(1.0, c)), max(-1.0, min(1.0, b))]


def shares(rng):
    kind = rng.randrange(4)
    if kind == 0: return [rng.random(), rng.random()]
    c = round(rng.random(), rng.randint(0, 6)) if kind < 3 else 1 - rng.uniform(1, 10) * 10.0 ** -rng.randint(1, 15)
    if not 0 <= c < 1: c = .5
    middle = (Q(rng.randint(-10**rng.randint(1, 8), 10**rng.randint(1, 8))) + Q(1, 2)) / 10**8      # x * 1e6 ends in a half
    o = float(W(c) + middle * (1 - W(c))); o = rng.choice((o, nextafter(o, 0), nextafter(o, 1)))
    return [o if 0 <= o <= 1 else c, c]


def main():
    if N < 1 or not set(ONLY) <= set(H.PLANS["batch05"]).intersection(H.PLANS["batch22"]):
        raise SystemExit("Specify a positive number of cases and valid language names")
    bad = 0
    for name, key, make, wrap in (("batch05", "1/C09.pathway", pathways, list), ("batch22", "1/extra.relations", shares, lambda a: ["R13.adjusted", a])):
        b = WORK / name; m = runpy.run_path(str(b / "cases.py")) if sys.path.insert(0, str(b)) is None else 0; sys.path.pop(0); sys.modules.pop("cases", None)
        rng = random.Random(SEED); rows = []
        for _ in range(N):
            raw = H.dump(wrap(make(rng)))
            try: want = dict(s="ok", v=m["ORACLE"][key](json.loads(raw)))
            except m["Outside"]: want = dict(s="reject")
            rows.append(dict(id=key, raw=raw, want=want))
        src = {k: f for k, f in H.sources(b).items() if k not in ("Python", "JavaScript") and (not ONLY or k in ONLY)}
        with cf.ThreadPoolExecutor(4) as pool: done = list(pool.map(lambda k: H.execute(k, src[k], H.request(rows), N, "sweep"), src))
        print(name, key, N, "inputs,", sum(r["want"]["s"] == "reject" for r in rows), "outside")
        for lang, got, _, sec in done:
            words = [H.judge(r["want"], g) for r, g in zip(rows, got)]; wrong = [i for i, w in enumerate(words) if w not in ("same", "kind", "near")]; bad += len(wrong)
            print(f"  {lang:12}", dict(collections.Counter(words)), f"{sec:.0f} s")
            for i in wrong[:3]: print("     ", rows[i]["raw"], H.dump(rows[i]["want"])[:150], H.dump(got[i])[:150])
    print("wrong answers", bad); sys.exit(bad > 0)


main()
