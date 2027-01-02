// SPDX-License-Identifier: Apache-2.0
function need(ok) {
  if (!ok) throw new RangeError("Not a table of this kind");
}
const number = (x, low, high) => Number.isFinite(x) && x>=low && x<=high;
const whole = (x, low, high) => number(x, low, high) && Number.isInteger(x);
const record = x => x !== null && typeof x === "object" && !Array.isArray(x);
// A printed percentage, counted in its last digit.
function hundredths(x) {
  need(number(x, 0, 100));
  const n = Math.round(x*100);
  need(n/100 === x);
  return n;
}
// The whole table is read before any answer, so no part of it is silently wrong.
function paths(t) {
  need(record(t) && [t.nonreturn_pct, t.p_vs_1].every(x => Array.isArray(x) && x.length === 6));
  need(number(t.global_p, 0, 1) && t.p_vs_1.every(p => p === null || number(p, 0, 1)));
  need(Array.isArray(t.watch) && t.watch.every(i => whole(i, 1, 6)) && record(t.scheffe_upper));
  const seen = new Set();
  for (const [key, p] of Object.entries(t.scheffe_upper)) {
    need(/^[1-6]-[1-6]$/.test(key) && key[0] !== key[2] && number(p, 0, 1));
    seen.add([key[0], key[2]].sort().join());
  }
  need(seen.size === Object.keys(t.scheffe_upper).length);
  return [hundredths(t.overall), t.nonreturn_pct.map(hundredths)];
}
function effects(t) {
  need(record(t) && Array.isArray(t.columns) && t.columns.every(n => typeof n === "string" && n !== ""));
  need(new Set(t.columns).size === t.columns.length);
  for (const rows of [t.partner_child, t.single_child]) {
    need(Array.isArray(rows) && rows.length === t.columns.length);
    for (const row of rows) {
      need(Array.isArray(row) && row.length === 2 && number(row[0], -1e6, 1e6) && ["","‡","*","**","***"].includes(row[1]));
      // A printed zero with a star has no direction to report.
      need(row[0] !== 0 || !row[1].includes("*"));
    }
  }
}

export function path(table, target, reference) {
  const [overall, rates] = paths(table);
  if (![target,reference].every(i => Number.isInteger(i) && i>=1 && i<=6) || target === reference) return null;
  const rate = rates[target-1];
  const vs1 = (target === 1 || reference === 1) ? table.p_vs_1[Math.max(target,reference)-1] : null;
  return {
    watch:table.watch.includes(target), delta_pp:(rate-rates[reference-1])/100,
    vs_overall_pp:(rate-overall)/100, global_p:table.global_p, vs_1_p:vs1,
    scheffe_p_below:table.scheffe_upper[[target,reference].join("-")] ??
      table.scheffe_upper[[reference,target].join("-")] ?? null
  };
}

export function child(table, partner) {
  effects(table);
  if (typeof partner !== "boolean") return null;
  const result = {reference:partner?"partner_only":"alone", gains:[], losses:[], marginal:[], hypothesis:null};
  const row = partner ? table.partner_child : table.single_child;
  table.columns.forEach((key,i) => {
    const [beta,mark] = row[i];
    if (mark === "‡") result.marginal.push(key);
    if (["*","**","***"].includes(mark)) {
      const direction = ["demand","disorder"].includes(key) ? -1 : 1;
      result[beta*direction > 0 ? "gains" : "losses"].push(key);
    }
  });
  return result;
}

export function theory(irr, mark, interaction) {
  if (!Number.isFinite(irr) || irr<=0 || !["","†","*","**","***"].includes(mark) ||
      typeof interaction !== "boolean") return null;
  if (!mark || mark==="†") return "insufficient_at_05";
  if (irr===1) return null;
  if (interaction) return irr<1 ? "ratio_decreases" : "ratio_increases";
  return irr>1 ? "strain_direction" : "support_or_control_direction";
}
