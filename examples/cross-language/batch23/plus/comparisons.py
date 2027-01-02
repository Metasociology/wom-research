# SPDX-License-Identifier: Apache-2.0
"""The checks of compare.py, exposure.py and twins.py as functions of their inputs.

The steps follow the originals. New here are the inputs, their limits and the answers for empty lists."""
from collections import Counter
from fractions import Fraction
from itertools import product
from statistics import mean
from domain import bit, label, number, require, share, table, whole

LARGEST = 2**53 - 1
PATTERNS = {"000": "coordinator", "001": "representative", "010": "itinerant", "011": "gatekeeper", "012": "liaison"}


def group(x): return x is None or label(x)
def large(x): return whole(x, LARGEST)


def classify(groups):
    require(isinstance(groups, list) and len(groups) == 3 and all(map(group, groups)))
    if None in groups:
        return "unknown"
    labels = {}
    return PATTERNS["".join(str(labels.setdefault(x, len(labels))) for x in groups)]


def tally(labels):
    require(isinstance(labels, list) and len(labels) <= 8 and all(map(group, labels)) and len(set(labels)) == len(labels))
    return dict.fromkeys([*PATTERNS.values(), "unknown"], 0) | Counter(classify(list(t)) for t in product(labels, repeat=3))


def shares(pairs):
    for pair in table(pairs, 2):
        require(all(map(label, (x for person in table(pair, 2) for x in person))))
    same, other = [a[0] == b[0] for a, b in pairs], [a[1] != b[1] for a, b in pairs]
    part = lambda xs: sum(xs) / len(xs) if xs else None
    return {"same_area": part(same), "different_job": part(other), "both": part([x and y for x, y in zip(same, other)])}


def received(m, who):
    """Rows name people, columns receive nominations."""
    require(isinstance(m, list) and 1 <= len(m) <= 30 and whole(who, len(m) - 1))
    table(m, len(m))
    require(all(bit(x) and not (i == j and x) for i, r in enumerate(m) for j, x in enumerate(r)))
    return {"in": int(sum(r[int(who)] for r in m)), "out": int(sum(m[int(who)]))}


def choices(names, ties, who):
    require(isinstance(names, list) and all(map(label, names)) and len(set(names)) == len(names) and label(who) and who in names)
    seen = set()
    for a, b in table(ties, 2):
        require(label(a) and label(b) and a != b and a in names and b in names and (a, b) not in seen)
        seen.add((a, b))
    return {"in": sum(b == who for _, b in seen), "out": sum(a == who for a, _ in seen)}


def claims(rows):
    seen, by = set(), {}
    for place, claim, n in table(rows, 3):
        require(label(place) and label(claim) and large(n) and (place, claim) not in seen)
        seen.add((place, claim))
        by.setdefault(claim, []).append(int(n))
    return [[c, max(v) - min(v)] for c, v in sorted(by.items()) if len(set(v)) > 1]


def measures(members, high_members, friends, high_friends):
    # The focal low-SES member counts toward the group but cannot be a friend.
    counts = members, high_members, friends, high_friends
    require(all(map(large, counts)))
    members, high_members, friends, high_friends = map(int, counts)
    require(high_friends <= high_members and 0 <= friends - high_friends <= members - high_members - 1)
    p = high_friends / friends if friends else None
    e = high_members / members
    return {"p": p, "e": e, "twice_p": 2 * p if friends else None, "bias": 1 - p / e if friends and e > 0 else None}


def scenarios(rows):
    return [{"scenario": r[0], **measures(*r[1:])} for r in sorted(table(rows, 5, True), key=lambda r: r[0])]


def world(second_day):
    # Each invitation state has probability 1/2. Fixing A leaves U unchanged.
    invitations = (0, 1)
    observed = [[u, second_day(u, u)] for u in invitations]
    absent, present = ([second_day(u, a) for u in invitations] for a in (0, 1))
    return {"observed_AB": observed, "B_rate_if_A_0": float(mean(absent)), "B_rate_if_A_1": float(mean(present)),
            "difference": float(mean(Fraction(b) - Fraction(a) for a, b in zip(absent, present)))}


def rule(rates):
    """rates[u][a] is second-day attendance for the invitation u and first-day attendance a."""
    require(all(map(share, (x for r in table(rates, 2) for x in r))) and len(rates) == 2)
    return world(lambda u, a: float(rates[u][a]))


def story(name):
    rules = {"common_cause": lambda u, a: u, "influence": lambda u, a: a}
    require(label(name) and name in rules)
    return world(rules[name])


OPS = {"compare": {"role": (classify, 1), "tally": (tally, 1), "pairs": (shares, 1), "matrix": (received, 2), "choices": (choices, 3), "claims": (claims, 1)},
       "exposure": {"measures": (measures, 4), "table": (scenarios, 1)}, "twins": {"story": (story, 1), "world": (rule, 1)}}


def among(ops):
    def answer(name, inputs):
        require(label(name) and name in ops and isinstance(inputs, list) and len(inputs) == ops[name][1])
        return ops[name][0](*inputs)
    return answer


RULES = {k: among(v) for k, v in OPS.items()}
