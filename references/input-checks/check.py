# SPDX-License-Identifier: Apache-2.0
"""Recheck synthetic inputs with the standard library. No external services or writes."""
from collections import Counter
from contextlib import closing
from itertools import product
import csv
import json
import math
from pathlib import Path
import random
import re
import runpy
import sqlite3

HERE = Path(__file__).resolve().parent
REF = HERE.parent

if not __debug__:
    raise RuntimeError("Run without optimization")


def read(p):
    return json.loads(p.read_text(encoding="utf-8"))


def ranks():
    folder = REF / "citation-ranks"
    settings = read(folder / "inputs.json")
    pairs = read(folder / "pairs.json")
    histories = read(folder / "histories.json")
    seen, records = set(), []

    def frequencies(data, column):
        counts = Counter()
        for cell in data:
            counts[cell[column]] += cell[2]
        return counts

    def centered(freq):
        # Doubled, centered midrank for each citation count.
        pos, n = 0, sum(freq.values())
        score = {}
        for value, count in sorted(freq.items()):
            score[value] = 2 * pos + count - n
            pos += count
        return score

    def add(mode, cells):
        assert all(0 <= i <= j and m > 0 for i, j, m in cells)
        assert frequencies(cells, 0) == left and frequencies(cells, 1) == right
        xy = sum(m * u[i] * v[j] for i, j, m in cells)
        xx = sum(m * u[i]**2 for i, _, m in cells)
        yy = sum(m * v[j]**2 for _, j, m in cells)
        assert xx * yy > 0 and min(table, prose) > 0
        scaled = (2000 * xy)**2

        def hit(p):
            return (xy > 0 and (2*p-1)**2 * xx * yy <= scaled
                    and scaled < (2*p+1)**2 * xx * yy)

        # Equality includes both targets, every triple and its order.
        key = (mode, table, prose, *(x for cell in cells for x in cell))
        records.append((key, hit(table), hit(prose)))

    for i, history in enumerate(histories):
        field = i // 6
        for year in range(6):
            table = settings["table1"][field][year]
            prose = settings["prose2007"][field] if year == 1 else table
            fixed = [(r[year], r[6], r[7]) for r in history]
            left, right = frequencies(fixed, 0), frequencies(fixed, 1)
            u, v = centered(left), centered(right)
            add("R-F", fixed)
            for target in sorted({table, prose}):
                label = f"{i}-{2006+year}-{target}"
                if label in pairs:
                    seen.add(label)
                    add("R-P", pairs[label])
                    assert records[-1][1:] == (target == table, target == prose)
    assert seen == set(pairs)
    return records


def rank_counts(records):
    results = {}
    for mode in ("R-F", "R-P"):
        sub = [r for r in records if r[0][0] == mode]
        unique = {r[0]: r for r in sub}
        assert len(unique) == len(set(sub))
        results[mode] = {}
        for unit, rows in (("calls", sub), ("distinct", list(unique.values()))):
            results[mode][unit] = dict(n=len(rows), table=sum(r[1] for r in rows),
                                       prose=sum(r[2] for r in rows))
    return results


def cut_cases():
    pool = [None, True, 1, 0, 1.5, -1, "", "worse", "WORSE", [], {}, [1], 780, 779]
    return product([779, 780, None, "780", [1], 780.0], pool, pool[:6]+[[]],
                   [True, None, []], pool+["same", "better"])


def prior_cut(months, limitation, insured, medicare, change):
    # Reproduce the earlier decision on this finite grid (revision ade6926b).
    if type(months) not in (int, float) or not 720 <= months < 840 or int(months) != months:
        return None
    if type(limitation) is not bool or (insured is False and medicare is True):
        return None
    return [months >= 780, limitation, insured if type(insured) is bool else None,
            medicare if type(medicare) is bool else None,
            {"worse": 0, "same": 1, "better": 2}.get(change)]


def cut_counts(old=prior_cut):
    current = runpy.run_path(str(REF / "health-networks/rules/c/rules.py"))["H25_cut"]
    counts = Counter()
    for args in cut_cases():
        counts["calls"] += 1
        result = current(*args)  # Any new exception fails the check.
        try:
            earlier = old(*args)
        except TypeError:
            assert type(args[-1]) in (dict, list)
            assert isinstance(result, list) and result[-1] is None
            counts["previous_type_errors"] += 1
        else:
            assert json.dumps(earlier) == json.dumps(result)
            counts["unchanged"] += 1
    return dict(counts, current_errors=0)


def equal(a, b):
    if isinstance(a, dict):
        a = list(a.values())
    if isinstance(b, dict):
        b = list(b.values())
    if isinstance(a, (tuple, list)) and isinstance(b, (tuple, list)):
        return len(a) == len(b) and all(equal(x, y) for x, y in zip(a, b))
    if isinstance(a, (int, float)) and isinstance(b, (int, float)):
        return math.isclose(a, b, rel_tol=0, abs_tol=1e-11)
    return a == b


def variant(args, rng):
    copy = json.loads(json.dumps(args))
    slots = []

    def visit(value):
        if type(value) not in (list, dict):
            return
        keys = range(len(value)) if type(value) is list else value
        for key in keys:
            item = value[key]
            if type(item) is int:  # Excludes booleans.
                slots.append((value, key))
            else:
                visit(item)

    visit(copy)
    if slots:
        obj, key = rng.choice(slots)
        obj[key] += rng.choice([-1, 1, 2, -3, 7])
    return copy, bool(slots)


def violation(key, args):
    """Identify the failed Python precondition for SQLite-only returns in this grid."""
    if key == "R13":
        return ["binary_" + label for wave in args for _, a, b in wave
                for label, v in (("action", a), ("report", b)) if v not in (0, 1)]
    if key == "C02":
        return ([label for label, v in zip(("peers", "writers"), args[3:5]) if v < 0]
                + ["years" for years, _ in args[1] if years < 0])
    if key == "C10":
        return ["threshold"] if args[1] < 0 else []
    if key == "C16":
        result = []
        for values in args[0]:
            if min(values[2:4]) < 0:
                result.append("symptoms")
            if min(values[4:6]) < 0:
                result.append("contact")
            if any(x < 1 or x > 4 for x in values[6:]):
                result.append("loneliness")
        return result
    return []


def network_counts():
    folder = REF / "social-capital/studies/claims"
    text = (HERE / "diagnostic.sql").read_text(encoding="utf-8")
    parts = re.split(r"^-- (\w+)\n", text, flags=re.M)
    sql = dict(zip(parts[1::2], parts[2::2], strict=True))
    rng, stats = random.Random(9), {}
    seen, mismatches, reasons = set(), set(), Counter()
    with closing(sqlite3.connect(":memory:")) as db:
        db.execute("PRAGMA query_only=ON")
        for name in ("theory", "networks", "health"):
            rules = runpy.run_path(str(folder / name / "rules.py"))["RULES"]
            for key, _, args, expected in read(folder / name / "cases.json"):
                c = stats.setdefault(key, Counter())

                def compare(a):
                    try:
                        left = rules[key](*a)
                    except ValueError:
                        left = "invalid"
                    (raw,), = db.execute(sql[key], {"a": json.dumps(a)})
                    right = raw if raw is None or raw == "invalid" else json.loads(raw)
                    return left, right

                py, sq = compare(args)
                assert equal(py, expected) and equal(sq, expected), key
                c["original_reject" if py == "invalid" else "original_value"] += 1
                for _ in range(150):
                    trial, changed = variant(args, rng)
                    identity = (key, json.dumps(trial, sort_keys=True))
                    seen.add(identity)
                    c["attempts"] += 1
                    c["no_integer"] += int(not changed)
                    py, sq = compare(trial)
                    if py == "invalid" and sq != "invalid":
                        c["sqlite_only"] += 1
                        mismatches.add(identity)
                        (reason,) = violation(key, trial)
                        reasons[key + "." + reason] += 1
                    elif sq == "invalid" and py != "invalid":
                        c["python_only"] += 1
                    elif py == "invalid":
                        c["both_reject"] += 1
                    else:
                        assert equal(py, sq), (key, py, sq)
                        c["both_value"] += 1
    assert len(stats) == len(sql) == 24 and set(stats) == set(sql)
    for key, c in stats.items():
        c["distinct"] = sum(r == key for r, _ in seen)
        c["distinct_sqlite_only"] = sum(r == key for r, _ in mismatches)
        assert c["attempts"] == c["both_value"] + c["both_reject"] + c["sqlite_only"] + c["python_only"]
    return stats, dict(sorted(reasons.items()))


def main():
    expected = read(HERE / "results.json")
    assert expected["ranks"] == rank_counts(ranks())
    assert expected["health"] == cut_counts()
    stats, reasons = network_counts()
    assert expected["violations"] == reasons
    with (HERE / "network_counts.tsv").open(encoding="utf-8", newline="") as file:
        records = list(csv.DictReader(file, delimiter="\t"))
    assert len(records) == len(stats) and {r["rule"] for r in records} == set(stats)
    for row in records:
        k = row.pop("rule")
        assert set(row) == set(expected["network"])
        assert {col: stats[k][col] for col in row} == {col: int(v) for col, v in row.items()}
    total = sum(stats.values(), Counter())
    assert set(total) <= set(expected["network"])
    assert {col: total[col] for col in expected["network"]} == expected["network"]
    print("Midrank inputs", expected["ranks"])
    print("Change responses", expected["health"])
    print("SQLite", sqlite3.sqlite_version, expected["network"])


if __name__ == "__main__":
    main()
