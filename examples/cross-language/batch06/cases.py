"""Batch 06, community ties and health. Printed coefficients are turned into odds with 50-digit decimals."""
import random
from decimal import Decimal as D, localcontext
from common import *

IDS = {"1/C10.association", "1/C10.levels", "1/C10.race"}
FILES = ["arguments/health.json"]
FORMS, MODELS, GROUPS = ("bonding", "bridging"), ("alone", "together", "own ties", "race"), ("Black", "Asian", "Native", "Other")
CONTRACT = {
    "1/C10.association": Row(Enum(*FORMS), Enum(*MODELS)),
    "1/C10.race": Row(Enum(*FORMS), Enum(*GROUPS)),
    "1/C10.levels": Row(List(Row(NAME, BIT, BIT, BIT))),
}
# Table 5, thousandths, typed once more from the printed rows: estimate, standard error.
MAIN = "-127 32 -151 35 -101 36 -196 39 / 21 41 -53 39 -43 39 -70 43"
MORE = "296 107 -190 224 -20 216 248 101 / 153 96 -179 226 -44 241 -35 110"


def cell(text, i, j):
    x = text.split(" / ")[i].split(); return D(x[2 * j]) / 1000, D(x[2 * j + 1]) / 1000


def association(a):
    with localcontext() as c:
        c.prec = 50
        b, se = cell(MAIN, FORMS.index(a[0]), MODELS.index(a[1])); lo, hi = b - D("1.96") * se, b + D("1.96") * se
        return dict(logOdds=float(b), interval=[float(lo), float(hi)], oddsRatio=float(b.exp()), oddsInterval=[float(lo.exp()), float(hi.exp())], differs=lo * hi > 0)


def race(a):
    with localcontext() as c:
        c.prec = 50
        b, _ = cell(MAIN, FORMS.index(a[0]), 3); d, se = cell(MORE, FORMS.index(a[0]), GROUPS.index(a[1]))
        return dict(logOdds=float(b + d), oddsRatio=float((b + d).exp()), interaction=[float(d), float(se)])


ORACLE = guard(CONTRACT, {"1/C10.association": association, "1/C10.race": race,
                          "1/C10.levels": lambda a: apart_jointly([(r[1:3], r[3]) for r in keyed(a[0])], ("community", "own"))})
_ids, _published = IDS, published
def published(): return _published(_ids, FILES)


def cases():
    yield from standard(IDS, FILES, CONTRACT, 2, True)
    K = lambda k, name, *a: ("1/" + k, name, "new", list(a))
    for f in FORMS:
        for m in MODELS: yield K("C10.association", "every printed cell", f, m)
        for g in GROUPS: yield K("C10.race", "every printed cell", f, g)
    odd = ["", " bonding", "Bonding", "constructor", "__proto__", 0, 1, None, True, ["bonding"], {}, {"bonding": 1}]
    for x in odd:
        yield K("C10.association", "form out of the table", x, "alone"); yield K("C10.association", "model out of the table", "bonding", x)
        yield K("C10.race", "form out of the table", x, "Black"); yield K("C10.race", "group out of the table", "bonding", x)
    yield K("C10.association", "group for a model", "bonding", "Black")
    yield K("C10.race", "model for a group", "bonding", "race")
    L = lambda name, *a: K("C10.levels", name, *a)
    yield L("nobody", [])
    yield L("one person", [["a", 1, 0, 1]])
    yield L("communities differ, own ties do not", [["a", 1, 1, 1], ["b", 0, 1, 0]])
    yield L("community and own ties always together", [["a", 1, 1, 1], ["b", 0, 0, 0], ["c", 1, 1, 0]])
    yield L("person twice", [["a", 1, 1, 1], ["a", 0, 1, 0]])
    yield L("truth values", [["a", True, 1, 1], ["b", 0, 1, 0]])
    yield L("whole numbers in two notations", [["a", 1.0, 1, 1], ["b", 0, 1.0, 0.0]])
    yield L("half", [["a", 0.5, 1, 1]])
    yield L("two", [["a", 1, 1, 2]])
    yield L("unequal strata", [["a", 1, 1, 1], ["b", 0, 1, 0], ["c", 0, 1, 1], ["d", 0, 1, 1], ["e", 1, 0, 0], ["f", 0, 0, 1], ["g", 1, 0, 1]])
    rng = random.Random(6)
    for i in range(40):
        yield L(f"random {i}", [[f"p{j}", *(rng.randint(0, 1) for _ in range(3))] for j in range(rng.randint(2, 15))])
