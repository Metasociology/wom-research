// Runs the reference programs with the gaps closed. The word "invalid" is their rejection.
import {evaluate as h31} from "./plus/h31/rules.mjs";
import {classify, compare} from "./plus/h33/rules.mjs";
import {evaluate as h34} from "./plus/h34/rules.mjs";
import {path, child, theory} from "./plus/limits/compare.mjs";
import {nested} from "./plus/limits/nested.mjs";
import {evaluate as scale} from "./plus/measurement/rules.mjs";
const all = (f, sizes) => Object.fromEntries(Object.entries(sizes).map(([k, n]) => [k, [n, (...p) => f([k, p])]]));
const single = "rates age screening a02 companions concordance gap a11 chronic c3 loneliness support indicators external directions targeted paths".split(" ");
const groups = {
  H08: {path: [3, path]}, H09: {child: [2, child]}, H12: {theory: [3, theory]}, nested: {nested: [5, nested]},
  scale: all(scale, {rounding: 3, orientation: 2, risk: 2}),
  H31: Object.fromEntries(single.map(k => [k, [1, v => h31([k, v])]])),
  H33: {classify: [2, classify], compare: [1, compare]},
  H34: all(h34, {living: 3, change: 2, roster: 1, observed: 2, panel: 2, needs: 2, trend: 1, totals: 2, relative_deltas: 1, linear: 3, comparisons: 4, percentage: 1}),
};
export const rules = Object.fromEntries(Object.entries(groups).map(([id, table]) => ["2/contrast." + id, (op, p) => {
  if (typeof op !== "string" || !Object.hasOwn(table, op) || !Array.isArray(p) || p.length !== table[op][0]) throw new RangeError("request");
  const v = table[op][1](...p);
  if (v === "invalid") throw new RangeError(v);
  return v;
}]));
