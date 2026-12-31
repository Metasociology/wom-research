"""The checks of the 39 studies as functions of their inputs.

The steps follow the original check.py files. New here are the inputs, their limits and the answers for empty groups."""
from collections import Counter
from fractions import Fraction as Q
from itertools import combinations, permutations, product
from math import cosh, exp, expm1, hypot, log, sqrt
from domain import bit, components, distances, graph, label, number, require, share, table, whole, written as w

OPS = {}


def op(name, *checks):
    """Registers a function and the test that each of its parameters has to pass."""
    def add(f):
        OPS[name] = f, checks
        return f
    return add


def many(check, low=0, high=10**9): return lambda x: isinstance(x, list) and low <= len(x) <= high and all(map(check, x))
def row(*checks): return lambda x: isinstance(x, list) and len(x) == len(checks) and all(c(v) for c, v in zip(checks, x))
def real(low, high): return lambda x: number(x, low, high)
def count(high, low=0): return lambda x: whole(x, high) and x >= low
def maybe(check): return lambda x: x is None or check(x)
def word(*words): return lambda x: isinstance(x, str) and x in words
def flag(x): return type(x) is bool
def names(x): return many(label)(x)
def unique(xs): return len(set(xs)) == len(xs)
def ratio(a, b): return float(Q(a) / Q(b)) if b else None
def mean(xs): return Q(sum(xs), len(xs)) if xs else None
def floats(xs): return [float(x) for x in xs]
tie = row(label, label)
small = real(-20, 20)


# F06
def risk(x): return 1 / (1 + exp(-x))


@op("F06.profile", real(-10, 10), real(-3, 3), real(0, 5), real(.001, .999), real(0, 4), count(6, 1))
def profile(intercept, slope, at, target, spread, waves):
    # The mean of two risks around x is the target at the root of a quadratic in the odds.
    b = (1 - 2 * target) * cosh(spread)
    root = hypot(b, 2 * sqrt((1 - target) * target))
    x = log(2 * target / (root + b) if b > 0 else (root - b) / (2 * (1 - target)))
    shift = lambda t: x + slope * (t - at)
    return {"center": x - slope * at - intercept, "rates": [50 * (risk(shift(t) - spread) + risk(shift(t) + spread)) for t in range(waves)], "middle": 100 * risk(shift(0))}


@op("F06.steps", many(whole, 1))
def steps(printed): return [(b - a) / 10 for a, b in zip(printed, printed[1:])]


# F02
@op("F02.recover", count(1000, 1), many(count(1000), 1, 6))
def recover(n, tenths):
    # Twice the distance between k/n and the printed share, in units of 1/(1000 n).
    apart = lambda k, t: abs(2000 * k - 2 * t * n)
    fits = [[k for k in range(n + 1) if apart(k, t) < n] for t in tenths]
    return {"fits": fits, "boundary": [[k for k in range(n + 1) if apart(k, t) == n] for t in tenths], "total": sum(f[0] for f in fits) if all(len(f) == 1 for f in fits) else None}


@op("F02.splits", row(*[count(40)] * 3), count(120))
def splits(freq, long):
    often, sometimes, rare = freq
    require(rare and often + sometimes)
    rows = [[a, b, long - a - b] for a in range(often + 1) for b in range(sometimes + 1) if 0 <= long - a - b <= rare]
    return {"count": len(rows), "total": sum(freq), "splits": rows, "gaps": floats(sorted({Q(r, rare) - Q(a + b, often + sometimes) for a, b, r in rows}))}


# F08
@op("F08.bounds", many(row(count(10**6, 2), real(0, 100)), 1, 6), real(0, 1000), real(0, 10), real(0, 1))
def bounds(targets, coef, half, step):
    require(coef > half and all(y > step for _, y in targets))
    coef, half, step = map(w, (coef, half, step))
    pairs = [[log((coef - half) / (w(y) + step)) / log(n), log((coef + half) / (w(y) - step)) / log(n)] for n, y in targets]
    return {"bounds": pairs, "low": max(a for a, _ in pairs), "high": min(b for _, b in pairs)}


@op("F08.curve", real(.01, 1000), real(.2, 3), many(count(10**6, 1), 1, 6))
def curve(coef, b, ns): return {"at": [coef * n**-b for n in ns], "cutoff": coef**(1 / b)}


@op("F08.deviations", real(.01, 1000), many(real(.2, 3), 1, 4), many(row(count(10**6, 1), real(0, 1000)), 1, 6))
def deviations(coef, powers, seen): return [[abs(coef * n**-b - v) for b in powers] for n, v in seen]


# F20
def rules(ka, ra, kb, rb): return ka and ra and kb and rb, (ka and kb) or (ra and rb), (ka or ra) and (kb or rb)


@op("F20.reports", row(*[maybe(flag)] * 4), flag)
def reports(known, nested):
    rows = [r for r in product(*([False, True] if v is None else [v] for v in known)) if not nested or (r[0] >= r[1] and r[2] >= r[3])]
    out = [rules(*r) for r in rows]
    return {"rows": rows, "outcomes": out, "counts": [sum(o[i] for o in out) for i in range(3)], "differ": [r for r, o in zip(rows, out) if o[1] != o[2]], "distinct": sorted(set(out))}


@op("F20.openings", names)
def openings(jobs): return len(set(jobs))


# F17
job = maybe(count(20))


def across(edges, jobs, areas): return sum(areas[i] == areas[j] and jobs[i] != jobs[j] for i, j in edges)
def people(edges, n): require(all(i < n and j < n and i != j for i, j in edges) and unique([frozenset(e) for e in edges]))


@op("F17.contacts", many(row(count(20), count(20))), many(job), many(job))
def contacts(edges, jobs, areas):
    require(len(jobs) == len(areas) and None not in jobs and None not in areas)
    people(edges, len(jobs))
    return across(edges, jobs, areas)


@op("F17.assignments", count(5, 1), many(row(count(20), count(20))), many(job, 0, 12), many(count(20), 0, 12))
def assignments(kinds, edges, jobs, areas):
    require(len(jobs) == len(areas))
    people(edges, len(jobs))
    blank = [i for i, v in enumerate(jobs) if v is None]
    require(len(blank) <= 4)
    counts = [across(edges, {**dict(enumerate(jobs)), **dict(zip(blank, fill))}, areas) for fill in product(range(kinds), repeat=len(blank))]
    return {"counts": counts, "distinct": sorted(set(counts))}


# F10
rates_row = many(row(whole, count(10**6, 1)), 1, 20)


@op("F10.rates", rates_row, rates_row)
def rates(rows, base):
    require(len(rows) == len(base) and all(a <= n for a, n in rows + base))
    aggregate = lambda r, weights: sum(n * Q(a, b) for (a, b), (_, n) in zip(r, weights)) / sum(n for _, n in weights)
    return {"overall": float(aggregate(rows, rows)), "standardized": float(aggregate(rows, base)), "change": float(aggregate(rows, base) - aggregate(base, base)), "each": [a / b for a, b in rows]}


# F11
status = maybe(word("yes", "yes*", "no"))


@op("F11.joint", many(row(status, status)))
def joint(pairs):
    pairs = [p for p in pairs if None not in p]
    return {"both": len(pairs), "strict": sum(x == y == "yes" for x, y in pairs), "inclusive": sum(x != "no" and y != "no" for x, y in pairs)}


@op("F11.block", count(30), row(*[count(8)] * 3), row(*[count(8)] * 3), count(8))
def block(n, position, tied, k):
    require(k <= sum(position) and k <= sum(tied) and sum(position) + sum(tied) - k <= n)
    pairs = set()
    # Fill the four cells without a "no". The other jointly reported rows need a "no" on at least one side.
    for a in range(min(position[0], tied[0]) + 1):
        for b in range(min(position[0] - a, tied[1]) + 1):
            for c in range(min(position[1], tied[0] - a) + 1):
                for d in range(min(position[1] - c, tied[1] - b) + 1):
                    q = a + b + c + d
                    right = min(position[0] + position[1] - q, tied[2])
                    below = min(tied[0] + tied[1] - q, position[2])
                    if q <= k <= q + right + below + min(tied[2] - right, position[2] - below):
                        pairs.add((a, q))
    return sorted(pairs)


@op("F11.totals", many(many(row(count(20), count(20)), 1, 12), 0, 6))
def totals(blocks):
    found = {(0, 0)}
    for pairs in blocks: found = {(a + c, b + d) for a, b in found for c, d in pairs}
    return {"totals": sorted(found), "strict": sorted({s for s, _ in found}), "inclusive": sorted({q for _, q in found})}


# F15
@op("F15.open", names, many(tie))
def open_pairs(contacts, direct): return len(set(combinations(sorted(set(contacts)), 2)) - {tuple(sorted(p)) for p in direct})


@op("F15.followups", many(row(label, whole), 0, 5), many(row(whole, label), 0, 5), many(row(whole, label, label)))
def followups(requests, referrals, direct):
    require(unique([r[0] for r in requests]) and unique([r[1] for r in referrals]) and len(referrals) <= len(requests))
    counts = []
    for order in permutations(requests, len(referrals)):
        pairs = list(zip(order, referrals))
        if all(arrival < sent for (_, arrival), (sent, _) in pairs):
            counts.append(sum(any(t > sent and dest == p and topic == k for t, dest, topic in direct) for (k, _), (sent, p) in pairs))
    return sorted(counts)


# C01
@op("C01.ratio", *[real(0, 1e6)] * 3)
def ratio_bounds(coef, se, half):
    require(min(coef, se) > half)
    coef, se, half = map(w, (coef, se, half))
    return {"ratio": float(coef / se), "range": floats([(coef - half) / (se + half), (coef + half) / (se - half)])}


# C02
@op("C02.scores", many(tie, 1, 20), share, flag, many(label, 1, 8))
def scores(credits, alpha, repeat, asked):
    arcs = [tuple(c) for c in credits] if repeat else {tuple(c) for c in credits}
    actors = {p for c in credits for p in c}
    require(set(asked) <= actors)
    values = {a: Q(1) for a in actors}
    for _ in range(len(actors) + 1):
        updated = {v: 1 + w(alpha) * sum(values[later] for first, later in arcs if first == v) for v in actors}
        if updated == values and alpha: break
        values = updated
    left = set(actors)                                 # remove people with nobody below them until none is left
    while ends := {v for v in left if not any(a == v and b in left for a, b in arcs)}: left -= ends
    require(not left)
    return [float(values[a]) for a in asked]


@op("C02.odds", many(small, 0, 10), share)
def odds(changes, base):
    require(0 < base < 1)
    shift = float(sum(map(w, changes)))
    x = base / (1 - base) * exp(shift)
    return {"log_odds_change": shift, "odds_ratio": exp(shift), "new_pct": 100 * x / (1 + x)}


# C04
@op("C04.retention", whole, count(10**6, 1), small)
def retained(kept, n, coef):
    require(kept <= n)
    return {"calculated_pct": 100 * kept / n, "hazard_ratio": exp(coef)}


@op("C04.histories", count(40), many(count(40), 1, 7))
def histories(people, observed):
    states, final = {(people, 0)}, set()
    for wave, total in enumerate(observed, 1):
        upcoming = set()
        for never, once in states:
            many_ = people - never - once
            for new in range(min(never, total) + 1):
                for second in range(max(0, total - new - many_), min(once, total - new) + 1):
                    upcoming.add((never - new, once + new - second))
                    if wave == len(observed) and never == new: final.add((many_ + second, new))
        states = upcoming
    return sorted(final)


# C05
@op("C05.top", many(label, 1, 12), many(tie), names, count(12), flag)
def top(roster, ties, other, k, dense):
    graph(roster, ties, True)
    require(unique(other) and set(other) == set(roster))
    def first(arcs):
        counts = {v: sum(q == v for _, q in arcs) for v in roster}
        def rank(v):
            higher = [n for n in counts.values() if n > counts[v]]
            return 1 + len(set(higher) if dense else higher)
        return {v for v in roster if counts[v] and rank(v) <= k}
    new = dict(zip(roster, other))
    a, b = first(ties), first([(new[p], new[q]) for p, q in ties])
    return {"incoming": sorted((n for n in Counter(q for _, q in ties).values()), reverse=True), "first": sorted(a), "second": sorted(b), "both": sorted(a & b)}


@op("C05.between", many(label, 0, 7), many(tie))
def between(roster, ties):
    g = graph(roster, ties, True)
    d = {v: distances(g, v) for v in roster}
    # Numbers of shortest routes, one step at a time.
    n = {s: {s: 1} for s in roster}
    for s in roster:
        for v in sorted(d[s], key=d[s].get)[1:]: n[s][v] = sum(n[s][u] for u in d[s] if v in g[u] and d[s][u] == d[s][v] - 1)
    return [float(sum(Q(n[s][v] * n[v][t], n[s][t]) for s in roster for t in roster if len({s, t, v}) == 3 and t in d[s] and v in d[s] and t in d[v] and d[s][v] + d[v][t] == d[s][t])) for v in roster]


# C06
@op("C06.inflow", many(whole), whole, count(10**6, 1))
def inflow_bounds(reported, suppressed, threshold):
    require(all(n >= threshold for n in reported))
    n, total = len(reported), sum(reported)
    return {"origins_at_threshold": n, "origins_with_arrivals": [n, n + (suppressed if threshold > 1 else 0)], "students": [total, total + suppressed * (threshold - 1)]}


@op("C06.minimum", count(20000, 1), many(count(1000, 1), 1, 5))
def minimum(total, scales): return [next(n for n in range(total + 1) if -(-100 * n * s // total) >= s) for s in scales]


@op("C06.scores", many(row(label, label, whole)), whole, real(-1, 1), many(label, 0, 8), flag)
def paths_in(flows, threshold, beta, asked, incoming):
    require(all(a != b for a, b, _ in flows) and unique([(a, b) for a, b, _ in flows]))
    arcs = [(a, b) if incoming else (b, a) for a, b, n in flows if n >= threshold]
    return [float(sum(j == v for _, j in arcs) + w(beta) * sum(y == i and j == v for x, y in arcs for i, j in arcs)) for v in asked]


@op("C06.qualify", many(whole), whole)
def qualify(flows, threshold): return sum(n >= threshold for n in flows)


# C07
@op("C07.net", count(2**53 - 1), count(2**53 - 1))
def net_flow(arrivals, departures): return arrivals - departures


# C09
@op("C09.gaps", many(row(number, number), 1, 20), real(0, 100))
def gaps(pairs, half):
    d = [w(a) - w(b) for a, b in pairs]
    return {"differences": floats(d), "minimum_first": float(d[0] - 2 * w(half))}


@op("C09.partial", real(-1e6, 1e6), real(1e-3, 1e6), count(10**6, 3))
def partial(b, se, n):
    t = b / se
    return t / sqrt(t * t + n - 2)


# C23
@op("C23.sizes", row(count(10**6, 1), count(10**6, 1)), whole)
def sizes(first, later): return {"printed_gap": max(first) - min(first), "size_ratios": [later / n for n in first], "possible_overlap": [0, min(*first, later)]}


@op("C23.rate", whole, whole)
def rate(acts, chances):
    require(acts <= chances)
    return acts / chances if chances else None


# C10
@op("C10.contrast", number, real(.001, 100), number, real(.001, 100), real(.01, 100), many(real(-1, 1), 0, 10))
def contrast(a, s, b, t, z, correlations):
    effect, s, t, z = w(a) - w(b), w(s), w(t), w(z)
    variances = [s * s + t * t - 2 * w(r) * s * t for r in correlations]
    return {"difference": float(effect), "absolute_z": [abs(float(effect)) / sqrt(v) if v else None for v in variances], "critical_rho": float((s * s + t * t - (effect / z)**2) / (2 * s * t))}


# C12
@op("C12.reverse", many(real(-1e6, 100), 1, 20))
def reversed_change(reductions):
    require(all(x < 100 for x in reductions))
    return {"remaining": [float(100 - w(x)) for x in reductions], "reversed": [float(100 * w(x) / (100 - w(x))) for x in reductions]}


# C16
@op("C16.bounds", many(number, 1, 10), number, real(0, 1e6), real(0, 1e6))
def sum_bounds(terms, reference, a, b):
    change, a, b = sum(map(w, terms)), w(a), w(b)
    lo, hi = abs(a - b), a + b
    return {"change": float(change), "reference_contrast": float(w(reference) + change), "se": [float(lo), float(hi)], "cap": float(abs(change) / lo) if lo else None}


@op("C16.overlap", whole, count(3 * 10**6), whole)
def overlap(n, three, last):
    third = three - 2 * n
    require(0 <= third <= n and last <= n)
    return [[x, third - x, last - x] for x in (min(third, last), max(0, third + last - n))]


# C15
@op("C15.roles", many(row(word("child", "association"), word("monthly", "fortnightly"))))
def roles(contacts):
    often = {"monthly": 1, "fortnightly": 2}
    return len({role for role, interval in contacts if often[interval] >= {"child": 2, "association": 1}[role]})


@op("C15.curves", count(100), count(10), count(30, 1), count(30), many(count(50), 0, 8))
def curves(a, step, last, at, times):
    require(at < last)
    out = []
    for t in times:
        y = [a * d - d * d + step * t * d for d in range(last + 1)]
        out.append([[i for i, v in enumerate(y) if v == max(y)], y[at + 1] - y[at]])
    return out


# C11
@op("C11.means", many(many(count(100), 1, 30), 1, 20), count(30))
def means(responses, least):
    require(all(len(r) >= least for r in responses))
    return [float(sum(Q(sum(r), len(r)) for r in responses) / len(responses)), sum(map(sum, responses)) / sum(map(len, responses))]


@op("C11.values", many(small, 0, 10), small)
def values(cuts, shift): return [exp(w(shift) - w(c)) for c in cuts]


@op("C11.interval", real(0, 1000), real(0, 100), small, real(0, 10))
def interval(p, hp, b, hb):
    require(p > hp)
    return [log(w(p) - w(hp)) - b - hb, log(w(p) + w(hp)) - b + hb]


# F12
@op("F12.gaps", many(row(count(1000), flag, maybe(word("low", "high")))), flag)
def route_gaps(jobs, mixed):
    formal = mean([p for p, f, h in jobs if f and h is None])
    helped = [(p, h) for p, f, h in jobs if h is not None and (mixed or not f)]
    every, low, high = (mean([p for p, h in helped if h in kinds]) for kinds in (("low", "high"), ("low",), ("high",)))
    minus = lambda a, b: None if a is None or b is None else float(a - b)
    return {"route": minus(every, formal), "helper": minus(high, low)}


# R05
def matches(k, n, printed, unit=100): return (2 * unit * k + n) // (2 * n) == printed      # half up


@op("R05.tables", count(400, 2), *[count(100)] * 4, count(400))
def tables(n, helped, strong_helped, strong_rate, other_rate, asked):
    found = []
    for strong in range(1, n):
        rest = n - strong
        first, second = ([k for k in range(m + 1) if matches(k, m, r)] for m, r in ((strong, strong_rate), (rest, other_rate)))
        found += [[strong, a, b] for a in first for b in second if a + b and matches(a + b, n, helped) and matches(a, a + b, strong_helped)]
    sizes = [r[0] for r in found]
    return {"candidates": found, "count": len(found), "low": min(sizes, default=None), "high": max(sizes, default=None), "asked": sizes.count(asked)}


@op("R05.sum", many(whole))
def role_sum(counts): return sum(counts)


# R07
@op("R07.status", *[whole] * 4)
def state(talk, through, first, last):
    require(talk < first <= last)
    return "conflict" if last <= through else "unknown" if first <= through else "compatible"


@op("R07.flows", many(row(*[label] * 4)), names, label, label)
def resource_flows(events, resources, sender, recipient): return sum(action == "transfer" and resource in resources and (source, target) == (sender, recipient) for action, resource, source, target in events)


# R08
@op("R08.losses", count(4, 2), many(count(7)), many(count(7)))
def losses_of_ties(g, old_within, old_cross):
    left, right = range(g), range(g, 2 * g)
    free = lambda group: [p for p in permutations(group) if all(i != j for i, j in zip(group, p))]
    within = [a + b for a, b in product(free(left), free(right))]
    cross = [a + b for a, b in product(permutations(right), permutations(left))]
    require(tuple(old_within) in within and tuple(old_cross) in cross)
    lost = lambda old, nets: Counter(sum(x != y for x, y in zip(old, p)) for p in nets)
    a, b = lost(old_within, within), lost(old_cross, cross)      # the two kinds of tie change independently
    return {f"{i},{j}": a[i] * b[j] for i in sorted(a) for j in sorted(b)}


@op("R08.counts", count(3000, 1), *[count(1000)] * 3)
def counts(n, *rates):
    a, b, c = ([x for x in range(n + 1) if matches(x, n, r, 1000)] for r in rates)
    return [[x, y, n - x - y] for x in a for y in b if n - x - y in c]


# R13
@op("R13.adjusted", share, share)
def adjusted_agreement(observed, chance):
    require(chance < 1)
    x = 100 * (w(observed) - w(chance)) / (1 - w(chance))
    return {"pct": float(x), "rounded": float(Q((2 * 10**6 * x + 1) // 2, 10**6))}


@op("R13.mass", share, share, share, real(-1, 1))
def mass(p1, chance, observed, adjusted):
    p1, chance, observed, adjusted = map(w, (p1, chance, observed, adjusted))
    require(p1 != Q(1, 2))
    p2 = (chance - (1 - p1)) / (2 * p1 - 1)
    def transition(agreement):
        both = (agreement - 1 + p1 + p2) / 2
        cells = [both, p1 - both, p2 - both, agreement - both]
        require(min(cells) >= 0)
        return [100000 * x for x in cells]
    a, b = transition(observed), transition(chance + adjusted * (1 - chance))
    return {"p2": float(p2), "tables": [floats(a), floats(b)], "shifted": float(sum(abs(x - y) for x, y in zip(a, b)) / 2)}


@op("R13.marks", many(many(bit)))
def marks(rows): return {"rows": [sum(r) for r in rows], "total": sum(map(sum, rows))}


@op("R13.change", small)
def change(b): return 100 * expm1(b)


# R22
sign = row(*[word("+", "-", "ns", "?")] * 2)


@op("R22.compare", many(sign), many(sign))
def compare_directions(printed, prose):
    require(len(printed) == len(prose))
    flipped, checks = {"+": "-", "-": "+", "ns": "ns", "?": "?"}, []
    for reverse, invert in product((False, True), repeat=2):
        found = Counter()
        for pair, target in zip(printed, prose):
            for x, y in zip(pair[::-1] if reverse else pair, target):
                x = flipped[x] if invert else x
                if y != "?": found["unknown" if x == "?" else "match" if x == y else "conflict"] += 1
        checks.append([found[k] for k in ("match", "conflict", "unknown")])
    return checks


# R03
@op("R03.weights", many(share, 1, 6), many(share), count(3), many(share, 1, 10))
def densities(levels, known, missing, other):
    require(len(known) + missing)
    b = mean([w(x) for x in other])
    a = [mean([w(x) for x in (*known, *guess)]) for guess in product(levels, repeat=missing)]
    return {"range": [float(min(a)), float(max(a))], "counts": [sum((v > b) - (v < b) == s for v in a) for s in (-1, 0, 1)], "other": float(b)}


@op("R03.variance", many(count(1000), 2, 50))
def variances(ages):
    n = len(ages)
    ss = Q(n * sum(x * x for x in ages) - sum(ages)**2, n)
    pair = [float(ss / n), float(ss / (n - 1))]
    return {"variances": pair, "sd": [int(sqrt(v) * 1000 + .5) / 1000 for v in pair]}


# R23
way = word("higher", "lower")


@op("R23.compare", many(maybe(row(way, way))), many(word("higher", "lower", "unclear")))
def leadership(reported, codes):
    require(len(reported) == len(codes))
    signs = [None if r is None else "higher" if r[0] == r[1] else "lower" for r in reported]
    return [None if s is None else s == code for s, code in zip(signs, codes)]


@op("R23.tally", many(many(tie)), label)
def tally(waves, person):
    require(all(a != b for wave in waves for a, b in wave) and all(unique(list(map(tuple, wave))) for wave in waves))
    incoming = [a for wave in waves for a, b in wave if b == person]
    outgoing = [b for wave in waves for a, b in wave if a == person]
    return [len(incoming), len(outgoing), len(set(incoming)), len(set(outgoing))]


# R24
@op("R24.friend", maybe(count(6, 1)))
def friend(value): return None if value is None else value >= 4


@op("R24.contrast", number, number, real(0, 1e6), real(0, 1e6))
def ego_alter(ego, alter, a, b):
    delta, a, b = w(ego) - w(alter), w(a), w(b)
    lo, hi = abs(a - b), a + b
    return {"egoMinusAlter": float(delta), "se": [float(lo), float(hi)], "absRatio": [ratio(abs(delta), hi), ratio(abs(delta), lo)]}


# R25
@op("R25.turnover", count(10**6, 1), *[whole] * 3)
def turnover(total, complete, same_size, changed_same):
    require(changed_same <= same_size <= complete <= total)
    stable = same_size - changed_same
    changed, missing = complete - stable, total - complete
    pct = lambda a, b: 100 * a / b if b else None
    return {"sameNames": stable, "differentSize": complete - same_size, "changed": changed, "sameSizePct": pct(changed_same, same_size), "completePct": pct(changed, complete),
            "missing": missing, "allPctIfMissingBinary": [pct(changed, total), pct(changed + missing, total)]}


@op("R25.lists", count(12), count(12))
def lists(k, pool):
    require(k <= pool)
    overlaps = Counter(len(set(range(k)).intersection(names)) for names in combinations(range(pool), k))
    return [overlaps[i] for i in range(k + 1)]


# R26
@op("R26.capped", many(whole, 2, 20), real(0, 100))
def capped(counts, weighted):
    people = sum(counts)
    crude = Q(100 * counts[-1], people) if people else None
    return {"people": people, "nominations": sum(i * n for i, n in enumerate(counts)), "unweightedPct": None if crude is None else float(crude), "weightedMinusUnweightedPp": None if crude is None else float(w(weighted) - crude)}


@op("R26.changes", many(label, 0, 7), names, names, maybe(flag), maybe(flag))
def changes(universe, before, after, more_before, more_after):
    require(unique(universe) and unique(before) and unique(after) and {*before, *after} <= set(universe))
    def possible(shown, more):
        hidden = [p for p in universe if p not in shown]
        return [{*shown, *extra} for n in range(len(hidden) + 1) for extra in combinations(hidden, n) if more is None or (n > 0) == more]
    return sorted({len(x ^ y) for x, y in product(possible(before, more_before), possible(after, more_after))})


# F04, R28, R29, R30
@op("F04.unions", count(1000), count(1000))
def union_sizes(a, b): return [a + b - shared for shared in range(min(a, b), -1, -1)]


@op("R28.paths", count(4, 1))
def event_paths(n):
    paths = []
    for order in permutations(range(n)):
        now = [0] * n
        path = [now.copy()]
        for event in order:
            now[event] = 1
            path.append(now.copy())
        paths.append(path)
    return paths


@op("R29.concentration", many(real(0, 1e9), 2, 30))
def concentration(incomes):
    if not any(incomes): return None
    v = [w(x) for x in incomes]
    shares = [mean([x / (x + y) for j, y in enumerate(v) if i != j and x + y]) for i, x in enumerate(v)]
    return float(mean([(s - Q(1, 2))**2 for s in shares]))


@op("R30.losses", many(number, 0, 50))
def losses(errors): return [float(sum(abs(w(e)) for e in errors)), float(sum(w(e)**2 for e in errors))]


# R31 with X03, R15, R32
@op("R31_X03.increment", share, share, row(*[flag] * 4))
def increment(reduced, full, comparable):
    require(all(comparable) and reduced <= full)
    return float(w(full) - w(reduced))


@op("R15.times", many(many(small, 1, 10), 0, 10))
def times(terms): return [exp(sum(map(w, t))) for t in terms]


@op("R15.months", small, real(-1, 1), real(0, 80), many(row(real(-.05, .05), count(10**6, 1)), 1, 6))
def months(cut, slope, age, ways):
    terms = [w(c) * w(age)**2 / scale for c, scale in ways]
    return {"ageTerm": floats(terms), "months": [exp(w(cut) + w(slope) * w(age) + t) for t in terms]}


@op("R32.risk", real(0, 100), share)
def apply_rr(rr, base):
    rr, base = w(rr), w(base)
    require(rr > 0 and base > 0 and rr * base <= 1)
    return [float(100 * rr * base), float(100 * (rr - 1) * base)]


@op("R32.range", many(row(number, number, number), 1, 20))
def ranges(rows):
    require(all(lo <= hi for _, lo, hi in rows))
    return [[float(w(lo) - w(figure)), float(w(hi) - w(figure))] for figure, lo, hi in rows]


GROUPS = {"foundations": "F06 F02 F08 F20 F17 F10 F11", "applications": "F15 C01 C02 C04 C05 C06 C07", "health": "C09 C23 C10 C12 C16 C15 C11", "relations": "F12 R05 R07 R08 R13 R22 R03",
          "bridges": "R23 R24 R25 R26", "comparisons": "F04 R28 R29 R30", "corrections": "R31_X03 R15 R32"}


def plain(x):
    """3.0 where a whole number is asked for counts as 3."""
    if isinstance(x, list): return [plain(v) for v in x]
    return int(x) if type(x) is float and x == int(x) else x


def group(studies):
    def answer(name, inputs):
        require(isinstance(name, str) and name in OPS and name.split(".")[0] in studies)
        f, checks = OPS[name]
        require(row(*checks)(inputs))
        return f(*plain(inputs))
    return answer


RULES = {"extra." + g: group(ids.split()) for g, ids in GROUPS.items()}
