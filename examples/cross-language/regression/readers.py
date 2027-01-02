"""usage: python -I -B -X utf8 regression/readers.py   (from examples/cross-language/)

as.numeric in R and double.Parse in C# can end one step away from the float nearest to a decimal. kit.R and kit.cs correct this.
Here the correction is taken out of a temporary copy, and the frozen cases must notice."""
import concurrent.futures as cf, shutil, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent; WORK = HERE.parent
sys.path[:0] = [str(WORK / "kit")]; sys.stdout.reconfigure(encoding="utf8")
import harness as H

CUT = {"R": ("kit.R", 'if(!grepl("[.eE]",t)||!is.finite(x)||x==0) return(x)', "return(x)"),
       "C#": ("kit.cs", 'if(x==0||double.IsInfinity(x)||s.IndexOfAny(".eE".ToCharArray())<0)return x;', "if(x==x)return x;")}


def one(job):
    lang, b = job; rows = H.load(b); f = H.sources(b)[lang]; got = H.execute(lang, f, H.request(rows), len(rows), "read")[1]
    bad = [r for r, g in zip(rows, got) if "look" not in r and H.judge(r["want"], g) not in ("same", "kind", "near")]
    return lang, b.name, len(bad), bad[0]["raw"] if bad else "-"


with tempfile.TemporaryDirectory(prefix="read", ignore_cleanup_errors=True) as d:
    kit = Path(d) / "kit"; shutil.copytree(WORK / "kit", kit)
    for name, was, now in CUT.values():
        text = (kit / name).read_text("utf8"); assert text.count(was) == 1, name; (kit / name).write_text(text.replace(was, now), "utf8", newline="\n")
    H.KIT = kit
    with cf.ThreadPoolExecutor(4) as pool: out = list(pool.map(one, [(k, WORK / b) for k in CUT for b in ("batch05", "batch22")]))
(HERE / "readers.tsv").write_text("language\tbatch\twrong without the correction\tfirst input\n" + "".join("\t".join(map(str, r)) + "\n" for r in out), "utf8", newline="\n")
for r in out: print(*r, sep=" | ")
sys.exit(not all(any(r[2] for r in out if r[0] == k) for k in CUT))
