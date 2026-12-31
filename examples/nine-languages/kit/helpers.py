"""Changes one operator at a time in the shared helpers of each language (reading JSON, checking input, exact sums) and asks whether the cases notice.
The batches below use most helpers. A change is tried on one batch after another until one notices. usage: python -I -B -X utf8 kit/helpers.py [per file] [seed]"""
import concurrent.futures as cf, importlib.util, random, re, shutil, sys, tempfile
from pathlib import Path
KIT = Path(__file__).resolve().parent; WORK = KIT.parent
BATCHES = ["batch17", "batch18", "batch10", "batch13", "batch14", "batch02", "batch09", "batch04", "batch20", "batch12", "batch11", "batch01", "batch16", "batch19", "batch05", "batch03", "batch24", "batch25", "batch23", "batch22", "batch26"]
FILES = {"Rust": ["kit.rs", "args.rs"], "Java": ["Kit.java", "Args.java"], "C#": ["kit.cs", "args.cs"], "Perl": ["Kit.pm", "Args.pm"], "Julia": ["kit.jl", "args.jl"], "R": ["kit.R", "args.R"], "SQL": ["macros.sql"], "Python+": ["domain.py"], "JavaScript+": ["domain.mjs"]}

def harness(kit=KIT):
    spec = importlib.util.spec_from_file_location("h", KIT / "harness.py"); h = importlib.util.module_from_spec(spec); spec.loader.exec_module(h); h.KIT = kit; h.LIMIT[0] = 90; return h

H = harness(); shared = WORK / "batch17/plus"
def text_of(name): return (shared / name if name.startswith("domain") else KIT / name).read_text("utf8")
def spots(name):
    t = text_of(name); typed = {k for m in re.finditer(r"<[\w\s,<>\[\]&'?.+]*>+", t) if name[-3:] in (".rs", ".cs") or name.endswith(".java") for k in range(*m.span())} | {k for m in re.finditer(r"//[^\n]*|[-=]>", t) for k in range(*m.span())}
    swaps = H.SWAPS + ([(" && ", " || "), ("<", "<="), (">", ">=")] if not name.startswith("macros") else [])
    return [(i, x, y) for x, y in dict(swaps).items() for i in (m.start() for m in re.finditer(re.escape(x), t))
            if i not in typed and t[i + 1:i + 2] != ("-" if name.endswith(".R") else "\0") and t[max(0, i - 1):i] not in ("=", "<", ">", "!", "~", "-") and t[i + len(x):i + len(x) + 1] not in ("=", "<", ">") and not re.search(r"<\w+$|Vec$|List$|Map$|::$", t[max(0, i - 12):i + 1])
            and not t[t.rfind("\n", 0, i) + 1:i].lstrip().startswith(("#", "//", '"""', "use ", "-- ", "import", "using"))]

def one(job):
    lang, name, i, x, y = job; t = text_of(name); line = t.count("\n", 0, i) + 1; new = t[:i] + y + t[i + len(x):]; built = False
    with tempfile.TemporaryDirectory(prefix="kit", ignore_cleanup_errors=True) as d:
        d = Path(d); kit = d / "kit"; shutil.copytree(KIT, kit); h = harness(kit)
        if not name.startswith("domain"): (kit / name).write_text(new, "utf8", newline="\n")
        for b in map(WORK.__truediv__, BATCHES):
            if name.startswith("domain") and not (b / "plus" / name).exists(): continue
            rows, f = h.load(b), h.sources(b)[lang]; here = d / b.name; here.mkdir(); shutil.copy(f, here / f.name)
            if lang[-1] == "+":
                shutil.copytree(b / "plus", here / "plus")
                if name.startswith("domain"): (here / "plus" / name).write_text(new, "utf8", newline="\n")
            try: got = h.execute(lang, here / f.name, h.request(rows), len(rows), "mut")[1]
            except Exception as e:
                if built: return lang, name, line, x.strip(), y.strip(), "stopped", b.name, len(rows)
                return lang, name, line, x.strip(), y.strip(), "not built or stopped", b.name, 0
            built = True; n = sum("look" not in r and h.judge(r["want"], g) not in ("same", "kind", "near") for r, g in zip(rows, got))
            if n: return lang, name, line, x.strip(), y.strip(), "noticed", b.name, n
    return lang, name, line, x.strip(), y.strip(), "survived", "-", 0

if __name__ == "__main__":
    k, seed = [int(a) for a in sys.argv[1:3] + ["6", "3"][len(sys.argv) - 1:]]; rng = random.Random(seed)
    H.LIMIT[0] = 90; jobs = [(l, n, *s) for l, fs in FILES.items() for n in fs for q in [spots(n)] for s in rng.sample(q, min(k, len(q)))]
    with cf.ThreadPoolExecutor(5) as pool: out = list(pool.map(one, jobs))
    (WORK / "helpers").mkdir(exist_ok=True)
    (WORK / f"helpers/mutants-{seed}.tsv").write_text("language\tfile\tline\tfrom\tto\tresult\tbatch\tchanged\n" + "".join("\t".join(map(str, r)) + "\n" for r in out), "utf8", newline="\n")
    print({w: sum(r[5] == w for r in out) for w in sorted({r[5] for r in out})})
    for r in out:
        if r[5] not in ("noticed",): print(*r[:7], "|", text_of(r[1]).split("\n")[r[2] - 1].strip()[:200])
