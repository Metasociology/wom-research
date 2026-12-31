# SPDX-License-Identifier: Apache-2.0
"""Check all 157 rules without changing the checkout. Optional --run compares fresh results."""
import argparse
from collections import Counter
import csv
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
BATCHES = [f"batch{n:02}" for n in range(1, 27)]


def inventory():
    table = {}
    inputs = set()
    for name in BATCHES:
        with (ROOT / name / "cases.jsonl").open(encoding="utf8") as stream:
            for n, row in enumerate(map(json.loads, stream), 1):
                rule = row["id"]
                key = rule, row["raw"]
                counts = table.setdefault(rule, [name, 0, 0, 0])
                if row["n"] != n or key in inputs or counts[0] != name:
                    raise ValueError(f"Invalid row or duplicate case: {name}, {n}, {rule}")
                inputs.add(key)
                if "look" in row:
                    counts[3] += 1
                else:
                    counts[1] += 1
                    counts[2] += row["want"]["s"] == "reject"

    with (ROOT / "index.tsv").open(encoding="utf8", newline="") as stream:
        index = list(csv.reader(stream, delimiter="\t"))
    expected = [["rule_id", "batch", "scored", "rejections", "observed_only"]]
    for key in sorted(table, key=lambda k: (table[k][0], k)):
        expected.append([key, *map(str, table[key])])
    if index != expected:
        raise ValueError("index.tsv and the test cases disagree")

    totals = tuple(sum(v[col] for v in table.values()) for col in (1, 2, 3))
    if Counter(k.split("/")[0] for k in table) != {"1": 116, "2": 22, "3": 19} or totals != (46778, 25468, 23):
        raise ValueError(f"Unexpected scope: {len(table)} rules, {totals}")
    print(f"{len(table)} rules, {totals[0]} scored, {totals[1]} expected rejections, {totals[2]} observation only", flush=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--run", action="store_true", help="run all nine implementations after verification")
    cli.add_argument("--batch", choices=BATCHES, help="regenerate and optionally run just one batch")
    options = cli.parse_args()
    inventory()
    # Run in separate processes. The case generators use distinct decimal contexts and modules.
    harness = [sys.executable, "-I", "-B", "-X", "utf8", ROOT / "kit/harness.py"]
    for batch in [options.batch] if options.batch else BATCHES:
        subprocess.run([*harness, "verify", batch], check=True)
        if options.run:
            subprocess.run([*harness, "run", batch], check=True)


if __name__ == "__main__":
    main()
