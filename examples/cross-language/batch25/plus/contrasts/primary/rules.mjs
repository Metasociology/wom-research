// SPDX-License-Identifier: Apache-2.0
import { readFileSync } from 'node:fs';

function sites(rows, joinCenter, parkTotal) {
  if (!Array.isArray(rows) || !rows.length || typeof joinCenter !== 'boolean') return 'invalid';
  const ids = new Set(), result = {};
  const positive = x => Number.isInteger(x) && x > 0 && x <= 50;
  for (const row of rows) {
    if (!Array.isArray(row) || row.length !== 4) return 'invalid';
    const [id,place,n,k] = row;
    if (!positive(id) || id > 26 || ids.has(id) ||
        !['street','park','center','high'].includes(place) ||
        (n !== null && !positive(n)) || !Number.isInteger(k) || k < 0 || k > 6) return 'invalid';
    ids.add(id);
    const group = place === 'center' && joinCenter ? 'high' : place;
    const out = result[group] ??= [0,0,null,0,0,0,null];
    out[0] += 1;
    out[1] += k;
    out[3] += Number(k >= 3);
    out[4] += n ?? 0;
    out[5] += Number(n === null);
  }
  if (parkTotal !== null && (!positive(parkTotal) || !result.park)) return 'invalid';
  for (const [key,out] of Object.entries(result)) {
    const [count,sum,,,known,missing] = out;
    out[2] = sum/count;
    if (key === 'park' && parkTotal !== null) {
      if (parkTotal < known + missing || (!missing && parkTotal !== known)) return 'invalid';
      out[6] = parkTotal/count;
    } else if (!missing) out[6] = known/count;
  }
  return result;
}

function care(before, after) {
  if (![before,after].every(xs => Array.isArray(xs) && xs.length === 2 &&
      xs.every(x => Number.isFinite(x) && x >= 0 && x <= 168))) return 'invalid';
  // Both numbers as whole units of the last printed decimal, so .3-.2 is .1.
  const minus = (a,b) => {
    const parts = [a,b].map(x => { const [d,e] = x.toExponential().split('e'), n = d.replace('.',''); return [BigInt(n),Number(e)-n.length+1]; });
    const low = Math.min(...parts.map(p => p[1])), [p,q] = parts.map(([n,e]) => n*10n**BigInt(e-low));
    return Number(`${p-q}e${low}`);
  };
  const change = after.map((x,i) => minus(x,before[i]));
  return {gap: [before,after].map(([f,m]) => minus(m,f)), change,
          growth: change.map((x,i) => before[i] === 0 ? null : x/before[i]),
          ratio: [before,after].map(([f,m]) => f === 0 ? null : m/f)};
}

const halfUp = (top,count,unit) => Math.floor((2*top*unit+count)/(2*count))/unit;

function figure(rows, joinCenter, parkTotal) {
  const table = sites(rows,joinCenter,parkTotal);
  if (table === 'invalid') return table;
  return Object.fromEntries(Object.entries(table).map(([key,[count,sum,,,known,missing]]) => {
    const all = key === 'park' && parkTotal !== null ? parkTotal : missing ? null : known;
    return [key,[halfUp(sum,count,100), all === null ? null : halfUp(all,count,10)]];
  }));
}

// Types weighted by people. The park total fills one blank.
function people(rows, parkTotal) {
  const table = sites(rows,true,parkTotal);
  if (table === 'invalid' || (parkTotal !== null && table.park[5] !== 1)) return 'invalid';
  return Object.fromEntries(Object.entries(table).map(([key,[,,,,known]]) => {
    const fill = key === 'park' && parkTotal !== null ? parkTotal-known : null;
    const group = rows.filter(r => (r[1] === 'center' ? 'high' : r[1]) === key).map(([,,n,k]) => [n ?? fill,k]);
    if (group.some(([n]) => n === null)) return [key,[null,null]];
    return [key,[group.reduce((s,[n,k]) => s+n*k,0),group.reduce((s,[n]) => s+n,0)]];
  }));
}

const PLACES = new Map([['Public park','park'],['Park (in high-rise)','high'],['Senior center','center'],['Neighborhood street','street']]);

// Reads the site table from the words of the two printed pages and their positions.
function layout(pages) {
  const reject = () => { throw new RangeError('invalid'); };
  if (!Array.isArray(pages) || pages.length !== 2 || !pages.every(p => Array.isArray(p) && p.length &&
      p.every(w => Array.isArray(w) && w.length === 3 && w.slice(0,2).every(v => Number.isFinite(v) && Math.abs(v) <= 1e6) && typeof w[2] === 'string'))) reject();
  const only = t => { const hit = pages[0].filter(w => w[2] === t); if (hit.length !== 1) reject(); return hit[0]; };
  const [ax,ay] = only('A'), [zx,zy] = only('SUM'), u = (zx-ax)/6, v = (zy-ay)/6, size = u*u+v*v;
  if (!size) reject();
  // One step to the right is the distance of two activity columns.
  const turn = ([x,y,t]) => [((x-ax)*u+(y-ay)*v)/size, ((y-ay)*u-(x-ax)*v)/size, t];
  const digits = t => /^[0-9]+$/.test(t) && !t.endsWith('\n') ? Number(t) : null;
  const columns = [...'ABCDEF','SUM'].map(t => turn(only(t)));
  if (columns.some(([x,y],i) => Math.abs(x-i) >= .2 || Math.abs(y) >= .15)) reject();
  const count = turn(only('Participants'))[0], place = turn(only('Gathering/interview'))[0], result = [];
  const grid = pages.map(p => p.map(turn)), left = grid[0].filter(([x,,t]) => t === 'location' && x < count).map(w => w[0]);
  if (left.length !== 1 || !(left[0] < count-1 && count < -1) || place <= columns[6][0]+2) reject();
  grid.forEach((words,page) => {
    const anchors = words.filter(([x,y,t]) => digits(t) !== null && Math.abs(x-left[0]) < .2 && (page || y > .2));
    if (!anchors.length) reject();
    for (const [,y0,t0] of anchors) {
      const row = words.filter(w => Math.abs(w[1]-y0) < .16);
      const cell = x => { const hit = row.filter(w => Math.abs(w[0]-x) < .2); if (!hit.length) return null; if (hit.length > 1 || digits(hit[0][2]) === null) reject(); return digits(hit[0][2]); };
      const n = cell(count), marks = columns.slice(0,6).map(c => cell(c[0])), sum = marks.filter(m => m === 1).length;
      const name = PLACES.get(row.filter(w => Math.abs(w[0]-place) < 1.28).sort((a,b) => a[0]-b[0]).map(w => w[2]).join(' '));
      if (digits(t0) >= 1e9 || (n !== null && (n < 1 || n > 50)) || marks.some(m => m !== null && m !== 1) || cell(columns[6][0]) !== sum || !name) reject();
      result.push([digits(t0),name,n,sum]);
    }
  });
  return result.sort((a,b) => a[0]-b[0]);
}

// First difference between the rows that were read and the saved rows, or null.
function agree(actual, expected) {
  const whole = (x,low,high) => Number.isInteger(x) && x >= low && x <= high;
  for (const rows of [actual,expected]) if (!Array.isArray(rows) || !rows.every(r => Array.isArray(r) && r.length === 4 && whole(r[0],0,999999999) &&
      ['street','park','high','center'].includes(r[1]) && (r[2] === null || whole(r[2],1,50)) && whole(r[3],0,6))) return 'invalid';
  const a = actual.map(r => r[0]), b = expected.map(r => r[0]).sort((x,y) => x-y);
  if (new Set(b).size !== b.length || a.some((x,i) => i && a[i-1] > x)) return 'invalid';
  if (a.length !== b.length || a.some((x,i) => x !== b[i])) return ['sites',a.length,b.length,b.filter(x => !a.includes(x)),[...new Set(a)].filter(x => !b.includes(x)),[...new Set(a.filter((x,i) => a.indexOf(x) !== i))]];
  for (const r of actual) {
    const s = expected.find(e => e[0] === r[0]), i = [1,2,3].find(k => r[k] !== s[k]);
    if (i) return ['cell',r[0],[,'place','participants','SUM'][i],r[i],s[i]];
  }
  return null;
}

const calls = JSON.parse(readFileSync(0,'utf8'));
console.log(JSON.stringify(calls.map(([name,args]) => ({sites,care,figure,people,layout,agree})[name](...args))));
