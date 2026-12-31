# Runs the reference programs with the gaps closed. The word "invalid" is their rejection.
import json, re, runpy
from pathlib import Path
HERE = Path(__file__).resolve().parent
FOLDER = "plus"
at = lambda name: runpy.run_path(str(HERE / FOLDER / name))
models, primary, table, trends, health = map(at, ("contrasts/models/rules.py", "contrasts/primary/rules.py", "contrasts/primary/h15_table.py", "contrasts/trends/contrasts.py", "rules/c/rules.py"))


def agree(a, b):
    try: return table["compare"](a, b)
    except table["TableError"] as e: text = str(e)
    lists = re.findall(r"=(\[[^]]*\])", text)
    if lists: return ["sites", *map(int, re.search(r"found (\d+)/(\d+)", text).groups()), *map(json.loads, lists)]
    m = re.fullmatch(r"site (\d+): (\w+) PDF=(\S+), sites\.json=(\S+)", text); f = lambda x: None if x == "None" else int(x) if x.isdigit() else x
    return ["cell", int(m[1]), m[2], f(m[3]), f(m[4])]


OPS = {"H01": dict(marks=models["h01"]), "H03": dict(deficit=models["h03"], family=models["h03_family"]), "H07": dict(means=models["h07"], lost=models["h07_lost"]), "H10": dict(dimensions=models["h10"]),
       "H13": dict(single=lambda a, b: models["h13"](a, b), pairs=models["h13_pairs"]), "H15": dict(sites=primary["sites"], figure=primary["figure"], people=primary["people"], layout=lambda x: [list(r) for r in table["extract"](x)], agree=agree), "H16": dict(visits=models["h16"]),
       "H22": dict(domains=lambda a, b: models["h22"](a, b), tally=models["h22_printed"], groups=models["h22_groups"]), "H24": dict(age=models["h24"], facets=models["h24_facets"]), "H26": dict(comparison=health["H26_comparison"], labels=health["H26_labels"], direction=health["H26_direction"]),
       "H27": dict(care=primary["care"]), "H28": dict(margin=trends["compare"]), "H29": dict(printed=trends["printed"], strata=trends["strata"], risk_gap=trends["risk_gap"], rest=trends["rest"]), "H30": dict(classes=models["h30"])}


def pick(ops):
    def run(op, p):
        if type(op) is not str or op not in ops or type(p) is not list: raise ValueError("operation")
        if len(p) != ops[op].__code__.co_argcount: raise ValueError("argument count")
        v = ops[op](*p)
        if type(v) is str and v == "invalid": raise ValueError(v)
        return v
    return run


RULES = {"2/contrast." + k: pick(v) for k, v in OPS.items()}
