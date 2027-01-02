# Runs the completed Python rules. ValueError is their rejection.
import runpy
from pathlib import Path
m = runpy.run_path(str(Path(__file__).resolve().parent / "plus/citation/rules.py"))
LEVELS = {"FC-Q": "cells ordered tables", "FC-P": "residual interval", "FC-W": "rows within margins", "CR-U": "contrast shares", "CR-S": "floor turning", "CR-M": "move least", "PV-B": "without", "PV-C": "compare splits", "EC-U": "units", "EC-C": "kept", "EC-M": "fewest most features roster rotate arrange",
          "AM-N": "sample", "AM-R": "higher", "AM-K": "kappa filled grades", "R-F": "scores fixed", "R-P": "extremes witness", "V-L": "matches band points gaps", "V-K": "bounds realize losses switch", "V-J": "project inspect proper decision"}


def pick(ops):
    def run(op, p):
        if type(op) is not str or op not in ops or type(p) is not list: raise ValueError("operation")
        if len(p) != ops[op].__code__.co_argcount: raise ValueError("argument count")
        return ops[op](*p)
    return run


RULES = {"3/" + k: pick({x: m[x] for x in v.split()}) for k, v in LEVELS.items()}
