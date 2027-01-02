// SPDX-License-Identifier: Apache-2.0
import { allSteps, bit, byText, compare, jointly, label, matrix, mean, merged, minus, need, number, serve,
         sum, table, varies, whole, written } from "./domain.mjs";

const ratio = (x, y) => y ? x / y : null;

function clustering(people, ties, distance) {
  table(people, 2, true);
  need(people.length >= 1 && people.length <= 12 && people.every(p => bit(p[1])));
  need(whole(distance) && distance >= 1);
  const n = people.length, d = allSteps(matrix(people.map(p => p[0]), ties));
  // For each person, a mask of the people at the requested distance.
  const at = d.map(row => row.reduce((mask, x, j) => x === distance ? mask | 1 << j : mask, 0));
  const ones = x => { let k = 0; for (; x; x &= x - 1) k++; return k; };
  const chance = set => {
    let hits = 0, all = 0;
    for (let i = 0; i < n; i++) if (set >> i & 1) { hits += ones(at[i] & set); all += ones(at[i]); }
    return ratio(hits, all);
  };
  const now = people.reduce((mask, p, i) => p[1] ? mask | 1 << i : mask, 0);
  const observed = chance(now);
  if (observed === null) return {observed, expected: null, excess: null, asClustered: null};
  const placed = [];
  for (let set = 0; set < 1 << n; set++)
    if (ones(set) === ones(now) && chance(set) !== null) placed.push(chance(set));
  const expected = mean(placed);
  return {observed, expected, excess: expected ? observed / expected - 1 : null,
          asClustered: placed.filter(x => x > observed - 1e-12).length / placed.length};
}

function direction(people, nominations) {
  table(people, 4, true);
  need(people.every(p => p.slice(1).every(bit)));
  const names = people.map(p => p[0]), m = matrix(names, nominations, true);
  const blank = () => ({same: [0, 0, 0, 0], prior: [0, 0, 0, 0]});
  const count = {named: blank(), namedBy: blank(), mutual: blank()};
  const add = (into, ego, alter) => {
    const [, , e1, e2] = ego, [, a0, a1, a2] = alter;
    if (!e1) return;
    const cell = quit => (e2 ? 2 : 0) + (quit ? 0 : 1);
    if (a1) into.same[cell(!a2)]++;
    if (a0) into.prior[cell(!a1)]++;
  };
  people.forEach((p, i) => people.forEach((q, j) => {
    if (!m[i][j]) return;
    if (m[j][i]) add(count.mutual, p, q);
    else { add(count.named, p, q); add(count.namedBy, q, p); }
  }));
  const report = t => ({table: t, difference: minus(ratio(t[0], t[0] + t[2]), ratio(t[1], t[1] + t[3]))});
  return Object.fromEntries(Object.entries(count).map(([role, t]) =>
    [role, {same: report(t.same), prior: report(t.prior)}]));
}

function collective(people, before, after) {
  table(people, 3, true);
  need(people.length && people.every(([, a, b]) => bit(a) && bit(b)));
  const names = people.map(p => p[0]);
  const [first, last] = [[1, before], [2, after]].map(([column, ties]) =>
    merged(names, people.map(p => p[column]), matrix(names, ties)));
  const quit = new Set(people.filter(p => !p[2]).map(p => p[0]));
  const left = first.map(g => g.filter(p => quit.has(p)).length / g.length);
  const sizes = [first, last].map(w => w.map(g => g.length).sort((a, b) => a - b));
  return {prevalence: sizes.map(s => sum(s) / names.length), sizes, meanSize: sizes.map(mean),
          whole: left.filter(x => x === 1).length, partial: left.filter(x => x > 0 && x < 1).length};
}

function position(people, ties) {
  table(people, 2, true);
  need(people.length >= 2 && people.length <= 12 && people.every(p => bit(p[1])));
  const m = matrix(people.map(p => p[0]), ties);
  need(allSteps(m)[0].every(Number.isFinite));
  // Square A + I repeatedly. Its rows approach the leading eigenvector.
  let power = m.map((row, i) => row.map((x, j) => x + (i === j ? 1 : 0)));
  for (let t = 0; t < 14; t++) {
    const next = power.map(row => power.map((_, j) => sum(row.map((x, k) => x * power[k][j]))));
    const top = Math.max(...next.flat());
    power = next.map(row => row.map(x => x / top));
  }
  const top = Math.max(...power.map(r => r[0]));
  const group = k => mean(people.flatMap((p, i) => p[1] === k ? [power[i][0] / top] : []));
  const smokers = group(1), others = group(0);
  return {smokers, others, difference: minus(smokers, others)};
}

function explanations(mechanism, error) {
  need(["selection", "shared", "influence"].includes(mechanism) && number(error, 0, 0.5));
  // Each explanation loses its agreement under exactly one change of the design.
  const usual = 1 - error, broken = 1 / 2;
  return {observed: usual, assignedTies: mechanism === "selection" ? broken : usual,
          separateSettings: mechanism === "shared" ? broken : usual,
          contactEffect: mechanism === "influence" ? usual - error : 0};
}

function composition(people) {
  table(people, 4, true);
  need(people.every(([, a, g, y]) => bit(a) && label(g) && bit(y)));
  return compare(people.map(([, a, g, y]) => [g, 1 - a, y]));
}

function pathway(a, c, b) {
  need([a, b, c].every(r => number(r, -1, 1)) && Math.abs(a) < 1);
  // Three correlations fit together when the partial one stays between -1 and 1.
  // Near one the differences lose their digits in floats. They are taken as written, in units of 1e-350,
  // and rounded once. A product of two is in units of 1e-700.
  const [x, y, z, one] = [a, b, c, 1].map(written), rest = r => one * one - r * r;
  const direct = one * z - x * y, second = one * y - x * z;
  need(direct ** 2n <= rest(x) * rest(y) + one ** 4n / 10n ** 12n);
  const [d, s, r] = [direct, second, rest(x)].map(v => Number(`${v}e-700`));
  return {direct: d / r, second: s / r, through: a * (s / r)};
}

function control(places) {
  table(places, 5, true);
  need(places.every(r => r.slice(1, 4).every(bit) && number(r[4], 0)));
  const rows = places.map(([, t, c, e, y]) => [t, Math.min(c, e), y]);
  return {efficacy: compare(rows.map(([t, e, y]) => [t, 1 - e, y])),
          ties: compare(rows.map(([t, e, y]) => [e, 1 - t, y]))};
}

function tasks(answers) {
  need(table(answers, 3).every(([p, t, x]) => label(p) && label(t) && (x === null || bit(x))));
  need(new Set(answers.map(r => JSON.stringify(r.slice(0, 2)))).size === answers.length);
  const total = new Map();
  for (const [, t, x] of answers) {
    const [yes, n] = total.get(t) ?? [0, 0];
    total.set(t, x === null ? [yes, n] : [yes + x, n + 1]);
  }
  return [...total].map(([t, [yes, n]]) => [t, ratio(yes, n), n]).sort((a, b) => byText(a[0], b[0]));
}

function places(events, areas) {
  table(areas, 2, true);
  need(areas.every(([, n]) => whole(n) && n > 0));
  const count = new Map(areas.map(([a]) => [a, [0, 0]]));
  for (const [home, place] of table(events, 2)) {
    need(count.has(home) && count.has(place));
    count.get(place)[0]++;
    count.get(home)[1]++;
  }
  return areas.map(([a, n]) => [a, count.get(a)[0] / n, count.get(a)[1] / n]);
}

function feedback(disadvantage, direct, toEfficacy, fromEfficacy, back, periods) {
  need([disadvantage, direct, toEfficacy, fromEfficacy, back].every(x => number(x, -10, 10)));
  need(whole(periods, 50) && periods > 0);
  // Two paths that cancel as written must leave nothing. Later periods multiply what is left.
  const through = written(toEfficacy) * written(fromEfficacy), all = written(direct) * 10n ** 350n + through;
  const first = Number(`${all}e-700`) * disadvantage, r = fromEfficacy * back;
  let grown = 0;
  const violence = Array.from({length: periods}, () => first * (grown = 1 + r * grown));
  return {efficacy: violence.map((_, k) => toEfficacy * disadvantage + (k ? back * violence[k - 1] : 0)), violence,
          mediated: first ? Number(`${through}e-700`) / Number(`${all}e-700`) : null};
}

// C10, Table 5. Thousandths of log odds as [estimate, standard error].
const models = ["alone", "together", "own ties", "race"], groups = ["Black", "Asian", "Native", "Other"];
const printed = {
  bonding: [[-127, 32], [-151, 35], [-101, 36], [-196, 39]],
  bridging: [[21, 41], [-53, 39], [-43, 39], [-70, 43]],
};
const interactions = {
  bonding: [[296, 107], [-190, 224], [-20, 216], [248, 101]],
  bridging: [[153, 96], [-179, 226], [-44, 241], [-35, 110]],
};

function association(form, model) {
  need(label(form) && Object.hasOwn(printed, form) && models.includes(model));      // ["bonding"] would become a key
  const [b, se] = printed[form][models.indexOf(model)];
  const interval = [-1.96, 1.96].map(z => (b + z * se) / 1000), oddsInterval = interval.map(Math.exp);
  // Judge the difference on the scale of odds ratios, where 1 means none.
  return {logOdds: b / 1000, interval, oddsRatio: Math.exp(b / 1000), oddsInterval,
          differs: oddsInterval[0] > 1 || oddsInterval[1] < 1};
}

function race(form, group) {
  need(label(form) && Object.hasOwn(printed, form) && groups.includes(group));
  const [b] = printed[form][3], [extra, extraSe] = interactions[form][groups.indexOf(group)];
  return {logOdds: (b + extra) / 1000, oddsRatio: Math.exp(b / 1000) * Math.exp(extra / 1000),
          interaction: [extra / 1000, extraSe / 1000]};
}

function levels(people) {
  table(people, 4, true);
  need(people.every(r => r.slice(1).every(bit)));
  return jointly(people, ["community", "own"]);
}

const largest = values => values.reduce((t, x) => Math.max(t, Math.abs(x)), 0);
const dot = (a, b) => sum(a.map((x, i) => x * b[i]));
// Deviations from the mean in the given unit, so that squares of small numbers do not vanish.
function centred(values, unit) {
  const scaled = values.map(x => x / unit), m = mean(scaled);
  return scaled.map(x => x - m);
}

function items(people) {
  need(table(people, 2).every(r => r.every(x => number(x))));
  const [a, b] = [0, 1].map(k => people.map(r => r[k] - people[0][k]));
  const r = (x, y) => {
    const p = largest(x), q = largest(y);
    if (!p || !q) return null;
    const u = centred(x, p), v = centred(y, q);
    return dot(u, v) / (Math.sqrt(dot(u, u)) * Math.sqrt(dot(v, v)));
  };
  // Totals are compared as written. In floats .1 + .7 differs from .3 + .5.
  const same = !varies(people.map(([x, y]) => String(written(x) + written(y))));
  return {included: same ? null : r(a, a.map((x, i) => x + b[i])), excluded: r(a, b)};
}

function apart(people) {
  table(people, 8, true);
  need(people.every(r => label(r[1]) && r.slice(2).every(x => number(x))));
  const groups = new Map();
  for (const r of people) groups.set(r[1], [...groups.get(r[1]) ?? [], r]);
  // Large values must not wipe out small ones, so no difference is rounded before the sum.
  const change = (rows, k) => sum(rows.flatMap(r => [r[k + 1], -r[k]])) / rows.length;
  return [...groups].map(([g, rows]) => [g, ...[2, 4, 6].map(k => change(rows, k)),
    rows.filter(r => r[3] < r[2] && r[5] < r[4]).length / rows.length]).sort((a, b) => byText(a[0], b[0]));
}

function fixed(observations) {
  need(table(observations, 3).every(([p, x, y]) => label(p) && number(x) && number(y)));
  const persons = new Map();
  for (const [p, x, y] of observations) persons.set(p, [...persons.get(p) ?? [], [x, y]]);
  const slope = groups => {
    const [xs, ys] = [0, 1].map(k => groups.map(g => g.map(r => r[k] - g[0][k])));
    const p = largest(xs.map(largest)), q = largest(ys.map(largest));
    if (!p || !q) return p ? 0 : null;
    const us = xs.map(x => centred(x, p));
    return sum(us.map((u, i) => dot(u, ys[i].map(y => y / q)))) / sum(us.map(u => dot(u, u))) * (q / p);
  };
  return {within: slope([...persons.values()]), pooled: slope([observations.map(r => r.slice(1))]),
          repeated: [...persons.values()].filter(g => g.length > 1).length};
}

// Table 4, 483, in ten-thousandths: socializing before and during, then loneliness.
const slopes = new Map([["45-64", [42, 46, -88, 68, 4092, 396, 7054, 1000]],
  ["65-74", [107, 60, -37, 61, 6332, 503, 6074, 882]], ["75+", [37, 70, -2, 67, 8651, 480, 7774, 692]]]);

function periods(group) {
  need(slopes.has(group));
  const v = slopes.get(group), pair = k => [v[k] / 1e4, v[k + 1] / 1e4];
  return {socializing: [pair(0), pair(2)], loneliness: [pair(4), pair(6)], change: (v[6] - v[4]) / 1e4};
}

function network(contacts) {
  const least = {tie: 24, club: 12};
  need(table(contacts, 4).every(([r, k, w, n]) => label(r) && ["tie", "club"].includes(k) && label(w)
                                              && (n === null || number(n, 0, 366))));
  need(new Set(contacts.map(([r, , w]) => JSON.stringify([r, w]))).size === contacts.length);
  // Fill in the unknown frequencies with never and with every day.
  const [low, high] = [0, 366].map(x => contacts.filter(([, k, , n]) => (n ?? x) >= least[k]).map(r => r[0]));
  return {size: [low.length, high.length], diversity: [new Set(low).size, new Set(high).size]};
}

function added(people) {
  table(people, 7, true);
  need(people.every(r => r.slice(1, 5).every(x => whole(x)) && r[1] <= r[3] && r[2] <= r[4]
                         && number(r[5]) && number(r[6])));
  // Large scores must not wipe out small ones, so no difference is rounded before the sum.
  const gains = test => {
    const rows = people.filter(([, a, b, c, d]) => test(b - a, d - c));
    return ratio(sum(rows.flatMap(r => [r[6], -r[5]])), rows.length);
  };
  const none = gains((roles, size) => roles === 0 && size === 0);
  return {newRole: minus(gains(roles => roles > 0), none),
          sameRoles: minus(gains((roles, size) => roles === 0 && size > 0), none),
          other: people.filter(([, a, b, c, d]) => b < a || (b === a && d < c)).length};
}

function trajectory(roles, year) {
  need(number(roles, 0, 8) && number(year, 0, 6));
  // Thousandths, so that the vertex is a ratio of the printed digits.
  const slope = 509 + 61 * year;
  return {turn: slope / 152, againstNone: roles * (slope - 76 * roles) / 1000, yearly: (61 * roles - 491) / 1000};
}

function gap(constant, trust, education, interaction, low, high) {
  need([constant, trust, education, interaction, low, high].every(x => number(x, -50, 50)) && low < high);
  // The logistic curve is a hyperbolic tangent, which stays finite for every input.
  const chance = z => (1 + Math.tanh(z / 2)) / 2;
  const at = [low, high].map(t => {
    const other = constant + trust * t, slope = education + interaction * t;
    return [slope, chance(other + slope) - chance(other)];
  });
  return {logOdds: at.map(x => x[0]), probability: at.map(x => x[1])};
}

function pooled(answers) {
  table(answers, 3, true);
  need(answers.every(([, a, t]) => label(a) && (t === null || number(t))));
  // Add the others anew. Taking one answer off the total would lose digits beside a large answer.
  const of = rows => mean(rows.filter(r => r[2] !== null).map(r => r[2]));
  return answers.map(([p, a]) => {
    const place = answers.filter(r => r[1] === a);
    return [p, of(place), of(place.filter(r => r[0] !== p))];
  });
}

export const rules = {
  "C12.clustering": clustering, "C12.direction": direction, "C12.collective": collective,
  "C12.position": position, "C12.explanations": explanations,
  "C09.composition": composition, "C09.pathway": pathway,
  "C23.control": control, "C23.tasks": tasks, "C23.places": places, "C23.feedback": feedback,
  "C10.association": association, "C10.race": race, "C10.levels": levels,
  "C16.items": items, "C16.apart": apart, "C16.fixed": fixed, "C16.periods": periods,
  "C15.network": network, "C15.added": added, "C15.trajectory": trajectory,
  "C11.composition": composition, "C11.gap": gap, "C11.pooled": pooled,
};
serve(import.meta.url, rules);
