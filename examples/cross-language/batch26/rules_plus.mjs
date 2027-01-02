// Runs the completed JavaScript rules. RangeError is their rejection.
import * as m from "./plus/citation/rules.mjs";
const LEVELS = {"FC-Q": "cells ordered tables", "FC-P": "residual interval", "FC-W": "rows within margins", "CR-U": "contrast shares", "CR-S": "floor turning", "CR-M": "move least", "PV-B": "without", "PV-C": "compare splits", "EC-U": "units", "EC-C": "kept", "EC-M": "fewest most features roster rotate arrange",
  "AM-N": "sample", "AM-R": "higher", "AM-K": "kappa filled grades", "R-F": "scores fixed", "R-P": "extremes witness", "V-L": "matches band points gaps", "V-K": "bounds realize losses switch", "V-J": "project inspect proper decision"};
export const rules = Object.fromEntries(Object.entries(LEVELS).map(([id, names]) => ["3/" + id, (op, p) => {
  if (typeof op !== "string" || !names.split(" ").includes(op) || !Array.isArray(p) || p.length !== m[op].length) throw new RangeError("request");
  return m[op](...p);
}]));
