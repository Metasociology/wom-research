"""Three synthetic examples. All comparisons condition on the indicated denominator."""
from collections import Counter
from fractions import Fraction as Q
from math import comb
import json
from pathlib import Path

if not __debug__:
    raise RuntimeError("Run without -O")


def acceptance(x):
    if type(x) is not int or not 6 <= x <= 16:
        raise ValueError("expected a feasible integer count")
    return Q(6, x) - Q(4, 20 - x)


def compare(pairs, noticed):
    if len(pairs) != 50 or len(noticed) != 50 or any(type(i) is not bool for i in noticed):
        raise ValueError("expected 50 pairs and 50 Boolean flags")
    if sum(noticed) != 25:
        raise ValueError("expected 25 instances")
    if any(type(v) is not int or not 1 <= v <= 5 for pair in pairs for v in pair):
        raise ValueError("scores must be integers between 1 and 5")
    return Q(sum((a-b) * (1 if flag else -1)
                 for (a, b), flag in zip(pairs, noticed)), 25)


def main():
    a = [acceptance(i) for i in range(6, 17)]
    assert sum(v > 0 for v in a) == 6 and a.count(0) == 1 and sum(v < 0 for v in a) == 4
    assert Q(6, 10) - Q(4, 10) == Q(1, 5)
    pairs = [(5, 1), (1, 3)] + [(3, 3)] * 48
    gaps = [x-y for x, y in pairs]
    b = [Q(sum(gaps)-v, 49) for v in gaps]
    assert Counter(b) == {Q(-2, 49): 1, Q(4, 49): 1, Q(2, 49): 48}
    c, total = [], 0
    for first, second in [(False, False), (False, True), (True, False), (True, True)]:
        remaining = 25 - first - second
        total += comb(48, remaining)
        flags = [first, second] + [True] * remaining + [False] * (48 - remaining)
        c.append(compare(pairs, flags))
    assert total == comb(50, 25) == 126410606437752
    for fn, args in [(acceptance, (5,)), (acceptance, (17,)), (acceptance, (10.0,)),
                     (compare, (pairs, [False]*50)), (compare, (pairs, ["0"]*50)),
                     (compare, ([(6, 1)] + pairs[1:], flags))]:
        try:
            fn(*args)
        except ValueError:
            continue
        raise AssertionError("invalid input accepted")
    table = {"PV-A": [acceptance(i) for i in (10, 12, 14)],
             "PV-B": [Q(sum(gaps), 50)] + b[:3],
             "PV-C": c + [total]}
    data = json.loads(Path(__file__).with_name("claims.json").read_text(encoding="utf8"))
    assert len(data["claims"]) == 3
    assert {r["id"]: r["expected"] for r in data["claims"]} == {
        k: list(map(str, v)) for k, v in table.items()}
    for k, v in table.items():
        print(k, *v)


if __name__ == "__main__":
    main()
