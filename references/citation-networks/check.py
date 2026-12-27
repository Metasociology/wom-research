"""Replay N4.2 without downloading articles, using only Python's standard library."""
from fractions import Fraction as Q
from pathlib import Path
import json
from networks import graph_tests, time_tests

if not __debug__:
    raise RuntimeError("Checks require assertions. Run without -O.")


def cap(n, total, k):
    """Maximum sum of squares subject to at least k entries >= 10."""
    if not (0 <= k <= n and 10 * k <= total <= 273 * n):
        raise ValueError("infeasible count or citation sum")
    more = total - 10 * k
    # First fill the k large entries, then any remaining ones.
    if more >= 263 * k:
        whole, tail = divmod(more - 263 * k, 273)
        return (k + whole) * 273**2 + tail**2
    full, tail = divmod(more, 263)
    return full * 273**2 + (10 + tail)**2 + (k - full - 1) * 100


def check_bound():
    n = 3343
    denominators = [i for i in range(1164, n + 1)
                    if 14495 * i <= 20000 * 1164 < 14497 * i]
    assert denominators == [1606]
    sums = [s for s in range(273 * n + 1) if 989 * n <= 200 * s <= 991 * n]
    assert sums == list(range(16532, 16565))
    for s in sums:
        required = Q(s*s, n) + (n - 1) * Q(98895, 10000)**2
        assert cap(n, s, 1562) < required
    # Synthetic witness, using sample SD. It is not a reconstruction of observed counts.
    xs = [0]*1782 + [10]*1556 + [13, 172] + [273]*3
    assert len(xs) == n and sum(xs) in sums and min(xs) == 0 and max(xs) == 273
    var = (sum(x*x for x in xs) - Q(sum(xs)**2, n)) / (n-1)
    assert Q(98895, 10000)**2 <= var <= Q(98905, 10000)**2
    assert sum(x >= 10 for x in xs) == 1561 and 11*1606 > max(sums)
    for args in [(3, 19, 2), (2, 547, 0), (2, 40, 3)]:
        try:
            cap(*args)
        except ValueError:
            continue
        raise AssertionError(args)
    return [1606, 1561]


def main():
    data = json.loads(Path(__file__).with_name("claims.json").read_text(encoding="utf-8"))
    assert data["version"] == "N4.2"
    g = graph_tests()
    findings = {
        "N4-A": g["coordinatewise_max"],
        "N4-B": [g["eight_variants"][k] for k in ("1/2 | 1/2", "1/6 | 2/3", "1/18 | 5/6", "0 | 1")],
        "N4-T": [w["marker_for_H"] for w in time_tests()],
        "N4-D": check_bound(),
    }
    assert len(data["claims"]) == len(findings)
    assert {row["id"]: row["expected"] for row in data["claims"]} == findings
    for key, output in findings.items():
        print(key, *output)


if __name__ == "__main__":
    main()
