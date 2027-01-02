"""Run one batch from the command line. See the guide for prerequisites.

verify   regenerate the inputs and targets in memory and compare every byte
freeze   rebuild cases.jsonl after checking the published targets
run      compare fresh results for registered implementations or a named subset
planted  check that the comparison notices altered answers
mutate   change one operator per temporary copy and count detected changes
"""
import argparse
import collections, concurrent.futures as cf, itertools, json, os, re, runpy, subprocess, sys, tempfile, time
from pathlib import Path

sys.path[:0] = [str(Path(__file__).resolve().parent)]
import regression

KIT = Path(__file__).resolve().parent
WORK = KIT.parent


from registry import PLANS, SPECS, ALIASES, unavailable, runtime, require, platform_spec, unique

TOL = 1e-12      # fixed before the first run. Relative above 1. Applies only where the target is a real number.



def cut(text):
    """Lines end at a line feed only. splitlines would also end one at U+2028, which JSON allows inside a string."""
    return text.replace("\r\n", "\n").removesuffix("\n").split("\n") if text else []


def dump(o): return json.dumps(o, ensure_ascii=False, separators=(",", ":"), allow_nan=False)


def freeze(b, *, verify=False):
    sys.path[:0] = [str(KIT), str(b)]
    m = runpy.run_path(str(b / "cases.py"))
    seen, lines, n = {}, [], 0
    more = [(r["id"], r["case"], "regression", r["raw"], *regression.apart(r, m["ORACLE"])) for r in regression.rows(b)]
    for key, case, src, args, *look in itertools.chain(m["cases"](), more):
        raw = args if type(args) is str else dump(args)
        if (key, raw) in seen: continue
        seen[key, raw] = 1; n += 1
        try: want = dict(s="ok", v=m["ORACLE"][key](json.loads(raw)))
        except m["Outside"]: want = dict(s="reject")
        if look: want = look[0]
        lines.append(dump(dict(n=n, id=key, case=case, src=src, raw=raw, want=want, **(dict(look=look[1]) if look else {}))))
    text = "\n".join(lines) + "\n"
    f = b / "cases.jsonl"
    rows = [json.loads(x) for x in lines]
    missing = m["IDS"] ^ {r["id"] for r in rows}
    require(not missing, f"Unmatched generator IDs: {missing}")
    refused = sum(r["want"]["s"] == "reject" for r in rows if "look" not in r)      # rows that are only looked at do not count
    published = m["published"]() if "published" in m else {}
    bad = []
    index = {(r["id"], r["raw"]): r["want"] for r in rows}
    for (key, raw), z in published.items():
        if judge(index[key, raw], z) not in ("same", "kind", "near"): bad.append((key, raw[:200], z, index[key, raw]))
    print(b.name, len(rows), "cases", len(m["IDS"]), "ids;", refused, "rejections;",
          (f"{len(published)} published targets, {len(bad)} differ from the oracle" if published
           else "no embedded published targets; no direct comparison in published()"))
    for x in bad[:20]: print("  ", x)
    if bad:
        raise SystemExit("The reference targets differ from the generated results")
    from source_checks import compare_sources
    compare_sources(b.name, rows, judge)
    if verify:
        if f.read_bytes() != text.encode("utf8"):
            raise SystemExit(f"{b.name}: regenerated cases differ from cases.jsonl")
    else:
        from registry import load as read_registry
        if b.name in read_registry("edition-321f5eb.json")["cases"]:
            raise SystemExit("Published inputs are frozen. Use verify or register a new batch.")
        f.write_text(text, "utf8", newline="\n")


def flat(want, got):
    """Yields one word per leaf."""
    a, b = type(want), type(got)
    if a is dict or a is list:
        if a is not b or len(want) != len(got) or (a is dict and list(want) != list(got) and set(want) != set(got)): yield "diff"; return
        for k in (want if a is dict else range(len(want))): yield from flat(want[k], got[k])
    elif a in (int, float):
        if b not in (int, float): yield "diff"
        elif a is b and want == got: yield "same"
        elif want == got: yield "kind"
        elif a is float and abs(want - got) <= TOL * max(1, abs(want)): yield "near"
        else: yield "diff"
    else: yield "same" if a is b and want == got else "diff"


def judge(want, got):
    if not isinstance(got,dict) or got.get("s") not in ("ok","reject","error"):
        return "bad-shape"
    if got["s"]=="reject" and set(got)!={"s"} or got["s"]=="ok" and set(got)!={"s","v"}:
        return "bad-shape"
    if got["s"] == "error" and got.get("e", "").endswith(": absent"): return "absent"       # an original that never had this operation
    if want["s"] == "reject":
        return {"reject": "same", "error": "uncaught", "ok": "accepted"}[got["s"]]
    if got["s"] != "ok": return "refused" if got["s"] == "reject" else "crashed"
    # Rounded outputs are discrete. Relative error on a large percentage
    # can mask a change of a whole unit in the sixth decimal place.
    if (isinstance(want["v"], dict) and "rounded" in want["v"]
            and isinstance(got["v"], dict) and want["v"]["rounded"] != got["v"].get("rounded")):
        return "diff"
    words = set(flat(want["v"], got["v"]))
    return next((w for w in ("diff", "near", "kind") if w in words), "same")


LIMIT = [300]


def sh(cmd, **k):
    # The input goes through a file. A pipe to a program that never reads would block before the time limit starts.
    with tempfile.TemporaryFile() as f:
        f.write(k.pop("input", b"")); f.seek(0)
        if os.name == "nt" and Path(str(cmd[0])).stem.lower() == "rscript":
            k["env"] = {name: v for name,v in os.environ.items()
                        if name not in ("LANG","LC_CTYPE","LC_ALL") or v.upper() != "C.UTF-8"}
        r = subprocess.run(list(map(str, cmd)), stdin=f, capture_output=True, timeout=LIMIT[0], **k)
    if r.stderr and not r.returncode:
        print("diagnostic",Path(str(cmd[0])).name,r.stderr.decode("utf8","replace")[-1000:], file=sys.stderr)
    if r.returncode: raise RuntimeError(f"{Path(str(cmd[0])).name}: {(r.stderr + r.stdout).decode('utf8', 'replace')[-3500:]}")
    return r.stdout


def sources(b):
    return {k: b / SPECS[k]["source"] for k in PLANS[b.name]}


def program(lang, src, tmp):
    spec = platform_spec(SPECS[lang])
    missing = unavailable(spec)
    if missing:
        raise RuntimeError(f"{lang}: {missing}")
    values = dict(python=sys.executable, tmp=tmp.as_posix(), kit=KIT.as_posix(),
                  source=src.resolve().as_posix(), exe=".exe" if os.name=="nt" else "",
                  compile="yes" if "# compiled" in src.read_text("utf8") else "min")

    def command(key):
        cmd = [arg.format(**values) for arg in spec[key]]
        # Framework csc interprets forward slashes inside paths as switches.
        if os.name == "nt" and cmd[0] == "csc":
            cmd = [arg.replace("/", chr(92)) if not arg.startswith("/") else
                   "/out:" + arg[5:].replace("/", chr(92)) if arg.startswith("/out:") else arg
                   for arg in cmd]
        if not Path(cmd[0]).is_absolute():
            cmd[0] = runtime(cmd[0])
        return cmd

    if "concat" in spec:
        parts = [Path(arg.format(**values)).read_text("utf8") for arg in spec["concat"]]
        (tmp / "main.rs").write_text("\n".join(parts), encoding="utf8")
    if "build" in spec:
        sh(command("build"), cwd=tmp)
    return command("run")


def execute(lang, src, text, count, tag="run"):
    t = time.time()
    with tempfile.TemporaryDirectory(prefix=tag, ignore_cleanup_errors=False) as d:
        tmp = Path(d)
        cmd, lines = program(lang, src, tmp), [x + "\n" for x in cut(text)]
        k = 2 if lang == "SQL" and ("@muladd" in src.read_text("utf8") or "-- shared" in src.read_text("utf8")) else 1       # long digit arithmetic, shared among processes
        with cf.ThreadPoolExecutor(k) as pool: parts = list(pool.map(lambda i: cut(sh(cmd, input="".join(lines[i::k]).encode("utf8"), cwd=tmp).decode("utf8")), range(k)))
        out = [parts[i % k][i // k] for i in range(len(lines))] if sum(map(len, parts)) == len(lines) else []
    require(len(out)==count, (lang,len(out),count))
    return lang, [json.loads(x, object_pairs_hook=unique, parse_constant=nonfinite) for x in out], out, time.time() - t


def nonfinite(value):
    raise ValueError("Non-finite result: " + value)


def load(b): return [json.loads(x) for x in cut((b / "cases.jsonl").read_text("utf8"))]


def request(rows): return "".join(f'[{dump(r["id"])},{r["raw"]}]\n' for r in rows)


def run(b, only=(), *, reports=False):
    rows, src = load(b), sources(b)
    only = [ALIASES.get(name,name) for name in only]
    todo = [k for k in src if not only or k in only]
    if not todo or set(only)-set(src) or len(only)!=len(set(only)):
        raise SystemExit("Unknown, duplicate or unregistered implementation. Available: " + ", ".join(src))
    done, fail = {}, {}
    with cf.ThreadPoolExecutor(2) as pool:
        jobs = {pool.submit(execute, k, src[k], request(rows), len(rows)): k for k in todo}
        for j in cf.as_completed(jobs):
            try:
                k, got, raw, sec = j.result()
                done[k] = got
                if reports:
                    (b / "returned").mkdir(exist_ok=True)
                    (b / "returned" / (k.replace("#", "s") + ".jsonl")).write_text("\n".join(raw) + "\n", "utf8", newline="\n")
            except Exception as e: fail[jobs[j]] = str(e)
    for k, e in fail.items(): print("!!", k, e)
    langs = [k for k in todo if k in done]
    lines, tally, shown = ["n\tid\tcase\t" + "\t".join(langs)], {k: collections.Counter() for k in langs}, collections.Counter()
    per = collections.defaultdict(lambda: {k: collections.Counter() for k in langs})
    for i, r in enumerate(rows):
        w = {k: judge(r["want"], done[k][i]) for k in langs}
        for k in langs:
            if "look" in r: w[k] = "look:" + w[k]
            tally[k][w[k]] += 1; per[r["id"]][k][w[k]] += 1
            if w[k][:5] != "look:" and w[k] not in ("same", "kind", "near") and shown[k] < (4 if k in ("Python", "JavaScript") else 8):
                shown[k] += 1; print(f"  {k} #{r['n']} {r['id']} [{r['case'][:50]}] {r['raw'][:110]} want {dump(r['want'])[:110]} got {dump(done[k][i])[:130]}")
        lines.append(f"{r['n']}\t{r['id']}\t{r['case']}\t" + "\t".join(w[k] for k in langs))
    if reports:
        (b / "compare.tsv").write_text("\n".join(lines) + "\n", "utf8", newline="\n")
        (b / "summary.json").write_text(json.dumps(dict(cases=len(rows), tolerance=TOL, total={k: dict(tally[k]) for k in langs},
            ids={i: {k: dict(c) for k, c in v.items()} for i, v in per.items()}), ensure_ascii=False, indent=1) + "\n", "utf8", newline="\n")
    for k in langs: print(f"{k:12}", dict(tally[k]))
    if fail or not langs or any(shown.values()):
        raise SystemExit("At least one implementation failed or returned an unexpected answer")


def planted(b):
    """Damage each true target in several ways. Every damaged answer has to be reported."""
    n = missed = 0
    def damage(v):
        if type(v) is bool: return [not v, int(v), None, str(v).lower()]
        if v is None: return [0, False, "null", ""]
        if type(v) is int: return [v + 1, None, str(v), -v if v else 1, bool(v)]
        if type(v) is float: return [v + 1e-9 * max(1, abs(v)), None, str(v), v + 1 + abs(v), True]
        if type(v) is str: return [v + " ", None, v.upper() if v.upper() != v else v + "x", 0]
        out = [None, {} if type(v) is list else []]
        if type(v) is list:
            out += [v + [None], v[:-1]] if v else [[None]]
            out += [v[:i] + [x] + v[i + 1:] for i, y in enumerate(v) for x in damage(y)]
        else:
            out += [{a: c for a, c in v.items() if a != k} for k in v] + [{**v, k: x} for k, y in v.items() for x in damage(y)]
        return out
    for r in load(b):
        w = r["want"]
        bad = [dict(s="ok", v=None), dict(s="ok", v="reject")] if w["s"] == "reject" else [dict(s="reject"), dict(s="error", e="")] + [dict(s="ok", v=x) for x in damage(w["v"])]
        for g in bad:
            n += 1
            if judge(w, g) in ("same", "kind", "near"): missed += 1; print("missed", dump(w), dump(g))
    print(b.name, n, "damaged answers,", missed, "missed")
    if missed: raise SystemExit("Some altered answers went undetected")


SWAPS = [("<=", "<"), (">=", ">"), ("==", "!="), ("!=", "=="), ("&&", "||"), ("||", "&&"), ("+=", "-="), ("max(", "min("), ("min(", "max("),
         (" AND ", " OR "), (" OR ", " AND "), (" and ", " or "), (" or ", " and "), ("sum(", "max("), ("count(DISTINCT ", "count("), ("+1", "+2"), ("-1", "-0")]


def names_py(text):
    """The outer names that each top-level function uses. A variable that shares the name of a function is not a use of it."""
    import ast
    out = {}
    for f in ast.parse(text).body:
        if isinstance(f, ast.FunctionDef):
            names = [n for n in ast.walk(f) if isinstance(n, ast.Name)]
            own = {a.arg for a in ast.walk(f) if isinstance(a, ast.arg)} | {n.id for n in names if not isinstance(n.ctx, ast.Load)} | {g.name for g in ast.walk(f) if isinstance(g, ast.FunctionDef) and g is not f}
            out[f.name] = {n.id for n in names} - own
    return out


def names_js(body):
    """The same for one function of JavaScript, read from its text. Strings, comments, keys and members do not count."""
    t = re.sub(r"//[^\n]*|/\*.*?\*/|'[^'\n]*'|\"[^\"\n]*\"", " ", body, flags=re.S)
    t = re.sub(r"(?<!\.)\.\s*\w+|([{,]\s*)\w+\s*:", r"\1", t)
    own = set()
    for m in re.finditer(r"(?:const|let|var)\s+(.*?)[;\n]|\(([^()]*)\)\s*=>|\b(\w+)\s*=>|function\s*\w*\s*\(([^)]*)\)", t, re.S):
        if m[1]: own |= {w for x in re.findall(r"(?:^|,)\s*(\w+|\[[^\]]*\]|\{[^}]*\})\s*(?==(?!=)|of\b|in\b|,|$)", m[1]) for w in re.findall(r"\w+", x)}
        else: own |= set(re.findall(r"\w+", m[2] or m[3] or m[4] or ""))
    return set(re.findall(r"\w+", t)) - own


def scope(b, text, suffix):
    """Line numbers of the functions that serve the rules of this batch. Helpers count when one of them is named there."""
    ids = {r["id"].partition("/")[2] for r in load(b)}
    named = {f for i, f in re.findall(r'"([\w.]+)":\s*(\w+)', text) if i in ids}
    if not named and "RULES" in text: return None
    lines = text.splitlines()
    starts = [(n, m[1]) for n, x in enumerate(lines, 1) if (m := re.match(r"(?:export )?(?:def|function) (\w+)" if suffix == ".py" else r"(?:export )?(?:function|const) (\w+)", x))]
    parts = {f: (n, next((q for q, _ in starts if q > n), len(lines) + 1)) for n, f in starts}
    keep, todo = set(), [f for f in named if f in parts]
    if not named: return parts, lines
    used = names_py(text) if suffix == ".py" else {f: names_js("\n".join(lines[a - 1:z - 1])) for f, (a, z) in parts.items()}
    while todo:
        f = todo.pop(); keep.add(f); todo += [g for g in parts if g in used.get(f, ()) and g not in keep and g not in todo]
    return {n for f in keep for n in range(*parts[f])}


def mutate(b, k=4, seed=7):
    """Survivors are kept in the record. They are equivalent changes or gaps in the cases."""
    import random, shutil
    LIMIT[0] = 90
    rows, src, jobs, out = load(b), sources(b), [], []
    rng = random.Random(seed)
    # used.json names, for files that also serve other rules, the first lines of the blocks that serve this batch.
    blocks = json.loads((b / "used.json").read_text("utf8")) if (b / "used.json").exists() else {}
    def used(g, line):
        want = blocks.get(g.relative_to(b).as_posix())
        if want is not None:
            head = [x for x in g.read_text("utf8").splitlines()[:line] if re.match(r"def |@|(export )?(async )?(function|const) |  '[\w.]+'\(|if ", x)]
            return bool(head) and any(re.match(w, head[-1]) for w in want)
        if g.name.startswith("domain") or g.parent.name != "plus": return not g.name.startswith("domain")
        text = g.read_text("utf8"); s = scope(b, text, g.suffix)
        if g.suffix == ".py":
            import ast
            for f in ast.walk(ast.parse(text)):
                if isinstance(f, (ast.FunctionDef, ast.Module)) and ast.get_docstring(f) and f.body[0].lineno <= line <= f.body[0].end_lineno: return False
        return type(s) is not set or line in s
    for lang, f in src.items():
        if lang in ("Python", "JavaScript") and lang + "+" in src: continue
        suffix = f.suffix
        files = sorted(x for x in (b / "plus").rglob("*" + suffix)) if lang.endswith("+") and (b / "plus").exists() else [f]
        spots = [(g, i, x, y) for g in files for t in [g.read_text("utf8")] for x, y in SWAPS for i in (m.start() for m in re.finditer(re.escape(x), t))
                 if used(g, t.count("\n", 0, i) + 1)
                 and not (x in ("<=", ">=") and t[i + 2:i + 3] == ">") and t[max(0, i - 1):i] not in ("=", "<", ">", "!", "~") and not t[t.rfind("\n", 0, i) + 1:i].lstrip().startswith(("#", "//", '"""', "use ", "--", "import"))]
        jobs += [(lang, f, *s) for s in rng.sample(spots, min(k, len(spots)))]
    def one(job):
        lang, f, g, i, x, y = job
        text = g.read_text("utf8"); line = text.count("\n", 0, i) + 1
        with tempfile.TemporaryDirectory(prefix="src", ignore_cleanup_errors=False) as d:
            d = Path(d); shutil.copy(f, d / f.name)
            if lang.endswith("+"): shutil.copytree(b / "plus", d / "plus")
            (d / g.relative_to(b)).write_text(text[:i] + y + text[i + len(x):], "utf8")
            try: got = execute(lang, d / f.name, request(rows), len(rows), "mut")[1]
            except Exception as e: return lang, g.name, line, x.strip(), y.strip(), "not built or stopped", 0
        base = [json.loads(z) for z in cut((b / "returned" / (lang.replace("#", "s") + ".jsonl")).read_text("utf8"))]
        n = sum(judge(r["want"], a) != judge(r["want"], c) for r, a, c in zip(rows, got, base))
        return lang, g.name, line, x.strip(), y.strip(), "noticed" if n else "survived", n
    with cf.ThreadPoolExecutor(6) as pool: out = list(pool.map(one, jobs))
    (b / "mutants.tsv").write_text("language\tfile\tline\tfrom\tto\tresult\tchanged\n" + "".join("\t".join(map(str, r)) + "\n" for r in out), "utf8", newline="\n")
    print(b.name, dict(collections.Counter(r[5] for r in out)))
    for r in out:
        if r[5] == "survived": print("  survived", r)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without optimization")
    sys.dont_write_bytecode = True
    sys.stdout.reconfigure(encoding="utf8")
    cli = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    cli.add_argument("mode", choices=("verify", "freeze", "run", "planted", "mutate"))
    cli.add_argument("--reports",action="store_true",help="write local returned/, compare.tsv and summary.json")
    cli.add_argument("batch", choices=PLANS)
    cli.add_argument("options", nargs="*", help="run: language names, mutate: sample size and seed")
    args = cli.parse_args()
    batch = WORK / args.batch
    if args.mode == "run":
        run(batch, args.options, reports=args.reports)
    elif args.mode == "mutate":
        mutate(batch, *map(int, args.options))
    elif args.options:
        cli.error("Unexpected options")
    elif args.mode == "planted":
        planted(batch)
    else:
        freeze(batch, verify=args.mode == "verify")
