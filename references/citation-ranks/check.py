"""Reconstruct 12 synthetic panels and verify independent two-year witnesses."""
from collections import Counter
from pathlib import Path
import hashlib
import json
import math

from panels import numbers, spread, measure
from extrema import modes, values, assign, status, check_tiny, necessary

if not __debug__:
    raise RuntimeError("Run without -O")
HERE = Path(__file__).resolve().parent


def read(name):
    return json.loads((HERE / name).read_text("utf8"))


def panels(row):
    n, journals, d, k, totals = (row[x] for x in ("n", "journals", "D", "K", "totals"))
    assert d == [(2*n*p + 100)//200 for p in (1, 2, 5, 10, 20)]
    shares = []
    for intersections in k:
        for m, size in zip(intersections, d, strict=True):
            # Round half up and use the smallest compatible intersection.
            p = (2000*m+size)//(2*size)
            assert m == ((2*p-1)*size+1999)//2000
            shares.append(str(p))
    assert len(shares) == 30
    assert hashlib.sha256(",".join(shares).encode()).hexdigest() == row["shares_sha256"]
    pop = n, journals, d, k, 2*k[0][-1]-d[-1], totals
    for variant in range(6):
        world = numbers(pop, variant % 3)
        if variant >= 3:
            world = spread(pop, world)
        report = measure(pop, world, variant % 3)
        assert report["margin"] == 2*report["K"]-report["E"]
        assert report["margin"] == [pop[4], 0, -1][variant % 3]
        yield world[1]


def witness(cells, x, y):
    a, b = Counter(), Counter()
    for r, s, m in cells:
        if not all(type(t) is int for t in (r, s, m)) or m <= 0 or not 0 <= r <= s:
            raise ValueError("invalid pair or count")
        a[r] += m
        b[s] += m
    if a != x or b != y:
        raise ValueError("changed margins")


def main():
    source = read("inputs.json")
    proofs = read("pairs.json")
    seen = set()
    excluded = [{mode: [0, 0] for mode in modes} for _ in range(2)]
    reached = [0, 0]
    low_cases = []
    for group, row in enumerate(source["panels"]):
        assert [row["n"], row["journals"]] == [[8715, 184], [2983, 79]][group]
        assert row["totals"][-1] == [95771, 25260][group]
        for j, series in enumerate(panels(row)):
            i = 6*group+j
            final = series[-1]
            y = Counter(final)
            for t, past in enumerate(series[:-1]):
                x = Counter(past)
                target = source["table1"][group][t]
                alt = source["prose2007"][group] if t == 1 else target
                lo, hi = (assign(x, y, high) for high in (False, True))
                for mode in modes:
                    u, a = values(x, mode)
                    v, b = values(y, mode)
                    var = a*b
                    assert var > 0
                    def dot(cells):
                        return sum(m*u[r]*v[s] for r, s, m in cells)
                    lower, upper = dot(lo), dot(hi)
                    if mode == "mid" and t == 0:
                        assert necessary(v, y, target) == [244, 92][group]
                    for q, p in enumerate((target, alt)):
                        below = status(upper, var, p) < 0
                        above = status(lower, var, p) > 0
                        excluded[q][mode][0] += below
                        excluded[q][mode][1] += above
                        if mode != "mid":
                            continue
                        fixed = sum(u[r]*v[s] for r, s in zip(past, final, strict=True))
                        assert status(fixed, var, p) != 0
                        if above and q == 0:
                            assert group == 1 and t == 1
                            low_cases.append(round(lower/math.sqrt(var), 12))
                        if below or above:
                            continue
                        key = f"{i}-{2006+t}-{p}"
                        witness(proofs[key], x, y)
                        assert status(dot(proofs[key]), var, p) == 0
                        seen.add(key)
                        reached[q] += 1
    assert sorted(low_cases) == sorted([0.723990995865, 0.723553827515])
    assert seen == set(proofs) and len(seen) == 46
    assert reached == [34, 36]
    for i, z in enumerate(excluded):
        assert list(z.values()) == [[36, 2-2*i], [48, 12], [12, 0], [12, 0]]
    assert (2000*37586+95771)//(2*95771) == 392
    for bad in ([[1, 0, 1]], [[0, 1, True]], [[0, 1, 2]]):
        try:
            witness(bad, Counter([0]), Counter([1]))
        except ValueError:
            continue
        raise AssertionError(bad)
    print("R-G +35/+7 0 -1 | R-F 0/72 | R-P", reached, "| R-B", excluded, "| tiny", check_tiny())


if __name__ == "__main__":
    main()
