"""usage: python -I run_sql.py rules.sql expanded.sql < requests. The host only binds the request text and picks the query.
All parsing, domain checks, arithmetic and JSON output happen in SQL. `reject` is a bare word, results are JSON text."""
import json, re, sqlite3, sys
from pathlib import Path

def split(text, i):
    depth, start, out, q = 0, i, [], None
    while True:
        c = text[i]
        if q: q = None if c == q else q
        elif c in "'\"": q = c
        elif c in "([": depth += 1
        elif c in ")]":
            if depth == 0: out.append(text[start:i]); return out, i + 1
            depth -= 1
        elif c == "," and depth == 0: out.append(text[start:i]); start = i + 1
        i += 1

def expand(text, macros):
    while m := re.search(r"@(\w+)\(", text):
        args, end = split(text, m.end())
        names, body = macros[m[1]]
        assert len(args) == len(names), (m[1], args)
        for n, a in zip(names, args): body = body.replace("$" + n, a.strip())
        text = text[:m.start()] + body + text[end:]
    return text

def whole(text):
    """A rule may hold parts, each `-- part name`, the domain, THEN and the query. Together they are one CASE on the name in :a->0, and :a in a part is the list in :a->1."""
    parts = re.split(r"(?m)^-- part (\S+)\n", text)
    if len(parts) == 1: return text
    arms = [f"WHEN '{k}' THEN CASE WHEN coalesce({v.split(chr(10) + 'THEN' + chr(10))[0]},0) THEN ({v.split(chr(10) + 'THEN' + chr(10))[1].strip().rstrip(';')}) ELSE 'reject' END\n".replace(":a", "(:a->1)") for k, v in zip(parts[1::2], parts[2::2])]
    return "SELECT CASE WHEN NOT(@arr(:a,2) AND @name(:a->0)) THEN 'reject' ELSE CASE :a->>0\n" + "".join(arms) + "ELSE 'reject' END END;\n"

macros = {}
source = Path(sys.argv[1]).read_text("utf8")
for line in ((Path(__file__).parent / "macros.sql").read_text("utf8") + source).splitlines():
    if m := re.match(r"--! (\w+)\(([^)]*)\) = (.*)", line):
        assert m[1] not in macros, m[1]       # a rule must not change a shared macro
        macros[m[1]] = (m[2].split(","), m[3])
parts = re.split(r"(?m)^-- rule (\S+)\n", source)
rules = {k: expand(whole(v), macros) for k, v in zip(parts[1::2], parts[2::2])}
if len(sys.argv) > 2 and Path(sys.argv[2]).name != "expanded.sql": sys.exit("the second path must be named expanded.sql")      # a wildcard once put an expansion over the next rules.sql
if len(sys.argv) > 2: Path(sys.argv[2]).write_text("".join(f"-- rule {k}\n{v}" for k, v in rules.items()), "utf8", newline="\n")
db = sqlite3.connect(":memory:")
sys.stdin.reconfigure(encoding="utf8"); sys.stdout.reconfigure(encoding="utf8", newline="\n")
for line in sys.stdin:
    key, args = db.execute("SELECT :q->>0, :q->1", dict(q=line.strip())).fetchone()
    try:
        rows = db.execute(rules[key], dict(a=args)).fetchall()
        if len(rows) != 1 or len(rows[0]) != 1 or type(rows[0][0]) is not str: text = json.dumps(dict(s="error", e=f"shape {rows!r}"[:100]))
        elif rows[0][0] == "reject": text = '{"s":"reject"}'
        else: json.loads(rows[0][0]); text = '{"s":"ok","v":' + rows[0][0] + "}"
    except (sqlite3.Error, KeyError, json.JSONDecodeError) as e: text = json.dumps(dict(s="error", e=f"{type(e).__name__}: {e}"))
    print(text)
