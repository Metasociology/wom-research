# SPDX-License-Identifier: Apache-2.0
"""Additional comparisons of printed estimates. No individual-level inference."""
from fractions import Fraction
from math import isfinite
from re import fullmatch


def require(condition):
    if not condition:
        raise ValueError("Not a table of this kind")


def number(x, low, high):
    return type(x) in (int, float) and low <= x <= high


def whole(x, low, high):
    """1.0 is the same quantity as 1. True is not a quantity."""
    return number(x, low, high) and x == int(x)


def hundredths(x):
    """A printed percentage, counted in its last digit."""
    require(number(x, 0, 100))
    value = Fraction(repr(x)) * 100
    require(value.denominator == 1)
    return int(value)


def paths(table):
    """The whole table is read before any answer, so no part of it is silently wrong."""
    require(isinstance(table, dict) and {"overall", "global_p", "nonreturn_pct", "p_vs_1", "watch", "scheffe_upper"} <= set(table))
    rates, tests, bounds = table["nonreturn_pct"], table["p_vs_1"], table["scheffe_upper"]
    require(isinstance(rates, list) and isinstance(tests, list) and len(rates) == len(tests) == 6)
    require(number(table["global_p"], 0, 1) and all(p is None or number(p, 0, 1) for p in tests))
    require(isinstance(table["watch"], list) and all(whole(i, 1, 6) for i in table["watch"]))
    require(isinstance(bounds, dict) and all(fullmatch("[1-6]-[1-6]", k) and k[0] != k[2] and k[::-1] not in bounds
                                             and number(p, 0, 1) for k, p in bounds.items()))
    return hundredths(table["overall"]), list(map(hundredths, rates))


def effects(table):
    require(isinstance(table, dict) and {"columns", "partner_child", "single_child"} <= set(table))
    names = table["columns"]
    require(isinstance(names, list) and all(isinstance(n, str) and n for n in names) and len(set(names)) == len(names))
    for rows in (table["partner_child"], table["single_child"]):
        require(isinstance(rows, list) and len(rows) == len(names))
        for row in rows:
            require(isinstance(row, list) and len(row) == 2 and number(row[0], -1e6, 1e6))
            require(isinstance(row[1], str) and row[1] in ("", "‡", "*", "**", "***"))
            # A printed zero with a star has no direction to report.
            require(row[0] != 0 or "*" not in row[1])


def path(table, target, reference):
    """H08. Rates are percentages. Tests use the labels in Table 2 and Results."""
    overall, rates = paths(table)
    if not all(whole(i, 1, 6) for i in (target, reference)) or target == reference:
        return None
    target, reference = int(target), int(reference)
    t, r = rates[target - 1], rates[reference - 1]
    # A contrast against path 1 is not the Scheffe test.
    p = table["p_vs_1"][max(target, reference) - 1] if 1 in (target, reference) else None
    bounds = table["scheffe_upper"]
    upper = bounds.get(f"{target}-{reference}", bounds.get(f"{reference}-{target}"))
    return dict(watch=target in table["watch"], delta_pp=(t - r) / 100,
                vs_overall_pp=(t - overall) / 100, global_p=table["global_p"],
                vs_1_p=p, scheffe_p_below=upper)


def child(table, partner):
    """H09. Own children, no additional household members."""
    effects(table)
    if type(partner) is not bool:
        return None
    values = table["partner_child" if partner else "single_child"]
    gains, losses, marginal = [], [], []
    for name, (beta, mark) in zip(table["columns"], values, strict=True):
        if mark == "‡":
            marginal.append(name)
        if mark in ("*", "**", "***"):
            favorable = beta < 0 if name in ("demand", "disorder") else beta > 0
            (gains if favorable else losses).append(name)
    return dict(reference="partner_only" if partner else "alone", gains=gains, losses=losses,
                marginal=marginal, hypothesis=None)


def theory(irr, mark, interaction):
    """H12. Apply only to a visit coefficient or visit x self-esteem ratio."""
    if (type(irr) not in (int, float) or not isfinite(irr) or irr <= 0 or
            not isinstance(mark, str) or mark not in ("", "†", "*", "**", "***") or type(interaction) is not bool):
        return None
    if mark in ("", "†"):
        return "insufficient_at_05"
    if irr == 1:
        return None
    if interaction:
        return "ratio_decreases" if irr < 1 else "ratio_increases"
    return "strain_direction" if irr > 1 else "support_or_control_direction"
