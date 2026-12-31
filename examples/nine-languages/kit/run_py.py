"""usage: python -I run_py.py rules.py < requests. ValueError is a domain rejection, anything else an uncaught error."""
import json, runpy, sys
from pathlib import Path
path = Path(sys.argv[1]).resolve()
sys.path.insert(0, str(path.parent))
rules = runpy.run_path(str(path))["RULES"]
sys.stdin.reconfigure(encoding="utf8"); sys.stdout.reconfigure(encoding="utf8", newline="\n")
for line in sys.stdin:
    key, args = json.loads(line)
    f = rules.get(key) or rules.get(key[2:])
    try:
        if f is None: raise LookupError("no rule " + key)
        if len(args) != f.__code__.co_argcount: raise ValueError("argument count")
        text = json.dumps(dict(s="ok", v=f(*args)), ensure_ascii=False, allow_nan=False, separators=(",", ":"))
    except ValueError: text = '{"s":"reject"}'
    except Exception as e: text = json.dumps(dict(s="error", e=f"{type(e).__name__}: {str(e)[:80]}"), ensure_ascii=False)
    print(text)
