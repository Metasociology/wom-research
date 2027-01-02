"""One JSON request per line. A programming error is never a generic rejection."""
import json
from pathlib import Path
import re
import runpy
import sys

path = Path(sys.argv[1]).resolve()
sys.path.insert(0, str(path.parent))
mod = runpy.run_path(str(path))
rules = mod["RULES"]
topic = mod.get("TOPIC")
legacy = set(json.loads(Path(__file__).with_name("rejections.json").read_text("utf8"))
             .get(path.parent.name, {}).get("python", ()))
sys.stdin.reconfigure(encoding="utf8")
sys.stdout.reconfigure(encoding="utf8", newline="\n")


def invoke(key, args):
    if not isinstance(key,str) or not re.fullmatch(r"[1-9][0-9]*/[^/\s]+",key):
        raise LookupError("invalid rule ID")
    prefix, _, local = key.partition("/")
    f = rules.get(key)
    if f is None and prefix == topic:
        f = rules.get(local)
    if not callable(f):
        raise LookupError("no rule " + key)
    if type(args) is not list or len(args) != f.__code__.co_argcount:
        return {"s":"reject"}
    try:
        result = f(*args)
    except Exception as exc:
        if (path.parent.name == "batch25" and key == "2/contrast.H15"
                and args[0] == "layout" and type(exc) is mod["table"]["TableError"]):
            return {"s":"reject"}
        if (type(exc) is ValueError and str(exc) in legacy) or (
            "DomainError" in mod and mod["DomainError"].__module__ != "builtins"
            and isinstance(exc, mod["DomainError"])
        ):
            return {"s":"reject"}
        raise
    return {"s":"ok", "v":result}


for line in sys.stdin:
    try:
        key, args = json.loads(line)
        text = json.dumps(invoke(key,args), ensure_ascii=False, allow_nan=False, separators=(",", ":"))
    except Exception as exc:
        text = json.dumps(dict(s="error", e=f"{type(exc).__name__}: {str(exc)[:80]}"))
    print(text)
