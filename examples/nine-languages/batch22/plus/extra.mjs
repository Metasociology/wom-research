// The checks of the 39 studies as functions of their inputs.
// The steps follow the original claims.mjs files. New here are the inputs, their limits and the answers for empty groups.
import { bit, byText, label, matrix, mean, minus, need, number, share, sum, whole, written } from "./domain.mjs";

const OPS = new Map();
const op = (name, checks, f) => OPS.set(name, [checks, f]);

// Tests that a parameter has to pass.
const many = (check, low = 0, high = 1e9) => x => Array.isArray(x) && x.length >= low && x.length <= high && x.every(v => check(v));
const row = (...checks) => x => Array.isArray(x) && x.length === checks.length && checks.every((c, i) => c(x[i]));
const real = (low, high) => x => number(x, low, high);
const count = (high, low = 0) => x => whole(x, high) && x >= low;
const maybe = check => x => x === null || check(x);
const word = (...words) => x => typeof x === "string" && words.includes(x);
const flag = x => typeof x === "boolean", plain = x => number(x), names = many(label), tie = row(label, label), small = real(-20, 20);

const range = n => Array.from({ length: n }, (_, i) => i);
const total = xs => xs.reduce((s, x) => s + x, 0);
const ascending = (a, b) => a - b;
const byRow = (a, b) => { const i = a.findIndex((x, k) => x !== b[k]); return i < 0 ? 0 : a[i] - b[i]; };
const unique = xs => new Set(xs).size === xs.length;
const key = (...xs) => JSON.stringify(xs);
const distinctRows = rows => [...new Map(rows.map(r => [key(r), r])).values()].sort(byRow);
const ratio = (a, b) => b === 0 ? null : a / b;
// x1*y1 + x2*y2 + ... with every number as it is written, rounded once.
const exact = (...v) => {
  let s = 0n;
  for (let i = 0; i < v.length; i += 2) s += written(v[i]) * written(v[i + 1]);
  return Number(s + "e-700");
};
const less = (a, b) => exact(a, 1, b, -1), plus = (...xs) => exact(...xs.flatMap(x => [x, 1]));
const permute = (xs, n = xs.length) => n === 0 ? [[]] : xs.flatMap((x, i) => permute(xs.filter((_, j) => j !== i), n - 1).map(rest => [x, ...rest]));
const every = lists => lists.reduce((rows, xs) => rows.flatMap(r => xs.map(x => [...r, x])), [[]]);

// F06
op("F06.profile", [real(-10, 10), real(-3, 3), real(0, 5), real(.001, .999), real(0, 4), count(6, 1)], (intercept, slope, m, p, h, waves) => {
  // Let x be the odds for the midpoint profile. (1-p)*x^2 + (1-2p)*cosh(h)*x - p = 0. Use the form of its positive root that adds.
  const risk = odds => odds / (1 + odds), b = (1 - 2 * p) * Math.cosh(h), root = Math.sqrt(b * b + 4 * (1 - p) * p);
  const x = b > 0 ? 2 * p / (root + b) : (root - b) / (2 * (1 - p)), odds = t => x * Math.exp(slope * (t - m));
  return { center: Math.log(x) - intercept - slope * m, rates: range(waves).map(t => 50 * (risk(odds(t) * Math.exp(h)) + risk(odds(t) / Math.exp(h)))), middle: 100 * risk(odds(0)) };
});
op("F06.steps", [many(whole, 1)], tenths => tenths.slice(1).map((v, i) => (v - tenths[i]) / 10));

// F02
op("F02.recover", [count(1000, 1), many(count(1000), 1, 6)], (n, tenths) => {
  // Invert the rounding interval. Its ends are n*(2t-1)/2000 and n*(2t+1)/2000.
  const inside = (lo, hi) => range(Math.max(0, hi - lo + 1)).map(i => lo + i).filter(k => k >= 0 && k <= n), at = v => Number.isInteger(v / 2000) && v >= 0 && v <= 2000 * n ? [v / 2000] : [];
  const fits = tenths.map(t => inside(Math.floor(n * (2 * t - 1) / 2000) + 1, Math.ceil(n * (2 * t + 1) / 2000) - 1));
  return { fits, boundary: tenths.map(t => [...at(n * (2 * t - 1)), ...at(n * (2 * t + 1))]), total: fits.every(f => f.length === 1) ? total(fits.map(f => f[0])) : null };
});
op("F02.splits", [row(count(40), count(40), count(40)), count(120)], (freq, long) => {
  need(freq[2] > 0 && freq[0] + freq[1] > 0);
  const splits = [], gaps = [];
  // Fix rare contacts, then solve for the remaining two cell sizes.
  for (let rare = 0; rare <= Math.min(long, freq[2]); rare++) {
    const others = long - rare, lo = Math.max(0, others - freq[1]), hi = Math.min(freq[0], others);
    if (lo <= hi) gaps.push(rare / freq[2] - others / (freq[0] + freq[1]));
    for (let often = lo; often <= hi; often++) splits.push([often, others - often, rare]);
  }
  return { count: splits.length, total: total(freq), splits: splits.sort(byRow), gaps: gaps.sort(ascending) };
});

// F08
op("F08.bounds", [many(row(count(1e6, 2), real(0, 100)), 1, 6), real(0, 1000), real(0, 10), real(0, 1)], (targets, coef, half, step) => {
  need(coef > half && targets.every(([, y]) => y > step));
  const lower = less(coef, half), upper = plus(coef, half);
  const bounds = targets.map(([n, y]) => [Math.log(lower / plus(y, step)) / Math.log(n), Math.log(upper / less(y, step)) / Math.log(n)]);
  return { bounds, low: Math.max(...bounds.map(r => r[0])), high: Math.min(...bounds.map(r => r[1])) };
});
op("F08.curve", [real(.01, 1000), real(.2, 3), many(count(1e6, 1), 1, 6)], (coef, b, ns) => ({ at: ns.map(n => coef / n ** b), cutoff: coef ** (1 / b) }));
op("F08.deviations", [real(.01, 1000), many(real(.2, 3), 1, 4), many(row(count(1e6, 1), real(0, 1000)), 1, 6)], (coef, powers, readings) => readings.map(([n, v]) => powers.map(b => Math.abs(coef / Math.pow(n, b) - v))));

// F20. Bits 2 and 1 stand for acquaintance and recognition. A and B get two bits each.
op("F20.reports", [row(maybe(flag), maybe(flag), maybe(flag), maybe(flag)), flag], (known, nested) => {
  const rows = [], outcomes = [];
  for (const a of range(4)) for (const b of range(4)) {
    const answers = [a & 2, a & 1, b & 2, b & 1].map(Boolean), common = a & b;
    if (known.some((k, i) => k !== null && k !== answers[i]) || nested && (a === 1 || b === 1)) continue;
    rows.push(answers);
    outcomes.push([common === 3, common !== 0, a !== 0 && b !== 0]);
  }
  return { rows, outcomes, counts: range(3).map(i => outcomes.filter(r => r[i]).length), differ: rows.filter((_, i) => outcomes[i][1] !== outcomes[i][2]), distinct: distinctRows(outcomes) };
});
op("F20.openings", [names], jobs => new Set(jobs).size);

// F17
const job = maybe(count(20)), edgeList = many(row(count(20), count(20)));
const people = (edges, n) => need(edges.every(([i, j]) => i < n && j < n && i !== j) && unique(edges.map(([i, j]) => Math.min(i, j) * 100 + Math.max(i, j))));
const crossing = (edges, jobs, areas) => edges.filter(([i, j]) => areas[i] === areas[j] && jobs[i] !== jobs[j]).length;
op("F17.contacts", [edgeList, many(job), many(job)], (edges, jobs, areas) => {
  need(jobs.length === areas.length && !jobs.includes(null) && !areas.includes(null));
  people(edges, jobs.length);
  return crossing(edges, jobs, areas);
});
op("F17.assignments", [count(5, 1), edgeList, many(job, 0, 12), many(count(20), 0, 12)], (k, edges, jobs, areas) => {
  need(jobs.length === areas.length);
  people(edges, jobs.length);
  const blank = jobs.flatMap((v, i) => v === null ? [i] : []);
  need(blank.length <= 4);
  // The digits of the index in base k are the unknown jobs, the first one most significant.
  const counts = range(k ** blank.length).map(index => crossing(edges, jobs.map((v, i) => v ?? Math.floor(index / k ** (blank.length - 1 - blank.indexOf(i))) % k), areas));
  return { counts, distinct: [...new Set(counts)].sort(ascending) };
});

// F10
const rateRows = many(row(whole, count(1e6, 1)), 1, 20);
op("F10.rates", [rateRows, rateRows], (rows, base) => {
  need(rows.length === base.length && [...rows, ...base].every(([a, n]) => a <= n));
  const n = total(base.map(r => r[1])), standardized = sum(rows.map(([a, m], i) => a * base[i][1] / m)) / n;
  return { overall: total(rows.map(r => r[0])) / total(rows.map(r => r[1])), standardized, change: standardized - total(base.map(r => r[0])) / n, each: rows.map(([a, m]) => a / m) };
});

// F11. 2 = yes, 1 = conditional, 0 = no.
const LEVEL = { no: 0, "yes*": 1, yes: 2 }, status = maybe(word("yes", "yes*", "no"));
op("F11.joint", [many(row(status, status))], pairs => {
  const lower = pairs.filter(p => !p.includes(null)).map(([a, b]) => Math.min(LEVEL[a], LEVEL[b]));
  return { both: lower.length, strict: lower.filter(v => v >= 2).length, inclusive: lower.filter(v => v >= 1).length };
});
op("F11.block", [count(30), row(count(8), count(8), count(8)), row(count(8), count(8), count(8)), count(8)], (n, position, tied, k) => {
  need(k <= total(position) && k <= total(tied) && total(position) + total(tied) - k <= n);
  const rows = [...position], cols = [...tied], found = new Map();
  // Which margins, and which counts, can still be reached is all that matters after each cell.
  const seen = new Set();
  function fill(pos, both, strict, inclusive) {
    const state = key(pos, both, strict, inclusive, rows, cols);
    if (both > k || seen.has(state)) return;
    seen.add(state);
    if (pos === 9) {
      if (both === k) found.set(key(strict, inclusive), [strict, inclusive]);
      return;
    }
    const i = Math.floor(pos / 3), j = pos % 3;
    for (let x = 0; x <= Math.min(rows[i], cols[j], k - both); x++) {
      rows[i] -= x; cols[j] -= x;
      fill(pos + 1, both + x, strict + (pos === 0 ? x : 0), inclusive + (i < 2 && j < 2 ? x : 0));
      rows[i] += x; cols[j] += x;
    }
  }
  fill(0, 0, 0, 0);
  return [...found.values()].sort(byRow);
});
op("F11.totals", [many(many(row(count(20), count(20)), 1, 12), 0, 6)], blocks => {
  const totals = blocks.reduce((before, next) => distinctRows(before.flatMap(([s, q]) => next.map(([x, y]) => [s + x, q + y]))), [[0, 0]]);
  const values = i => [...new Set(totals.map(r => r[i]))].sort(ascending);
  return { totals, strict: values(0), inclusive: values(1) };
});

// F15
op("F15.open", [names, many(tie)], (contacts, direct) => {
  const tied = new Set(direct.flatMap(([a, b]) => [key(a, b), key(b, a)])), all = [...new Set(contacts)];
  return total(all.map((x, i) => all.slice(0, i).filter(y => !tied.has(key(x, y))).length));
});
op("F15.followups", [many(row(label, whole), 0, 5), many(row(whole, label), 0, 5), many(row(whole, label, label))], (requests, referrals, direct) => {
  need(unique(requests.map(r => r[0])) && unique(referrals.map(r => r[1])) && referrals.length <= requests.length);
  const outcomes = [];
  // Give each referral one of the requests that are still open.
  function visit(i, open, confirmed) {
    if (i === referrals.length) return void outcomes.push(confirmed);
    const [when, person] = referrals[i];
    for (const request of open) {
      const [topic, arrived] = request;
      if (arrived >= when) continue;
      visit(i + 1, open.filter(r => r !== request), confirmed + Number(direct.some(([t, p, x]) => t > when && p === person && x === topic)));
    }
  }
  visit(0, requests, 0);
  return outcomes.sort(ascending);
});

// C01
op("C01.ratio", [real(0, 1e6), real(0, 1e6), real(0, 1e6)], (coef, se, half) => {
  need(Math.min(coef, se) > half);
  const ends = x => [less(x, half), plus(x, half)], ratios = ends(coef).flatMap(x => ends(se).map(y => x / y));
  return { ratio: coef / se, range: [Math.min(...ratios), Math.max(...ratios)] };
});

// C02
op("C02.scores", [many(tie, 1, 20), share, flag, many(label, 1, 8)], (credits, alpha, repeat, asked) => {
  const films = repeat ? credits : [...new Map(credits.map(c => [key(c), c])).values()], known = new Map(), actors = new Set(credits.flat());
  // Walk down the credits and count each path to a person further below.
  function paths(actor, visited) {
    need(!visited.includes(actor));
    if (!known.has(actor)) known.set(actor, 1 + alpha * sum(films.filter(([first]) => first === actor).map(([, second]) => paths(second, [...visited, actor]))));
    return known.get(actor);
  }
  for (const a of actors) paths(a, []);
  need(asked.every(a => actors.has(a)));
  return asked.map(a => known.get(a));
});
op("C02.odds", [many(small, 0, 10), share], (changes, base) => {
  need(base > 0 && base < 1);
  const shift = plus(...changes);
  return { log_odds_change: shift, odds_ratio: Math.exp(shift), new_pct: 100 / (1 + Math.exp(-(Math.log(base / (1 - base)) + shift))) };
});

// C04
op("C04.retention", [whole, count(1e6, 1), small], (kept, n, coef) => { need(kept <= n); return { calculated_pct: 100 * kept / n, hazard_ratio: 1 / Math.exp(-coef) }; });
op("C04.histories", [count(40), many(count(40), 1, 7)], (people, byTerm) => {
  // At each term the attendance comes from people seen never, once, or more often.
  let states = new Map([[key(people, 0), [people, 0]]]);
  const answers = [];
  byTerm.forEach((all, term) => {
    const next = new Map();
    for (const [never, once] of states.values()) {
      const often = people - never - once;
      for (let again = 0; again <= Math.min(often, all); again++)
        for (let second = 0; second <= Math.min(once, all - again); second++) {
          const fresh = all - again - second;
          if (fresh > never) continue;
          const state = [never - fresh, once + fresh - second];
          next.set(key(...state), state);
          if (term === byTerm.length - 1 && fresh === never) answers.push([often + second, fresh]);
        }
    }
    states = next;
  });
  return distinctRows(answers);
});

// C05
op("C05.top", [many(label, 1, 12), many(tie), names, count(12), flag], (roster, ties, other, k, dense) => {
  const m = matrix(roster, ties, true);
  need(unique(other) && other.length === roster.length && other.every(x => roster.includes(x)));
  const votes = roster.map((_, j) => total(m.map(r => r[j]))), winners = [];
  for (const [place, n] of [...new Set(votes)].filter(x => x > 0).sort((a, b) => b - a).entries()) {
    if ((dense ? place : winners.length) >= k) break;
    votes.forEach((v, i) => { if (v === n) winners.push(i); });
  }
  const first = winners.map(i => roster[i]).sort(byText), second = winners.map(i => other[i]).sort(byText);
  return { incoming: votes.filter(v => v > 0).sort((a, b) => b - a), first, second, both: first.filter(x => second.includes(x)) };
});
op("C05.between", [many(label, 0, 7), many(tie)], (roster, ties) => {
  const m = matrix(roster, ties, true), score = roster.map(() => 0);
  // Count the shortest routes from each source, then credit each person in between with a share of them (Brandes).
  roster.forEach((_, source) => {
    const far = roster.map(() => Infinity), ways = roster.map(() => 0), before = roster.map(() => []), order = [source];
    far[source] = 0; ways[source] = 1;
    for (const v of order) m[v].forEach((x, to) => {
      if (!x) return;
      if (far[to] === Infinity) { far[to] = far[v] + 1; order.push(to); }
      if (far[to] === far[v] + 1) { before[to].push(v); ways[to] += ways[v]; }
    });
    const part = roster.map(() => 0);
    for (const v of order.reverse()) {
      for (const u of before[v]) part[u] += ways[u] / ways[v] * (1 + part[v]);
      if (v !== source) score[v] += part[v];
    }
  });
  return score;
});

// C06
op("C06.inflow", [many(whole), whole, count(1e6, 1)], (reported, suppressed, threshold) => {
  need(reported.every(n => n >= threshold));
  const n = reported.length, students = total(reported), ends = [0, threshold - 1];
  return { origins_at_threshold: n, origins_with_arrivals: ends.map(x => n + (x > 0 ? suppressed : 0)), students: ends.map(x => students + x * suppressed) };
});
// Rounding up passes exactly when the raw percentage exceeds 1 minus one unit.
op("C06.minimum", [count(20000, 1), many(count(1000, 1), 1, 5)], (all, scales) => scales.map(s => Math.floor(all * (s - 1) / (100 * s)) + 1));
op("C06.scores", [many(row(label, label, whole)), whole, real(-1, 1), many(label, 0, 8), flag], (flows, threshold, beta, asked, incoming) => {
  need(flows.every(([a, b]) => a !== b) && unique(flows.map(([a, b]) => key(a, b))));
  const neighbors = new Map();
  for (const [from, to, n] of flows) {
    if (n < threshold) continue;
    const [v, u] = incoming ? [to, from] : [from, to];
    neighbors.set(v, [...neighbors.get(v) ?? [], u]);
  }
  return asked.map(v => { const near = neighbors.get(v) ?? []; return near.length + beta * total(near.map(u => neighbors.get(u)?.length ?? 0)); });
});
op("C06.qualify", [many(whole), whole], (flows, threshold) => flows.filter(n => n >= threshold).length);

// C07
op("C07.net", [x => Number.isSafeInteger(x) && x >= 0, x => Number.isSafeInteger(x) && x >= 0], (arrivals, departures) => arrivals - departures);

// C09, C23
op("C09.gaps", [many(row(plain, plain), 1, 20), real(0, 100)], (pairs, half) => ({ differences: pairs.map(([a, b]) => less(a, b)), minimum_first: exact(pairs[0][0], 1, pairs[0][1], -1, half, -2) }));
op("C09.partial", [real(-1e6, 1e6), real(1e-3, 1e6), count(1e6, 3)], (b, se, n) => b / Math.hypot(b, Math.sqrt(n - 2) * se));
op("C23.sizes", [row(count(1e6, 1), count(1e6, 1)), whole], (first, later) => ({ printed_gap: Math.max(...first) - Math.min(...first), size_ratios: first.map(n => later / n), possible_overlap: [0, Math.min(...first, later)] }));
op("C23.rate", [whole, whole], (acts, chances) => { need(acts <= chances); return ratio(acts, chances); });

// C10
op("C10.contrast", [plain, real(.001, 100), plain, real(.001, 100), real(.01, 100), many(real(-1, 1), 0, 10)], (a, s, b, t, z, correlations) => {
  // (s-t)^2 + 2(1-r)st is the variance without a difference of large terms.
  const delta = less(a, b), apart = less(s, t), variances = correlations.map(r => apart ** 2 + 2 * less(1, r) * s * t);
  return { difference: delta, absolute_z: variances.map(v => v === 0 ? null : Math.abs(delta) / Math.sqrt(v)), critical_rho: (s ** 2 + t ** 2 - (delta / z) ** 2) / (2 * s * t) };
});

// C12
op("C12.reverse", [many(real(-1e6, 100), 1, 20)], cuts => {
  need(cuts.every(x => x < 100));
  const remaining = cuts.map(x => less(100, x));
  return { remaining, reversed: cuts.map((x, i) => 100 * x / remaining[i]) };
});

// C16
op("C16.bounds", [many(plain, 1, 10), plain, real(0, 1e6), real(0, 1e6)], (terms, reference, a, b) => {
  const change = plus(...terms), se = [Math.abs(less(a, b)), plus(a, b)];
  return { change, reference_contrast: plus(reference, ...terms), se, cap: ratio(Math.abs(change), se[0]) };
});
op("C16.overlap", [whole, count(3e6), whole], (n, three, b) => {
  const a = three - 2 * n;
  need(a >= 0 && a <= n && b <= n);
  return [Math.min(a, b), Math.max(0, a + b - n)].map(x => [x, a - x, b - x]);
});

// C15
op("C15.roles", [many(row(word("child", "association"), word("monthly", "fortnightly")))], contacts =>
  Number(contacts.some(([r, d]) => r === "child" && d === "fortnightly")) + Number(contacts.some(([r]) => r === "association")));
op("C15.curves", [count(100), count(10), count(30, 1), count(30), many(count(50), 0, 8)], (a, step, last, at, times) => {
  need(at < last);
  return times.map(t => {
    // The parabola peaks at half of a + step*t. The best whole numbers are the nearest ones that are allowed.
    const slope = a + step * t, low = Math.floor(slope / 2), high = Math.ceil(slope / 2);
    return [low >= last ? [last] : low === high ? [low] : [low, high], slope - (2 * at + 1)];
  });
});

// C11
op("C11.means", [many(many(count(100), 1, 30), 1, 20), count(30)], (rows, least) => {
  need(rows.every(r => r.length >= least));
  return [mean(rows.map(mean)), mean(rows.flat())];
});
op("C11.values", [many(small, 0, 10), small], (cuts, shift) => cuts.map(c => Math.exp(less(shift, c))));
op("C11.interval", [real(0, 1000), real(0, 100), small, real(0, 10)], (p, hp, b, hb) => {
  need(p > hp);
  return [Math.log(less(p, hp)) - b - hb, Math.log(plus(p, hp)) - b + hb];
});

// F12
op("F12.gaps", [many(row(count(1000), flag, maybe(word("low", "high")))), flag], (jobs, include) => {
  const at = f => mean(jobs.filter(f).map(x => x[0])), helped = ([, formal, helper]) => helper !== null && (include || !formal);
  return { route: minus(at(helped), at(x => x[1] && x[2] === null)), helper: minus(at(x => helped(x) && x[2] === "high"), at(x => helped(x) && x[2] === "low")) };
});

// R05. Whole numbers whose share of n rounds to the printed percentage, half up.
function matching(n, printed, unit = 100) {
  const out = [];
  for (let k = Math.max(0, Math.ceil((2 * printed - 1) * n / (2 * unit))); 2 * unit * k < (2 * printed + 1) * n && k <= n; k++) out.push(k);
  return out;
}
op("R05.tables", [count(400, 2), count(100), count(100), count(100), count(100), count(400)], (n, all, strongHelp, strongRate, otherRate, asked) => {
  const candidates = [], rounds = (k, m, pct) => Math.floor((200 * k + m) / (2 * m)) === pct;
  // First choose all helped ties and the strong ties among them.
  for (const helped of matching(n, all)) if (helped > 0)
    for (const a of matching(helped, strongHelp))
      for (let s = Math.max(1, a); s <= Math.min(n - 1, n - (helped - a)); s++)
        if (rounds(a, s, strongRate) && rounds(helped - a, n - s, otherRate)) candidates.push([s, a, helped - a]);
  candidates.sort(byRow);
  return { candidates, count: candidates.length, low: candidates[0]?.[0] ?? null, high: candidates.at(-1)?.[0] ?? null, asked: candidates.filter(r => r[0] === asked).length };
});
op("R05.sum", [many(whole)], total);

// R07
op("R07.status", [whole, whole, whole, whole], (talk, through, start, stop) => {
  need(talk < start && start <= stop);
  return start > through ? "compatible" : stop <= through ? "conflict" : "unknown";
});
op("R07.flows", [many(row(label, label, label, label)), names, label, label], (events, types, from, to) => {
  const wanted = new Set(types.map(t => key("transfer", t, from, to)));
  return events.filter(e => wanted.has(key(...e))).length;
});

// R08
op("R08.losses", [count(4, 2), many(count(7)), many(count(7))], (g, oldWithin, oldCross) => {
  const members = range(2 * g), group = i => Math.floor(i / g), old = [oldWithin, oldCross];
  need(old.every((o, kind) => o.length === 2 * g && unique(o) && o.every((j, i) => j < 2 * g && i !== j && (group(i) === group(j)) === (kind === 0))));
  // Add one sender at a time. A recipient can receive only one nomination of each kind.
  function lost(kind) {
    let states = new Map([[key(0, 0), [0, 0, 1]]]);
    for (const i of members) {
      const next = new Map();
      for (const [taken, gone, ways] of states.values()) for (const j of members) {
        if (i === j || taken & 1 << j || (group(i) === group(j)) !== (kind === 0)) continue;
        const t = taken | 1 << j, n = gone + Number(old[kind][i] !== j), k = key(t, n);
        next.set(k, [t, n, (next.get(k)?.[2] ?? 0) + ways]);
      }
      states = next;
    }
    return [...states.values()].map(([, n, ways]) => [n, ways]).sort(byRow);
  }
  const [within, cross] = [lost(0), lost(1)];
  return Object.fromEntries(within.flatMap(([a, m]) => cross.map(([b, n]) => [`${a},${b}`, m * n])));
});
op("R08.counts", [count(3000, 1), count(1000), count(1000), count(1000)], (n, ...rates) => {
  const [a, b, c] = rates.map(r => matching(n, r, 1000));
  return a.flatMap(x => b.filter(y => c.includes(n - x - y)).map(y => [x, y, n - x - y]));
});

// R13
op("R13.adjusted", [share, share], (observed, chance) => {
  need(chance < 1);
  // Six places, and a value in the middle goes up. Decided on the numbers as written, since a float moves the middle.
  const rest = 2n * written(1) - 2n * written(chance), top = 2n * 10n ** 8n * (written(observed) - written(chance)) + rest / 2n;
  const places = top / rest - (top % rest < 0n ? 1n : 0n);
  return { pct: 100 * less(observed, chance) / less(1, chance), rounded: Number(`${places}e-6`) };
});
op("R13.mass", [share, share, share, real(-1, 1)], (p, chance, observed, adjusted) => {
  need(p !== .5);
  const twice = exact(2, p, 1, -1), better = exact(chance, 1, adjusted, 1, adjusted, -chance);
  // Four cells times 2(2p-1), so that nothing is divided before the signs are known.
  function transition(agreement) {
    const both = [agreement, p, agreement, p, p, p, p, p, agreement, -1, chance, 1, p, -2], off = both.map((x, i) => i % 2 ? x : -x);
    const cells = [exact(...both), exact(p, p, p, p, p, p, p, p, p, -2, ...off), exact(chance, 2, p, 2, 1, -2, ...off), exact(agreement, p, agreement, p, agreement, p, agreement, p, agreement, -2, ...off)].map(x => x / (2 * twice));
    need(cells.every(x => x >= 0));
    return cells.map(x => 100000 * x);
  }
  const a = transition(observed), b = transition(better);
  return { p2: exact(chance, 1, p, 1, 1, -1) / twice, tables: [a, b], shifted: sum(a.map((x, i) => Math.abs(x - b[i]))) / 2 };
});
op("R13.marks", [many(many(bit))], rows => ({ rows: rows.map(total), total: total(rows.map(total)) }));
op("R13.change", [small], b => 100 * Math.expm1(b));

// R22. Signs 1 and -1, zero for no increase.
const sign = word("+", "-", "ns", "?"), CODE = { "+": 1, "-": -1, ns: 0 };
op("R22.compare", [many(row(sign, sign)), many(row(sign, sign))], (table, prose) => {
  need(table.length === prose.length);
  const checks = [];
  for (const swap of [false, true]) for (const turn of [1, -1]) {
    const found = [0, 0, 0];
    prose.forEach((r, i) => r.forEach((y, j) => {
      if (y === "?") return;
      const x = table[i][swap ? 1 - j : j];
      found[x === "?" ? 2 : CODE[x] * turn - CODE[y] === 0 ? 0 : 1]++;
    }));
    checks.push(found);
  }
  return checks;
});

// R03
op("R03.weights", [many(share, 1, 6), many(share), count(3), many(share, 1, 10)], (levels, known, missing, other) => {
  const n = known.length + missing, m = other.length;
  need(n > 0);
  const sums = every(range(missing).map(() => levels)).map(guess => [...known, ...guess]);
  const counts = [0, 0, 0];
  // Compare the two means after multiplying both by the two sizes.
  for (const xs of sums) counts[1 + Math.sign(exact(...xs.flatMap(x => [x, m]), ...other.flatMap(x => [x, -n])))]++;
  const means = sums.map(xs => plus(...xs) / n);
  return { range: [Math.min(...means), Math.max(...means)], counts, other: plus(...other) / m };
});
op("R03.variance", [many(count(1000), 2, 50)], ages => {
  // The sum of squared pair differences is n times the centred sum.
  const n = ages.length, pairs = total(ages.map((x, i) => total(ages.slice(0, i).map(y => (x - y) ** 2)))), variances = [pairs / (n * n), pairs / (n * (n - 1))];
  return { variances, sd: variances.map(v => Math.round(Math.sqrt(v) * 1000) / 1000) };
});

// R23
const way = word("higher", "lower");
op("R23.compare", [many(maybe(row(way, way))), many(word("higher", "lower", "unclear"))], (reported, codes) => {
  need(reported.length === codes.length);
  return reported.map((r, i) => r === null ? null : codes[i] === (r[1] === "higher" ? r[0] : r[0] === "higher" ? "lower" : "higher"));
});
op("R23.tally", [many(many(tie)), label], (waves, person) => {
  need(waves.every(w => w.every(([a, b]) => a !== b) && unique(w.map(p => key(p)))));
  const records = [1, 0].map(d => waves.flatMap(w => w.filter(p => p[d] === person).map(p => p[1 - d])));
  return [...records.map(x => x.length), ...records.map(x => new Set(x).size)];
});

// R24
op("R24.friend", [maybe(count(6, 1))], x => x === null ? null : x > 3);
op("R24.contrast", [plain, plain, real(0, 1e6), real(0, 1e6)], (ego, alter, a, b) => {
  const delta = less(ego, alter), se = [Math.abs(less(a, b)), plus(a, b)];
  return { egoMinusAlter: delta, se, absRatio: [se[1], se[0]].map(s => ratio(Math.abs(delta), s)) };
});

// R25
op("R25.turnover", [count(1e6, 1), whole, whole, whole], (n, observed, equal, swapped) => {
  need(swapped <= equal && equal <= observed && observed <= n);
  const differentSize = observed - equal, changed = differentSize + swapped, pct = (a, b) => ratio(100 * a, b);
  return { sameNames: observed - changed, differentSize, changed, sameSizePct: pct(swapped, equal), completePct: pct(changed, observed), missing: n - observed, allPctIfMissingBinary: [pct(changed, n), pct(changed + n - observed, n)] };
});
op("R25.lists", [count(12), count(12)], (k, pool) => {
  need(k <= pool);
  const choose = (n, r) => r < 0 || r > n ? 0 : range(r).reduce((c, i) => c * (n - i) / (i + 1), 1);
  return range(k + 1).map(i => choose(k, i) * choose(pool - k, k - i));
});

// R26
op("R26.capped", [many(whole, 2, 20), real(0, 100)], (counts, weighted) => {
  const people = total(counts), crude = ratio(100 * counts.at(-1), people);
  return { people, nominations: total(counts.map((n, size) => n * size)), unweightedPct: crude, weightedMinusUnweightedPp: minus(weighted, crude) };
});
op("R26.changes", [many(label, 0, 7), names, names, maybe(flag), maybe(flag)], (universe, before, after, flagBefore, flagAfter) => {
  need([universe, before, after].every(unique) && [...before, ...after].every(x => universe.includes(x)));
  const mask = xs => total(xs.map(x => 1 << universe.indexOf(x))), possible = (shown, more) => range(1 << universe.length).filter(m => (m & shown) === shown && (more === null || more === (m !== shown)));
  const size = m => m ? (m & 1) + size(m >> 1) : 0, second = possible(mask(after), flagAfter);
  return [...new Set(possible(mask(before), flagBefore).flatMap(a => second.map(b => size(a ^ b))))].sort(ascending);
});

// F04, R28, R29, R30
op("F04.unions", [count(1000), count(1000)], (a, b) => range(Math.min(a, b) + 1).map(i => Math.max(a, b) + i));
op("R28.paths", [count(4, 1)], n => permute(range(n)).map(order => range(n + 1).map(k => range(n).map(e => Number(order.indexOf(e) < k)))));
op("R29.concentration", [many(real(0, 1e9), 2, 30)], xs => {
  if (xs.every(x => x === 0)) return null;
  // The share of each in each pair. A pair without income says nothing.
  const shares = xs.map((x, i) => mean(xs.flatMap((y, j) => { const scale = Math.max(x, y); return i === j || scale === 0 ? [] : [(x / scale) / (x / scale + y / scale)]; })));
  return mean(shares.map(s => (s - .5) ** 2));
});
op("R30.losses", [many(plain, 0, 50)], errors => [plus(...errors.map(Math.abs)), exact(...errors.flatMap(e => [e, e]))]);

// R31 with X03, R15, R32
op("R31_X03.increment", [share, share, row(flag, flag, flag, flag)], (reduced, full, comparable) => { need(comparable.every(Boolean) && reduced <= full); return less(full, reduced); });
op("R15.times", [many(many(small, 1, 10), 0, 10)], terms => terms.map(t => Math.exp(plus(...t))));
op("R15.months", [small, real(-1, 1), real(0, 80), many(row(real(-.05, .05), count(1e6, 1)), 1, 6)], (cut, slope, age, ways) => {
  const ageTerm = ways.map(([c, scale]) => c * age ** 2 / scale), base = exact(cut, 1, slope, age);
  return { ageTerm, months: ageTerm.map(t => Math.exp(base + t)) };
});
op("R32.risk", [real(0, 100), share], (rr, base) => {
  need(rr > 0 && base > 0 && exact(rr, base, 1, -1) <= 0);
  return [100 * exact(rr, base), 100 * exact(rr, base, 1, -base)];
});
op("R32.range", [many(row(plain, plain, plain), 1, 20)], rows => { need(rows.every(([, lo, hi]) => lo <= hi)); return rows.map(([figure, lo, hi]) => [less(lo, figure), less(hi, figure)]); });

const GROUPS = { foundations: "F06 F02 F08 F20 F17 F10 F11", applications: "F15 C01 C02 C04 C05 C06 C07", health: "C09 C23 C10 C12 C16 C15 C11", relations: "F12 R05 R07 R08 R13 R22 R03",
  bridges: "R23 R24 R25 R26", comparisons: "F04 R28 R29 R30", corrections: "R31_X03 R15 R32" };
export const rules = Object.fromEntries(Object.entries(GROUPS).map(([group, ids]) => ["extra." + group, (name, inputs) => {
  need(typeof name === "string" && OPS.has(name) && ids.split(" ").includes(name.split(".")[0]));
  const [checks, f] = OPS.get(name);
  need(row(...checks)(inputs));
  return f(...inputs);
}]));
