# Runs the reference programs with the gaps closed. The word "invalid" is their rejection.
import runpy
from pathlib import Path
HERE = Path(__file__).resolve().parent
at = lambda name: runpy.run_path(str(HERE / FOLDER / name))
FOLDER = "plus"
h31, h33, h34, compare, nested, scale = map(at, ("h31/rules.py", "h33/rules.py", "h34/rules.py", "limits/compare.py", "limits/nested.py", "measurement/rules.py"))


def pick(table):
    def run(op, p):
        if type(op) is not str or op not in table or type(p) is not list: raise ValueError("operation")
        n, f = table[op]
        if len(p) != n: raise ValueError("argument count")
        v = f(*p)
        if type(v) is str and v == "invalid": raise ValueError(v)
        return v
    return run


count = lambda f: f.__code__.co_argcount
RULES = {"2/contrast." + k: pick(t) for k, t in {
    "H08": {"path": (3, compare["path"])}, "H09": {"child": (2, compare["child"])}, "H12": {"theory": (3, compare["theory"])}, "nested": {"nested": (5, nested["nested"])},
    "scale": {k: (n, lambda *p, k=k: scale["evaluate"](k, p)) for k, n in (("rounding", 3), ("orientation", 2), ("risk", 2))},
    "H31": {k: (1, f) for k, f in h31["RULES"].items()}, "H33": {k: (count(h33[k]), h33[k]) for k in ("classify", "compare")}, "H34": {k: (count(f), f) for k, f in h34["RULES"].items()}}.items()}
