// Runs the reference programs with the gaps closed. The word "invalid" is their rejection.
import {readFileSync} from "node:fs";
import * as m from "./plus/contrasts/models/rules.mjs";
import * as t from "./plus/contrasts/trends/contrasts.mjs";
import {rules as health} from "./plus/rules/c/rules.mjs";
// This program reads its input when it is loaded. Its text is loaded without those last two lines.
const text = readFileSync(new URL("./plus/contrasts/primary/rules.mjs", import.meta.url), "utf8").replace(/\r/g, "").trimEnd().split("\n");
if (!text.pop().startsWith("console.log(") || !text.pop().startsWith("const calls")) throw Error("other last lines");
const p = await import("data:text/javascript," + encodeURIComponent(text.join("\n") + "\nexport {sites, care, figure, people, layout, agree}"));

const groups = {
  H01: {marks: m.h01}, H03: {deficit: m.h03, family: m.h03_family}, H07: {means: m.h07, lost: m.h07_lost}, H10: {dimensions: m.h10}, H13: {single: (a, b) => m.h13(a, b), pairs: m.h13_pairs},
  H15: {sites: p.sites, figure: p.figure, people: p.people, layout: p.layout, agree: p.agree}, H16: {visits: m.h16}, H22: {domains: (a, b) => m.h22(a, b), tally: m.h22_printed, groups: m.h22_groups}, H24: {age: m.h24, facets: m.h24_facets},
  H26: {comparison: health["H26.comparison"], labels: health["H26.labels"], direction: health["H26.direction"]}, H27: {care: p.care}, H28: {margin: t.compare}, H29: {printed: t.printed, strata: t.strata, risk_gap: t.risk_gap, rest: t.rest}, H30: {classes: m.h30},
};
export const rules = Object.fromEntries(Object.entries(groups).map(([id, table]) => ["2/contrast." + id, (op, p) => {
  if (typeof op !== "string" || !Object.hasOwn(table, op) || !Array.isArray(p) || p.length !== table[op].length) throw new RangeError("request");
  const v = table[op](...p);
  if (v === "invalid") throw new RangeError(v);
  return v;
}]));
