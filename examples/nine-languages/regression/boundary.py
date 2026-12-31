"""usage: python -I -B -X utf8 regression/boundary.py   (from examples/nine-languages/)

The first edition did not notice when the edge -1e-12 of 1/C09.pathway moved from "at least" to "more than" in Java and JavaScript.
The same change is made here in a temporary copy of this edition, one language at a time, and the frozen cases judge it."""
import concurrent.futures as cf, json, shutil, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent; WORK = HERE.parent
sys.path[:0] = [str(WORK / "kit")]; sys.stdout.reconfigure(encoding="utf8")
import harness as H

B = WORK / "batch05"; GOOD = ("same", "kind", "near"); EDGE = ("[0,0.000001,1]", "[0,0.000001,-1]")
CHANGES = [("Java", "Rules.java", 'new BigDecimal("-1e-12"))>=0', 'new BigDecimal("-1e-12"))>0'), ("JavaScript+", "plus/health.mjs", "need(direct ** 2n <= rest(x)", "need(direct ** 2n < rest(x)"),
           ("Python+", "plus/health.py", "- c * c >= written(-1e-12)", "- c * c > written(-1e-12)"), ("C#", "rules.cs", ">=-one*one*units(1e-12)", ">-one*one*units(1e-12)"), ("Julia", "rules.jl", ">=-1//big(10)^12", ">-1//big(10)^12"),
           ("Perl", "rules.pl", "+2*$a1*$b1*$c1>=0", "+2*$a1*$b1*$c1>0"), ("SQL", "rules.sql", "ORDER BY k LIMIT 1)>=0", "ORDER BY k LIMIT 1)>0")]
rows = H.load(B)


def one(change):
    lang, name, was, now = change; f = H.sources(B)[lang]
    with tempfile.TemporaryDirectory(prefix="edge", ignore_cleanup_errors=True) as d:
        d = Path(d); shutil.copy(f, d / f.name)
        if lang[-1] == "+": shutil.copytree(B / "plus", d / "plus")
        text = (B / name).read_text("utf8"); assert text.count(was) == 1, (lang, text.count(was))
        base = H.execute(lang, d / f.name, H.request(rows), len(rows), "edge")[1]
        (d / name).write_text(text.replace(was, now), "utf8", newline="\n")
        got = H.execute(lang, d / f.name, H.request(rows), len(rows), "edge")[1]
    bad = [r for r, g in zip(rows, got) if H.judge(r["want"], g) not in GOOD]; clean = sum(H.judge(r["want"], g) not in GOOD for r, g in zip(rows, base))
    hit = {r["raw"].replace(" ", "") for r in bad}
    return lang, was, now, clean, len(bad), sum(r["src"] == "regression" for r in bad), all(e in hit for e in EDGE), bad[0]["raw"] if bad else "-"


with cf.ThreadPoolExecutor(4) as pool: out = list(pool.map(one, CHANGES))
head = "language\tfrom\tto\twrong before the change\twrong after it\tof these from the review\tboth named inputs\tfirst input"
(HERE / "boundary.tsv").write_text("\n".join([head] + ["\t".join(map(str, r)) for r in out]) + "\n", "utf8", newline="\n")
for r in out: print(*r, sep=" | ")
sys.exit(not all(r[3] == 0 and r[4] and r[6] for r in out))
