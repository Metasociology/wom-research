// SPDX-License-Identifier: Apache-2.0
// The checks of compare.py, exposure.py and twins.mjs as functions of their inputs.
import { bit, byText, label, need, share, table, whole } from "./domain.mjs";

const group = x => x === null || label(x), large = x => whole(x, Number.MAX_SAFE_INTEGER);
const unique = xs => new Set(xs).size === xs.length;
const ROLES = ["coordinator", "representative", "itinerant", "gatekeeper", "liaison", "unknown"];

function classify([a, b, c]) {
  if (a === null || b === null || c === null) return "unknown";
  if (a === b) return b === c ? "coordinator" : "representative";
  return a === c ? "itinerant" : b === c ? "gatekeeper" : "liaison";
}

function tally(labels) {
  need(Array.isArray(labels) && labels.length <= 8 && labels.every(group) && unique(labels));
  const counts = Object.fromEntries(ROLES.map(r => [r, 0]));
  for (const a of labels) for (const b of labels) for (const c of labels) counts[classify([a, b, c])]++;
  return counts;
}

function pairs(rows) {
  for (const pair of table(rows, 2)) need(table(pair, 2).flat().every(label));
  const part = test => rows.length ? rows.filter(test).length / rows.length : null;
  const near = ([a, b]) => a[0] === b[0], apart = ([a, b]) => a[1] !== b[1];
  return { same_area: part(near), different_job: part(apart), both: part(r => near(r) && apart(r)) };
}

function matrix(m, who) {
  need(Array.isArray(m) && m.length >= 1 && m.length <= 30 && whole(who, m.length - 1));
  need(table(m, m.length).every((r, i) => r.every((x, j) => bit(x) && !(i === j && x))));
  return { in: m.filter(r => r[who]).length, out: m[who].filter(x => x).length };
}

function choices(names, ties, who) {
  need(Array.isArray(names) && names.every(label) && unique(names) && names.includes(who));
  need(table(ties, 2).every(([a, b]) => label(a) && a !== b && names.includes(a) && names.includes(b)));
  need(unique(ties.map(t => JSON.stringify(t))));
  return { in: ties.filter(t => t[1] === who).length, out: ties.filter(t => t[0] === who).length };
}

function claims(rows) {
  need(table(rows, 3).every(([place, claim, n]) => label(place) && label(claim) && large(n)));
  need(unique(rows.map(([place, claim]) => JSON.stringify([place, claim]))));
  const by = new Map();
  for (const [, claim, n] of rows) by.set(claim, [...by.get(claim) ?? [], n]);
  return [...by].map(([claim, ns]) => [claim, ns.reduce((a, b) => Math.max(a, b)) - ns.reduce((a, b) => Math.min(a, b))])
    .filter(([, gap]) => gap > 0).sort((a, b) => byText(a[0], b[0]));
}

// The focal low-SES member counts toward the group but cannot be a friend.
function measures(members, high, friends, highFriends) {
  need([members, high, friends, highFriends].every(large) && highFriends <= high && friends >= highFriends && friends - highFriends <= members - high - 1);
  const p = friends ? highFriends / friends : null, e = high / members;
  return { p, e, twice_p: p === null ? null : 2 * p, bias: p === null || e === 0 ? null : 1 - p / e };
}

const scenarios = rows => table(rows, 5, true).toSorted((a, b) => byText(a[0], b[0])).map(([scenario, ...r]) => ({ scenario, ...measures(...r) }));

function world(secondDay) {
  const states = [0, 1], rate = a => states.reduce((s, u) => s + 0.5 * secondDay(u, a), 0);
  return { observed_AB: states.map(u => [u, secondDay(u, u)]), B_rate_if_A_0: rate(0), B_rate_if_A_1: rate(1), difference: rate(1) - rate(0) };
}

// rates[u][a] is second-day attendance for the invitation u and first-day attendance a.
function rule(rates) {
  need(table(rates, 2).length === 2 && rates.flat().every(share));
  return world((u, a) => rates[u][a]);
}

const STORIES = new Map([["common_cause", (u, a) => u], ["influence", (u, a) => a]]);
function story(name) {
  need(STORIES.has(name));
  return world(STORIES.get(name));
}

const among = ops => (name, inputs) => {
  need(typeof name === "string" && Object.hasOwn(ops, name) && Array.isArray(inputs));
  const [f, size] = ops[name];
  need(inputs.length === size);
  return f(...inputs);
};
const role = groups => { need(Array.isArray(groups) && groups.length === 3 && groups.every(group)); return classify(groups); };
export const rules = {
  compare: among({ role: [role, 1], tally: [tally, 1], pairs: [pairs, 1], matrix: [matrix, 2], choices: [choices, 3], claims: [claims, 1] }),
  exposure: among({ measures: [measures, 4], table: [scenarios, 1] }),
  twins: among({ story: [story, 1], world: [rule, 1] }),
};
