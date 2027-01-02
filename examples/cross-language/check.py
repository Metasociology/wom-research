# SPDX-License-Identifier: Apache-2.0
"""Validate registered studies, regenerate cases and optionally run implementations."""
import argparse
from collections import Counter
import csv
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "kit"))
from registry import CONFIG, PLANS, SPECS, ALIASES, load, require, unavailable, unique

EDITION = load("edition-321f5eb.json")


def inventory():
    table = {}
    inputs = set()
    for name, languages in PLANS.items():
        cases = ROOT / name / "cases.jsonl"
        if name in EDITION["cases"]:
            require(hashlib.sha256(cases.read_bytes()).hexdigest() == EDITION["cases"][name],
                    f"Changed release inputs or answers: {name}")
            require(all(k in languages and SPECS[k]["source"] == source
                        for k, source in EDITION["sources"].items()), f"Lost original route: {name}")
        with cases.open(encoding="utf8") as stream:
            n = 0
            for n, line in enumerate(stream, 1):
                row = json.loads(line, object_pairs_hook=unique)
                rule = row["id"]
                topic, sep, key = rule.partition("/")
                require(topic in CONFIG["topics"] and sep and key and "/" not in key and
                        not any(c.isspace() for c in key), f"Invalid rule ID: {rule}")
                target = row["want"]
                require(target == {"s":"reject"} or
                        set(target)=={"s","v"} and target["s"]=="ok", f"{name} {n}: target")
                key = rule, row["raw"]
                counts = table.setdefault(rule, [name, 0, 0, 0])
                require(type(row["n"]) is int and row["n"] == n and key not in inputs and
                        counts[0] == name, f"Invalid or duplicate case: {name}, {n}, {rule}")
                inputs.add(key)
                if "look" in row:
                    require(isinstance(row["look"], str) and row["look"].strip(), "Missing observation reason")
                    counts[3] += 1
                else:
                    counts[1] += 1
                    counts[2] += target["s"] == "reject"
            require(n, f"Empty batch: {name}")

    require(EDITION["cases"].keys() <= PLANS.keys(), "Missing release batch")
    header = ["rule_id", "batch", "scored", "rejections", "observed_only"]
    rows = [[key, *map(str,table[key])] for key in sorted(table, key=lambda k:(table[k][0], k))]
    with (ROOT / "index.tsv").open(encoding="utf8", newline="") as stream:
        require(list(csv.reader(stream, delimiter="\t")) == [header, *rows], "Stale rule index")
    subset = [r for r in rows if r[1] in EDITION["cases"]]
    original = io.StringIO()
    csv.writer(original, delimiter="\t", lineterminator="\n").writerows([header, *subset])
    require(hashlib.sha256(original.getvalue().encode()).hexdigest() == EDITION["indexSHA256"],
            "Release rule index mismatch")
    topics = Counter(r[0].partition("/")[0] for r in subset)
    require(topics == EDITION["rulesByTopic"] and
            [sum(int(r[i]) for r in subset) for i in range(2,5)] ==
            [EDITION[k] for k in ("scored","rejections","observedOnly")], "Release counts changed")
    current = Counter(r[0].partition("/")[0] for r in rows)
    require(current.keys() == CONFIG["topics"].keys(), "Unused topic")
    print("Registered rules by topic", dict(current), "scored / rejected / observed separately",
          *[sum(int(r[i]) for r in rows) for i in range(2,5)], flush=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--run", action="store_true", help="require live comparison of all selected routes")
    cli.add_argument("--batch", choices=PLANS, action="append")
    cli.add_argument("--language", action="append", help="repeat for a strict subset of languages")
    cli.add_argument("--available", action="store_true", help="report missing tools separately; incomplete exits 2")
    cli.add_argument("--reports", action="store_true", help="retain local per-batch outputs")
    args = cli.parse_args()
    if not __debug__:
        cli.error("Optimization disables checks")
    if (args.available or args.reports or args.language) and not args.run:
        cli.error("Use --run for live options")
    names = [ALIASES.get(k,k) for k in args.language or []]
    batches = args.batch or list(PLANS)
    if len(names)!=len(set(names)) or len(batches)!=len(set(batches)):
        cli.error("Duplicate request")
    unused = set(names) - {k for b in batches for k in PLANS[b]}
    if unused:
        cli.error(f"No implementation for {sorted(unused)} in selected scope")
    if names:
        print("Explicit language scope", names, flush=True)
    inventory()
    harness = [sys.executable,"-I","-B","-X","utf8",ROOT/"kit/harness.py"]
    completed, skipped = Counter(), Counter()
    for batch in batches:
        # Decimal contexts and module names belong to a single generator process.
        subprocess.run([*harness,"verify",batch],check=True)
        if not args.run:
            continue
        selected = [k for k in PLANS[batch] if not names or k in names]
        ready = []
        for k in selected:
            reason = unavailable(SPECS[k])
            if reason:
                print("NOT RUN",batch,k,reason,flush=True)
                skipped[k] += 1
            else:
                ready.append(k)
        if ready:
            print("RUN",batch,*ready,flush=True)
            subprocess.run([*harness,*(["--reports"] if args.reports else []),"run",batch,*ready],check=True)
            completed.update(ready)
        if skipped and not args.available:
            raise SystemExit("Required runtime unavailable")
    print("Regenerated",len(batches),"batches. Executed",dict(completed),"not run",dict(skipped))
    if skipped or (args.run and not completed):
        raise SystemExit(2)


if __name__ == "__main__":
    main()
